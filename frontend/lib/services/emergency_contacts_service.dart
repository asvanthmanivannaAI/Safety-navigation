import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

/// Trusted emergency contact model shared across Profile and Emergency SOS screens (Stage 8).
class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String relation;
  final bool isSelected;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.relation = 'Trusted Contact',
    this.isSelected = true,
  });

  EmergencyContact copyWith({
    String? id,
    String? name,
    String? phone,
    String? relation,
    bool? isSelected,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relation: relation ?? this.relation,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'relation': relation,
      'is_selected': isSelected,
    };
  }

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      relation: json['relation']?.toString() ?? 'Trusted Contact',
      isSelected: json['is_selected'] as bool? ?? true,
    );
  }
}

/// Shared store managing trusted emergency contacts with user-scoped persistence
/// and backend synchronization for authenticated accounts.
class EmergencyContactsService extends ChangeNotifier {
  static final EmergencyContactsService instance =
      EmergencyContactsService._internal();

  static const String _storageFilePrefix = 'saferoute_trusted_contacts_';

  final List<EmergencyContact> _contacts;
  final bool _enablePersistence;
  final http.Client? _injectedClient;

  String? _activeUserId;
  String? _accessToken;
  bool _isOfflineDemo = false;
  String? _loadedScopeKey;
  bool _isInitialized = false;
  bool _hasPendingSync = false;
  String? _lastSyncError;

  EmergencyContactsService._internal()
      : _enablePersistence = true,
        _injectedClient = null,
        _contacts = List<EmergencyContact>.from(_defaultStarterContacts());

  @visibleForTesting
  EmergencyContactsService.forTest({
    List<EmergencyContact>? initialContacts,
    String? userId,
    String? accessToken,
    bool isOfflineDemo = false,
    http.Client? client,
  })  : _enablePersistence = false,
        _injectedClient = client,
        _activeUserId = userId,
        _accessToken = accessToken,
        _isOfflineDemo = isOfflineDemo,
        _isInitialized = true,
        _contacts = List<EmergencyContact>.from(
          initialContacts ??
              ((userId != null &&
                      userId.isNotEmpty &&
                      !isOfflineDemo &&
                      (accessToken?.isNotEmpty ?? false))
                  ? const []
                  : _defaultStarterContacts()),
        ) {
    _loadedScopeKey = scopeKey;
  }

  static List<EmergencyContact> _defaultStarterContacts() {
    return const [
      EmergencyContact(
        id: 'sample_1',
        name: 'Mom (Rajeshwari)',
        phone: '+91 98765 11111',
        relation: 'Parent',
        isSelected: true,
      ),
      EmergencyContact(
        id: 'sample_2',
        name: 'Priya (Best Friend)',
        phone: '+91 98765 22222',
        relation: 'Friend',
        isSelected: true,
      ),
    ];
  }

  bool get isAuthenticatedMode =>
      _activeUserId != null &&
      _activeUserId!.isNotEmpty &&
      !_isOfflineDemo &&
      (_accessToken?.isNotEmpty ?? false);

