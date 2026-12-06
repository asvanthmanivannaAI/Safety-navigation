// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/auth_service.dart';
import '../services/emergency_contacts_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_trusted_contact_dialog.dart';
import '../widgets/common/safe_common_widgets.dart';
import 'auth/login_screen.dart';
import 'settings_screen.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  final EmergencyContactsService? contactsService;
  final AuthService? authService;
  final http.Client? httpClient;

  const ProfileScreen({
    super.key,
    this.contactsService,
    this.authService,
    this.httpClient,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final EmergencyContactsService _contactsService;
  late final AuthService _authService;
  bool _isLoadingProfile = false;
  bool _wasAuthenticated = false;
  String? _profileError;

  @override
  void initState() {
    super.initState();
    _contactsService =
        widget.contactsService ?? EmergencyContactsService.instance;
    _authService = widget.authService ?? AuthService.instance;
    _wasAuthenticated = _authService.isAuthenticated;
    _contactsService.addListener(_onContactsChanged);
    _authService.addListener(_onAuthChanged);
    _contactsService.ensureLoaded();
    if (_authService.isAuthenticated) {
      _refreshProfile();
    }
  }

  @override
  void dispose() {
    _contactsService.removeListener(_onContactsChanged);
    _authService.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onContactsChanged() {
    if (mounted) setState(() {});
  }

  void _onAuthChanged() {
    final nowAuth = _authService.isAuthenticated;
    if (nowAuth && !_wasAuthenticated) {
      _wasAuthenticated = true;
      _contactsService.ensureLoaded();
      _refreshProfile();
    } else if (!nowAuth) {
      _wasAuthenticated = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _refreshProfile() async {
    if (!_authService.isAuthenticated) return;
    setState(() {
      _isLoadingProfile = true;
      _profileError = null;
    });
    final res = await _authService.fetchProfile(client: widget.httpClient);
    if (!mounted) return;
    setState(() {
      _isLoadingProfile = false;
      _profileError = res.success ? null : res.errorMessage;
    });
  }

  void _addContactDialog() {
    showDialog<void>(
      context: context,
      builder: (_) =>
          AddTrustedContactDialog(contactsService: _contactsService),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      safeFadeSlideRoute(const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final contacts = _contactsService.contacts;
    final selectedCount = _contactsService.selectedContacts.length;
    final session = _authService.currentSession;
    final isAuthenticated = _authService.isAuthenticated;
    final isOfflineDemo = _authService.isOfflineDemo;

    final String displayName;
    final String initials;
    final String badgeLabel;
    final SafeStatusTone badgeTone;
    final String displayPhone;
    final String displayEmail;
    final String identityNote;

    if (isAuthenticated && session != null) {
      displayName = session.fullName.trim().isNotEmpty
          ? session.fullName.trim()
          : 'SafeRoute User';
      initials = session.initials;
      badgeLabel = 'AUTHENTICATED';
      badgeTone = SafeStatusTone.teal;
      displayPhone = (session.phone?.trim().isNotEmpty ?? false)
          ? session.phone!.trim()
          : 'No phone number added';
      displayEmail = session.email.trim().isNotEmpty
          ? session.email.trim()
          : 'No email available';
      identityNote = 'Signed in with your verified SafeRoute account.';
    } else if (isOfflineDemo && session != null) {
      displayName = session.fullName.trim().isNotEmpty
          ? session.fullName.trim()
          : 'Guest Demo User';
      initials = session.initials;
      badgeLabel = l10n.profileDemoBadge;
      badgeTone = SafeStatusTone.blue;
      displayPhone = (session.phone?.trim().isNotEmpty ?? false)
          ? session.phone!.trim()
          : 'Offline demo session';
      displayEmail = session.email.trim().isNotEmpty
          ? session.email.trim()
          : 'Not synced with server';
      identityNote = l10n.profileDemoIdentityNote;
    } else {
      displayName = 'Guest User';
      initials = 'G';
      badgeLabel = 'GUEST MODE';
      badgeTone = SafeStatusTone.amber;
      displayPhone = 'Not signed in';
      displayEmail = 'Sign in or register to sync your profile';
      identityNote =
          'Guest mode active. Sign in with an account to load your saved profile.';
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        toolbarHeight: textScale > 1.1 ? 64 : null,
        title: Text(
          l10n.profileTitle,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(height: 1.18),
        ),
        actions: [
          IconButton(
            key: const ValueKey('profile_settings_icon_btn'),
            tooltip: l10n.commonSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Clean User Identity Card with honest Demo Profile label
                  SafeSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor:
                          AppTheme.accentTeal.withValues(alpha: 0.14),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accentTealDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                displayName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              SafeStatusPill(
                                label: badgeLabel,
                                tone: badgeTone,
                                maxLines: 2,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            displayPhone,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.textDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayEmail,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (_isLoadingProfile)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 4),
                              child: LinearProgressIndicator(minHeight: 2),
                            ),
                          if (_profileError != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _profileError!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.alertRed,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _refreshProfile,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          Text(
                            identityNote,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                              height: 1.3,
                            ),
                          ),
                          if (!isAuthenticated) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              key: const ValueKey('profile_guest_signin_btn'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  safeFadeSlideRoute(const LoginScreen()),
                                );
                              },
                              icon: const Icon(Icons.login_rounded, size: 17),
                              label: Text(l10n.loginTitle),
                            ),
                          ],
                        ],
                      ),
                    ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 2. Trusted Emergency Contacts Section
                  SafeSectionHeader(
                    title: l10n.profileTrustedContactsTitle,
                    subtitle: l10n.profileContactsSelectedCount(
                      selectedCount,
                      contacts.length,
                    ),
                    actionLabel: l10n.profileAddContact,
                    actionIcon: Icons.person_add_alt_1_rounded,
                    onActionTap: _addContactDialog,
                  ),
                  const SizedBox(height: 10),

                  SafeSurfaceCard(
                    padding: EdgeInsets.zero,
                    child: contacts.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.profileNoContacts,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryNavy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.profileAddContactPrompt,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: _addContactDialog,
                                  icon: const Icon(
                                    Icons.add_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.profileAddFirstContact),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              for (int i = 0; i < contacts.length; i++) ...[
                                if (i > 0) const Divider(height: 1),
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  leading: Checkbox(
                                    key: ValueKey(
                                      'profile_contact_checkbox_${contacts[i].id}',
                                    ),
                                    value: contacts[i].isSelected,
                                    activeColor: AppTheme.accentTeal,
                                    onChanged: (_) => _contactsService
                                        .toggleSelection(contacts[i].id),
                                  ),
                                  title: Text(
                                    contacts[i].name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                      color: AppTheme.primaryNavy,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${contacts[i].phone} • ${contacts[i].relation}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    key: ValueKey(
                                      'profile_contact_delete_${contacts[i].id}',
                                    ),
                                    tooltip: l10n.profileRemoveContactTooltip,
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppTheme.alertRed,
                                      size: 20,
                                    ),
                                    onPressed: () => _contactsService
                                        .removeContact(contacts[i].id),
                                  ),
                                ),
                              ],
                            ],
                          ),
                  ),

                  const SizedBox(height: 24),

                  // 3. Dedicated Settings Entry Card
                  SafeSectionHeader(
                    title: l10n.profileSettingsSectionTitle,
                  ),
                  const SizedBox(height: 10),
                  SafeSurfaceCard(
                    key: const ValueKey('profile_open_settings_card'),
                    padding: EdgeInsets.zero,
                    onTap: _openSettings,
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryNavy.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: AppTheme.primaryNavy,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.profileSettingsCardTitle,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      subtitle: Text(
                        l10n.profileSettingsCardSub,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 4. Logout Button
                  OutlinedButton.icon(
                    key: const ValueKey('profile_logout_btn'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.alertRed,
                      side: const BorderSide(
                        color: AppTheme.alertRed,
                        width: 1.5,
                      ),
                    ),
                    onPressed: () async {
                      await _authService.logout();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        safeFadeSlideRoute(const WelcomeScreen()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(l10n.profileLogout),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
