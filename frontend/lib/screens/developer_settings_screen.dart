import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/developer_mode_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';

class DeveloperSettingsScreen extends StatefulWidget {
  final Future<Map<String, dynamic>> Function()? healthChecker;

  const DeveloperSettingsScreen({super.key, this.healthChecker});

  @override
  State<DeveloperSettingsScreen> createState() =>
      _DeveloperSettingsScreenState();
}

class _DeveloperSettingsScreenState extends State<DeveloperSettingsScreen> {
  late final TextEditingController _backendUrlController;
  bool _isCheckingApi = false;
  Map<String, dynamic>? _apiStatus;
  String? _backendUrlError;

  @override
  void initState() {
    super.initState();
    _backendUrlController = TextEditingController(text: ApiService.baseUrl);
    _fetchApiHealth();
  }

  @override
  void dispose() {
    _backendUrlController.dispose();
    super.dispose();
  }

  Future<void> _fetchApiHealth() async {
    setState(() => _isCheckingApi = true);
    final checker = widget.healthChecker ?? ApiService.checkHealth;
    final res = await checker();
    if (!mounted) return;
    setState(() {
      _isCheckingApi = false;
      _apiStatus = res;
    });
  }

  Future<void> _saveAndTestBackendUrl() async {
    final raw = _backendUrlController.text.trim();
    final parsed = Uri.tryParse(raw);
    if (raw.isEmpty ||
        parsed == null ||
        !(parsed.scheme == 'http' || parsed.scheme == 'https') ||
        parsed.host.isEmpty) {
      setState(() {
        _backendUrlError =
            'Enter a valid URL (e.g. ${ApiService.productionBaseUrl})';
      });
      return;
    }
    setState(() => _backendUrlError = null);
    await ApiService.saveBaseUrlOverride(raw);
    _backendUrlController.text = ApiService.baseUrl;
    await _fetchApiHealth();
  }

  Future<void> _resetToProduction() async {
    setState(() => _backendUrlError = null);
    await ApiService.saveBaseUrlOverride(null);
    _backendUrlController.text = ApiService.baseUrl;
    await _fetchApiHealth();
  }

  Future<void> _disableDeveloperMode() async {
    await DeveloperModeService.instance.setEnabled(false);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final isOnline = _apiStatus?['success'] == true;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Developer Settings'),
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
                  const SafeNoticeBanner(
                    title: 'Developer Mode Active',
                    message:
                        'Use these controls to test custom or local SafeRoute backend endpoints. Reset to restore the production cloud server.',
                    tone: SafeNoticeTone.info,
                  ),
                  const SizedBox(height: 18),
                  SafeSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.settingsApiStatusTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SafeStatusPill(
                              label: _isCheckingApi
                                  ? l10n.settingsStatusChecking
                                  : (isOnline
                                      ? l10n.settingsStatusOnline
                                      : l10n.settingsStatusOffline),
                              tone: isOnline
                                  ? SafeStatusTone.teal
                                  : SafeStatusTone.amber,
                              showDot: true,
                              maxLines: 2,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.settingsEndpointLabel(
                            '${ApiService.baseUrl}/health/',
                          ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const ValueKey('dev_backend_url_field'),
                          controller: _backendUrlController,
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: 'Backend API URL',
                            hintText: ApiService.productionBaseUrl,
                            errorText: _backendUrlError,
                            isDense: true,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ElevatedButton.icon(
                              key: const ValueKey('dev_save_backend_url_btn'),
                              onPressed: _isCheckingApi
                                  ? null
                                  : _saveAndTestBackendUrl,
                              icon: const Icon(Icons.save_rounded, size: 17),
                              label: const Text('Save & Test'),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('dev_reset_backend_url_btn'),
                              onPressed:
                                  _isCheckingApi ? null : _resetToProduction,
                              icon: const Icon(
                                Icons.restart_alt_rounded,
                                size: 17,
                              ),
                              label: const Text('Reset to Production'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    key: const ValueKey('dev_disable_mode_btn'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.alertRed,
                      side: const BorderSide(
                        color: AppTheme.alertRed,
                        width: 1.5,
                      ),
                    ),
                    onPressed: _disableDeveloperMode,
                    icon: const Icon(Icons.visibility_off_rounded, size: 18),
                    label: const Text('Turn Off Developer Mode'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
