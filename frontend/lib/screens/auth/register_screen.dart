// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/safe_common_widgets.dart';
import '../main_navigation.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _agreedToTerms = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final l10n = LocaleController.l10nOf(context);
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.registerTermsRequiredMsg),
        ),
      );
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    final result = await AuthService.instance.register(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      preferredLanguage: LocaleController.instance.currentLanguage.code,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Registration failed.'),
          backgroundColor: AppTheme.alertRed,
        ),
      );
      return;
    }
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
        title: Text(l10n.registerTitle),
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
                            label: l10n.registerDemoBadge,
                            tone: SafeStatusTone.blue,
                            icon: Icons.info_outline_rounded,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.registerHeading,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.registerSubtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),

                    SafeNoticeBanner(
                      title: l10n.registerDemoNoticeTitle,
                      message: l10n.registerDemoNoticeMessage,
                      tone: SafeNoticeTone.info,
                    ),
                    const SizedBox(height: 18),

                    SafeSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const ValueKey('register_name_field'),
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: l10n.registerFullNameLabel,
                              hintText: l10n.registerFullNameHint,
                              prefixIcon: const Icon(
                                Icons.person_outline,
                                color: AppTheme.accentTealDark,
                              ),
                            ),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                    ? l10n.registerFullNameError
                                    : null,
                          ),
                          const SizedBox(height: 14),

                          TextFormField(
                            key: const ValueKey('register_email_field'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: l10n.loginEmailLabel,
                              hintText: l10n.registerEmailHint,
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                color: AppTheme.accentTealDark,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || !value.contains('@')) {
                                return l10n.registerEmailError;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

                          TextFormField(
                            key: const ValueKey('register_phone_field'),
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: l10n.registerPhoneLabel,
                              hintText: l10n.registerPhoneHint,
                              prefixIcon: const Icon(
                                Icons.phone_outlined,
                                color: AppTheme.accentTealDark,
                              ),
                            ),
                            validator: (value) =>
                                (value == null || value.trim().length < 8)
                                    ? l10n.registerPhoneError
                                    : null,
                          ),
                          const SizedBox(height: 14),

                          TextFormField(
                            key: const ValueKey('register_password_field'),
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
                            validator: (value) =>
                                (value == null || value.length < 6)
                                    ? l10n.loginPasswordLengthError
                                    : null,
                          ),
                          const SizedBox(height: 12),

                          CheckboxListTile(
                            key: const ValueKey('register_terms_checkbox'),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: AppTheme.accentTeal,
                            value: _agreedToTerms,
                            onChanged: (val) =>
                                setState(() => _agreedToTerms = val ?? false),
                            title: Text(
                              l10n.registerTermsAgree,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          ElevatedButton(
                            key: const ValueKey('register_submit_btn'),
                            onPressed: _isLoading ? null : _handleRegister,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(l10n.registerSubmitButton),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.registerHaveAccountPrompt,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              safeFadeSlideRoute(const LoginScreen()),
                            );
                          },
                          child: Text(
                            l10n.loginTitle,
                            style: const TextStyle(
                              color: AppTheme.accentTealDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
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
