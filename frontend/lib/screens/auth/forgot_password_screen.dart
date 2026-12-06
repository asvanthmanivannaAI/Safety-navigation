// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../services/auth_service.dart';
import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/safe_common_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String? initialEmail;
  final http.Client? httpClient;

  const ForgotPasswordScreen({
    super.key,
    this.initialEmail,
    this.httpClient,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _codeRequested = false;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: (widget.initialEmail ?? '').trim(),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    if (_isSubmitting) return;
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;

    final l10n = LocaleController.l10nOf(context);
    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final result = await AuthService.instance.forgotPassword(
      email: _emailController.text,
      client: widget.httpClient,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success) {
      setState(() {
        _statusMessage =
            result.errorMessage ?? 'Could not process password reset request.';
        _statusIsError = true;
      });
      return;
    }

    setState(() {
      _codeRequested = true;
      _statusMessage = result.message ?? l10n.forgotPasswordCodeSentMsg;
      _statusIsError = false;
    });
  }

  Future<void> _handleResetPassword() async {
    if (_isSubmitting) return;
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;

    final l10n = LocaleController.l10nOf(context);
    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final result = await AuthService.instance.resetPassword(
      email: _emailController.text,
      code: _codeController.text,
      newPassword: _passwordController.text,
      client: widget.httpClient,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success) {
      setState(() {
        _statusMessage = result.errorMessage ?? 'Could not reset password.';
        _statusIsError = true;
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message ?? l10n.forgotPasswordResetSuccessMsg),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final normalizedEmail = _emailController.text.trim().toLowerCase();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(l10n.forgotPasswordTitle),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _codeRequested
                        ? l10n.forgotPasswordResetHeading
                        : l10n.forgotPasswordHeading,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _codeRequested
                        ? l10n.forgotPasswordResetSubtitle(normalizedEmail)
                        : l10n.forgotPasswordSubtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (_statusMessage != null) ...[
                    SafeNoticeBanner(
                      key: const ValueKey('forgot_password_status_banner'),
                      title: l10n.forgotPasswordTitle,
                      message: _statusMessage!,
                      tone: _statusIsError
                          ? SafeNoticeTone.warning
                          : SafeNoticeTone.info,
                    ),
                    const SizedBox(height: 16),
                  ],

                  SafeSurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: _codeRequested
                        ? Form(
                            key: _resetFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  key: const ValueKey('reset_code_field'),
                                  controller: _codeController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 6,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(6),
                                  ],
                                  decoration: InputDecoration(
                                    labelText: l10n.forgotPasswordCodeLabel,
                                    counterText: '',
                                    prefixIcon: const Icon(
                                      Icons.pin_outlined,
                                      color: AppTheme.accentTealDark,
                                    ),
                                  ),
                                  validator: (value) {
                                    final cleaned = (value ?? '').trim();
                                    if (!RegExp(r'^\d{6}$').hasMatch(cleaned)) {
                                      return l10n.verifyEmailCodeError;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  key: const ValueKey(
                                      'reset_new_password_field'),
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    labelText:
                                        l10n.forgotPasswordNewPasswordLabel,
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
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.length < 8) {
                                      return l10n
                                          .forgotPasswordPasswordLengthError;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  key: const ValueKey(
                                      'reset_confirm_password_field'),
                                  controller: _confirmPasswordController,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    labelText:
                                        l10n.forgotPasswordConfirmPasswordLabel,
                                    prefixIcon: const Icon(
                                      Icons.lock_reset_outlined,
                                      color: AppTheme.accentTealDark,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value != _passwordController.text) {
                                      return l10n
                                          .forgotPasswordPasswordMismatchError;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),
                                ElevatedButton(
                                  key: const ValueKey('reset_submit_btn'),
                                  onPressed: _isSubmitting
                                      ? null
                                      : _handleResetPassword,
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(l10n.forgotPasswordResetBtn),
                                ),
                                const SizedBox(height: 10),
                                TextButton(
                                  key: const ValueKey(
                                      'forgot_password_change_email_btn'),
                                  onPressed: _isSubmitting
                                      ? null
                                      : () => setState(() {
                                            _codeRequested = false;
                                            _statusMessage = null;
                                            _statusIsError = false;
                                          }),
                                  child: Text(
                                    l10n.forgotPasswordChangeEmailBtn,
                                    style: const TextStyle(
                                      color: AppTheme.accentTealDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Form(
                            key: _emailFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  key: const ValueKey(
                                      'forgot_password_email_field'),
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
                                const SizedBox(height: 18),
                                ElevatedButton(
                                  key: const ValueKey(
                                      'forgot_password_send_btn'),
                                  onPressed:
                                      _isSubmitting ? null : _handleSendCode,
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(l10n.forgotPasswordSendBtn),
                                ),
                              ],
                            ),
                          ),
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