  String get scopeKey {
    if (!isAuthenticatedMode) {
      return 'guest';
    }
    final sanitized =
        _activeUserId!.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return 'user_$sanitized';
  }

  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);

  List<EmergencyContact> get selectedContacts =>
      List.unmodifiable(_contacts.where((c) => c.isSelected));

  bool get isInitialized => _isInitialized;
  bool get hasPendingSync => _hasPendingSync;
  String? get lastSyncError => _lastSyncError;

  /// Updates the active user scope on login, registration, session restore, or account switch.
  Future<void> setAuthContext({
    String? userId,
    String? accessToken,
    bool isOfflineDemo = false,
    bool syncFromBackend = true,
    http.Client? client,
  }) async {
    final nextAuthenticated = userId != null &&
        userId.isNotEmpty &&
        !isOfflineDemo &&
        (accessToken?.isNotEmpty ?? false);
    final nextScope = nextAuthenticated
        ? 'user_${userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}'
        : 'guest';

    final scopeChanged = nextScope != _loadedScopeKey;
    final tokenChanged = accessToken != _accessToken;

    _activeUserId = userId;
    _accessToken = accessToken;
    _isOfflineDemo = isOfflineDemo;

    if (scopeChanged || tokenChanged) {
      _contacts.clear();
      _isInitialized = false;
      _loadedScopeKey = null;
      _hasPendingSync = false;
      _lastSyncError = null;
      notifyListeners();
    }

    await ensureLoaded(syncFromBackend: syncFromBackend, client: client);
  }

  /// Clears active user's in-memory contact data immediately on logout.
  void clearForLogout() {
    _contacts.clear();
    _activeUserId = null;
    _accessToken = null;
    _isOfflineDemo = false;
    _loadedScopeKey = null;
    _isInitialized = false;
    _hasPendingSync = false;
    _lastSyncError = null;
    notifyListeners();
  }

  /// Loads persisted contacts for the active scope once, never seeding guest
  /// demo contacts into authenticated accounts.
  Future<void> ensureLoaded({
    bool syncFromBackend = true,
    http.Client? client,
  }) async {
    final currentScope = scopeKey;
    if (_isInitialized && _loadedScopeKey == currentScope) return;
    _isInitialized = true;
    _loadedScopeKey = currentScope;

    if (isAuthenticatedMode) {
      _contacts.clear();
    }

    bool loadedFromDisk = false;
    if (_enablePersistence) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString('$_storageFilePrefix$currentScope');
        if (raw != null && raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            final list = decoded['contacts'] as List<dynamic>? ?? const [];
            _hasPendingSync = decoded['pending_sync'] as bool? ?? false;
            _contacts
              ..clear()
              ..addAll(
                list.map(
                  (e) => EmergencyContact.fromJson(e as Map<String, dynamic>),
                ),
              );
            loadedFromDisk = true;
          } else if (decoded is List<dynamic>) {
            _contacts
              ..clear()
              ..addAll(
                decoded.map(
                  (e) => EmergencyContact.fromJson(e as Map<String, dynamic>),
                ),
              );
            loadedFromDisk = true;
          }
        }
      } catch (_) {
        // Keep empty list for authenticated users if storage read fails.
      }
    }

    if (!isAuthenticatedMode && !loadedFromDisk && _contacts.isEmpty) {
      _contacts.addAll(_defaultStarterContacts());
    }
    notifyListeners();

    if (isAuthenticatedMode && syncFromBackend) {
      if (_hasPendingSync) {
        await _syncToBackend(client: client);
      } else {
        await fetchFromBackend(client: client);
      }
    }
  }

  Future<void> _persist() async {
    if (!_enablePersistence) return;
    final currentScope = scopeKey;
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'pending_sync': _hasPendingSync,
        'contacts': _contacts.map((c) => c.toJson()).toList(),
      });
      await prefs.setString('$_storageFilePrefix$currentScope', payload);
    } catch (_) {
      // Ignore persistence failures gracefully in sandboxed or test environments.
    }
  }

  /// Applies contacts received from GET /api/v1/profile/me without
  /// overwriting unsynced local edits or leaking into guest mode.
  Future<void> applyBackendContacts(List<dynamic> rawContacts) async {
    if (!isAuthenticatedMode) return;
    if (_hasPendingSync) {
      await _syncToBackend();
      return;
    }

    final previousSelectedById = <String, bool>{
      for (final c in _contacts) c.id: c.isSelected,
    };
    final previousSelectedByPhone = <String, bool>{
      for (final c in _contacts) c.phone: c.isSelected,
    };

    final parsed = <EmergencyContact>[];
    for (final item in rawContacts) {
      if (item is! Map<String, dynamic>) continue;
      final id = item['id']?.toString() ?? '';
      final name = item['name']?.toString() ?? '';
      final phone = item['phone']?.toString() ?? '';
      final relation = item['relation']?.toString() ?? 'Trusted Contact';
      if (name.isEmpty || phone.isEmpty) continue;
      final preservedSelected = previousSelectedById[id] ??
          previousSelectedByPhone[phone] ??
          true;
      parsed.add(
        EmergencyContact(
          id: id.isEmpty
              ? DateTime.now().microsecondsSinceEpoch.toString()
              : id,
          name: name,
          phone: phone,
          relation: relation,
          isSelected: preservedSelected,
        ),
      );
    }

    _contacts
      ..clear()
      ..addAll(parsed);
    _lastSyncError = null;
    notifyListeners();
    await _persist();
  }

  /// Fetches authenticated user's contacts from GET /api/v1/profile/me.
  /// Never overwrites existing cached contacts on network/server failure.
  Future<bool> fetchFromBackend({http.Client? client}) async {
    if (!isAuthenticatedMode) return false;
    final token = _accessToken!;
    final httpClient = client ?? _injectedClient ?? http.Client();
    final ownsClient = client == null && _injectedClient == null;
    try {
      final response = await httpClient
          .get(
            Uri.parse('${ApiService.baseUrl}/profile/me'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final rawContacts = data['contacts'] as List<dynamic>? ?? const [];
        await applyBackendContacts(rawContacts);
        return true;
      }

      _lastSyncError = 'Could not load contacts (HTTP ${response.statusCode}).';
      return false;
    } catch (_) {
      _lastSyncError = 'Offline — showing cached contacts for your account.';
      return false;
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  Future<bool> _syncToBackend({http.Client? client}) async {
    if (!isAuthenticatedMode) return false;
    final token = _accessToken!;
    final httpClient = client ?? _injectedClient ?? http.Client();
    final ownsClient = client == null && _injectedClient == null;
    try {
      final payload = {
        'contacts': _contacts
            .take(10)
            .map(
              (c) => {
                'id': c.id,
                'name': c.name,
                'phone': c.phone,
                'relation': c.relation,
                'is_primary': c.isSelected,
              },
            )
            .toList(),
      };
      final response = await httpClient
          .put(
            Uri.parse('${ApiService.baseUrl}/profile/contacts'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        _hasPendingSync = false;
        _lastSyncError = null;
        if (decoded is List<dynamic>) {
          await applyBackendContacts(decoded);
        } else {
          await _persist();
        }
        return true;
      }

      _hasPendingSync = true;
      _lastSyncError = 'Could not sync contacts (HTTP ${response.statusCode}).';
      await _persist();
      return false;
    } catch (_) {
      _hasPendingSync = true;
      _lastSyncError = 'Offline — contact changes saved locally to sync later.';
      await _persist();
      return false;
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  Future<void> addContact({
    required String name,
    required String phone,
    String relation = 'Trusted Contact',
    bool isSelected = true,
    http.Client? client,
  }) async {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    if (trimmedName.isEmpty || trimmedPhone.isEmpty) return;

    final contact = EmergencyContact(
      id: 'contact_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmedName,
      phone: trimmedPhone,
      relation: relation.trim().isEmpty ? 'Trusted Contact' : relation.trim(),
      isSelected: isSelected,
    );
    _contacts.add(contact);
    if (isAuthenticatedMode) {
      _hasPendingSync = true;
    }
    notifyListeners();
    await _persist();
    if (isAuthenticatedMode) {
      await _syncToBackend(client: client);
    }
  }

  Future<void> updateContact(
    EmergencyContact updated, {
    http.Client? client,
  }) async {
    final idx = _contacts.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _contacts[idx] = updated;
    if (isAuthenticatedMode) {
      _hasPendingSync = true;
    }
    notifyListeners();
    await _persist();
    if (isAuthenticatedMode) {
      await _syncToBackend(client: client);
    }
  }

  Future<void> removeContact(String id, {http.Client? client}) async {
    _contacts.removeWhere((c) => c.id == id);
    if (isAuthenticatedMode) {
      _hasPendingSync = true;
    }
    notifyListeners();
    await _persist();
    if (isAuthenticatedMode) {
      await _syncToBackend(client: client);
    }
  }

  Future<void> toggleSelection(String id) async {
    final idx = _contacts.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    _contacts[idx] =
        _contacts[idx].copyWith(isSelected: !_contacts[idx].isSelected);
    notifyListeners();
    await _persist();
  }
}
