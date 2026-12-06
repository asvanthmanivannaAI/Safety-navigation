// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/emergency_contacts_service.dart';
import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/safe_common_widgets.dart';
import '../main_navigation.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';
import 'verify_email_screen.dart';

class LoginScreen extends StatefulWidget {
  final http.Client? httpClient;
  final Future<Map<String, dynamic>> Function()? healthChecker;

  const LoginScreen({
    super.key,
    this.httpClient,
    this.healthChecker,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool? _isBackendOnline;

  @override
  void initState() {
    super.initState();
    _checkBackend();
  }

  Future<void> _checkBackend() async {
    final checker = widget.healthChecker ?? ApiService.checkHealth;
    try {
      final res = await checker();
      if (!mounted) return;
      setState(() => _isBackendOnline = res['success'] == true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isBackendOnline = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    final result = await AuthService.instance.login(
      email: _emailController.text,
      password: _passwordController.text,
      client: widget.httpClient,
      allowOfflineDemoFallback: false,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (!result.success) {
      setState(() {
        if ((result.errorMessage ?? '').toLowerCase().contains('unreachable')) {
          _isBackendOnline = false;
        }
      });
      final submittedEmail = _emailController.text.trim().toLowerCase();
      final l10n = LocaleController.l10nOf(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.errorMessage ??
                'Sign-in failed. A live backend connection is required.',
          ),
          backgroundColor: AppTheme.alertRed,
          action: result.requiresVerification
              ? SnackBarAction(
                  label: l10n.loginVerifyAccountAction,
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.push(
                      context,
                      safeFadeSlideRoute(
                        VerifyEmailScreen(
                          email: submittedEmail,
                          initialMessage: result.errorMessage,
                          httpClient: widget.httpClient,
                          initialCooldownSeconds: 0,
                        ),
                      ),
                    );
                  },
                )
              : null,
        ),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      safeFadeSlideRoute(const MainNavigation()),
    );
  }

  void _continueAsGuest() {
    if (AuthService.instance.currentSession != null) {
      AuthService.instance.clearSession();
      unawaited(AuthService.instance.logout());
    }
    unawaited(
      EmergencyContactsService.instance.setAuthContext(
        userId: null,
        isOfflineDemo: false,
        syncFromBackend: false,
      ),
    );
    Navigator.pushReplacement(
      context,
      safeFadeSlideRoute(const MainNavigation()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(l10n.loginTitle),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: SafeStatusPill(
                            label: _isBackendOnline == null
                                ? l10n.homeApiChecking
                                : (_isBackendOnline == true
                                    ? l10n.homeApiConnected
                                    : l10n.homeApiOffline),
                            tone: _isBackendOnline == null
                                ? SafeStatusTone.blue
                                : (_isBackendOnline == true
                                    ? SafeStatusTone.teal
                                    : SafeStatusTone.amber),
                            icon: _isBackendOnline == false
                                ? Icons.cloud_off_rounded
                                : Icons.verified_user_outlined,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.loginHeading,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.loginSubtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (_isBackendOnline == false) ...[
                      const SafeNoticeBanner(
                        key: ValueKey('login_offline_banner'),
                        title: 'Backend Connection Required',
                        message:
                            'Signing in requires a live connection to the SafeRoute server. Check your connection or continue in Guest Mode below.',
                        tone: SafeNoticeTone.warning,
                      ),
                      const SizedBox(height: 18),
                    ],

                    SafeSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const ValueKey('login_email_field'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: l10n.loginEmailLabel,
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                color: AppTheme.accentTealDark,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.loginEmailEmptyError;
                              }
                              if (!value.contains('@')) {
                                return l10n.loginEmailInvalidError;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            key: const ValueKey('login_password_field'),
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: l10n.loginPasswordLabel,
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: AppTheme.accentTealDark,
                              ),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? l10n.commonShowPassword
                                    : l10n.commonHidePassword,
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppTheme.textMuted,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.length < 6) {
                                return l10n.loginPasswordLengthError;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              key: const ValueKey('login_forgot_password_btn'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  safeFadeSlideRoute(
                                    ForgotPasswordScreen(
                                      initialEmail: _emailController.text,
                                      httpClient: widget.httpClient,
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                l10n.loginForgotPassword,
                                style: const TextStyle(
                                  color: AppTheme.accentTealDark,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          ElevatedButton(
                            key: const ValueKey('login_submit_btn'),
                            onPressed: _isLoading ? null : _handleLogin,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(l10n.loginTitle),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.loginNoAccountPrompt,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              safeFadeSlideRoute(const RegisterScreen()),
                            );
                          },
                          child: Text(
                            l10n.loginSignUpAction,
                            style: const TextStyle(
                              color: AppTheme.accentTealDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const ValueKey('login_guest_btn'),
                      onPressed: _continueAsGuest,
                      child: Text(
                        l10n.welcomeExploreGuest,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.accentTealDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
