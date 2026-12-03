import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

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
      id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      relation: json['relation']?.toString() ?? 'Trusted Contact',
      isSelected: json['is_selected'] as bool? ?? true,
    );
  }
}

/// Shared store managing trusted emergency contacts with optional local file persistence.
class EmergencyContactsService extends ChangeNotifier {
  static final EmergencyContactsService instance = EmergencyContactsService._internal();

  static const String _storageFileName = 'saferoute_trusted_contacts.json';

  final List<EmergencyContact> _contacts;
  final bool _enablePersistence;
  bool _isInitialized = false;

  EmergencyContactsService._internal()
      : _enablePersistence = !kIsWeb,
        _contacts = List<EmergencyContact>.from(_defaultStarterContacts());

  @visibleForTesting
  EmergencyContactsService.forTest({List<EmergencyContact>? initialContacts})
      : _enablePersistence = false,
        _isInitialized = true,
        _contacts = List<EmergencyContact>.from(initialContacts ?? _defaultStarterContacts());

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

  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);

  List<EmergencyContact> get selectedContacts =>
      List.unmodifiable(_contacts.where((c) => c.isSelected));

  bool get isInitialized => _isInitialized;

  /// Loads persisted contacts once from device storage, gracefully falling back on tests/web.
  Future<void> ensureLoaded() async {
    if (_isInitialized) return;
    _isInitialized = true;

    if (!_enablePersistence) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$_storageFileName');
      if (await file.exists()) {
        final raw = await file.readAsString();
        final decoded = jsonDecode(raw) as List<dynamic>;
        _contacts
          ..clear()
          ..addAll(decoded.map((e) => EmergencyContact.fromJson(e as Map<String, dynamic>)));
        notifyListeners();
      }
    } catch (_) {
      // Safe fallback to starter contacts when storage plugin is unavailable (e.g. unit tests)
    }
  }

  Future<void> _persist() async {
    if (!_enablePersistence) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$_storageFileName');
      final encoded = jsonEncode(_contacts.map((c) => c.toJson()).toList());
      await file.writeAsString(encoded);
    } catch (_) {
      // Ignore persistence failures gracefully in sandboxed or test environments
    }
  }

  Future<void> addContact({
    required String name,
    required String phone,
    String relation = 'Trusted Contact',
    bool isSelected = true,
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
    notifyListeners();
    await _persist();
  }

  Future<void> updateContact(EmergencyContact updated) async {
    final idx = _contacts.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _contacts[idx] = updated;
    notifyListeners();
    await _persist();
  }

  Future<void> removeContact(String id) async {
    _contacts.removeWhere((c) => c.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleSelection(String id) async {
    final idx = _contacts.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    _contacts[idx] = _contacts[idx].copyWith(isSelected: !_contacts[idx].isSelected);
    notifyListeners();
    await _persist();
  }
}
