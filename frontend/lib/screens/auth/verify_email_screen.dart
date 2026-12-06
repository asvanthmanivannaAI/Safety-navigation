// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../services/auth_service.dart';
import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/safe_common_widgets.dart';
import '../main_navigation.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;
  final String? initialMessage;
  final http.Client? httpClient;
  final int? initialCooldownSeconds;

  const VerifyEmailScreen({
    super.key,
    required this.email,
    this.initialMessage,
    this.httpClient,
    this.initialCooldownSeconds,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  bool _isSubmitting = false;
  bool _isResending = false;
  int _cooldownRemaining = 0;
  Timer? _cooldownTimer;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _statusMessage = widget.initialMessage;
    final authCooldown =
        AuthService.instance.remainingResendCooldownSeconds(widget.email);
    final effectiveCooldown = authCooldown > 0
        ? authCooldown
        : (widget.initialCooldownSeconds ?? 0);
    if (effectiveCooldown > 0) {
      _startCooldown(effectiveCooldown);
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownRemaining = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownRemaining <= 1) {
        timer.cancel();
        setState(() => _cooldownRemaining = 0);
      } else {
        setState(() => _cooldownRemaining -= 1);
      }
    });
  }

  Future<void> _handleVerify() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = LocaleController.l10nOf(context);
    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final result = await AuthService.instance.verifyEmail(
      email: widget.email,
      code: _codeController.text,
      client: widget.httpClient,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!result.success || !AuthService.instance.isAuthenticated) {
      setState(() {
        _statusMessage =
            result.errorMessage ?? 'Invalid or expired verification code.';
        _statusIsError = true;
      });
      return;
    }

    setState(() {
      _statusMessage = l10n.verifyEmailSuccessMsg;
      _statusIsError = false;
    });

    Navigator.pushAndRemoveUntil(
      context,
      safeFadeSlideRoute(const MainNavigation()),
      (route) => false,
    );
  }

  Future<void> _handleResend() async {
    if (_isResending || _cooldownRemaining > 0) return;
    setState(() {
      _isResending = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final result = await AuthService.instance.resendVerification(
      email: widget.email,
      client: widget.httpClient,
    );

    if (!mounted) return;
    setState(() => _isResending = false);

    if (result.success) {
      _startCooldown(60);
      setState(() {
        _statusMessage = result.message ??
            'If an unverified account exists for this email, a new verification code has been sent.';
        _statusIsError = false;
      });
    } else {
      setState(() {
        _statusMessage =
            result.errorMessage ?? 'Could not resend verification code.';
        _statusIsError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final normalizedEmail = widget.email.trim().toLowerCase();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text(l10n.verifyEmailTitle),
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
                    Text(
                      l10n.verifyEmailHeading,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.verifyEmailSubtitle(normalizedEmail),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (_statusMessage != null) ...[
                      SafeNoticeBanner(
                        key: const ValueKey('verify_email_status_banner'),
                        title: _statusIsError
                            ? l10n.verifyEmailTitle
                            : l10n.verifyEmailHeading,
                        message: _statusMessage!,
                        tone: _statusIsError
                            ? SafeNoticeTone.warning
                            : SafeNoticeTone.info,
                      ),
                      const SizedBox(height: 16),
                    ],

                    SafeSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const ValueKey('verify_email_code_field'),
                            controller: _codeController,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: InputDecoration(
                              labelText: l10n.verifyEmailCodeLabel,
                              counterText: '',
                              prefixIcon: const Icon(
                                Icons.mark_email_read_outlined,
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
                          const SizedBox(height: 18),
                          ElevatedButton(
                            key: const ValueKey('verify_email_submit_btn'),
                            onPressed: _isSubmitting ? null : _handleVerify,
                            child: _isSubmitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(l10n.verifyEmailSubmitBtn),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            key: const ValueKey('verify_email_resend_btn'),
                            onPressed: (_isResending || _cooldownRemaining > 0)
                                ? null
                                : _handleResend,
                            child: Text(
                              _cooldownRemaining > 0
                                  ? l10n.verifyEmailResendCooldown(
                                      _cooldownRemaining,
                                    )
                                  : l10n.verifyEmailResendBtn,
                              style: const TextStyle(
                                color: AppTheme.accentTealDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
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
