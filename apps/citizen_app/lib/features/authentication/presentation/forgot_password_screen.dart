import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_config.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 6: `/auth/forgot-password` — Password reset request screen.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendPasswordReset(email: _emailController.text);
      if (mounted) {
        setState(() => _submitted = true);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CitizenPageScaffold(
      title: 'Reset Password',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Forgot Your Password?',
                style: CityFixTypography.headlineLarge,
              ),
              const SizedBox(height: CityFixSpacing.xs),
              const Text(
                'Enter the email address associated with your CityFix account.',
                style: CityFixTypography.bodyMedium,
              ),
              const SizedBox(height: CityFixSpacing.lg),
              CityFixTextField(
                controller: _emailController,
                label: 'Email Address',
                hintText: 'name@example.com',
                prefixIcon: CityFixIcons.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _sendReset(),
                validator: CitizenValidators.email,
              ),
              const SizedBox(height: CityFixSpacing.lg),
              CityFixButton(
                label: 'Send Reset Request',
                isExpanded: true,
                size: CityFixButtonSize.large,
                isLoading: _isSubmitting,
                onPressed: _sendReset,
              ),
              if (_submitted) ...<Widget>[
                const SizedBox(height: CityFixSpacing.lg),
                CityFixCard(
                  borderColor: CityFixColors.borderTint(CityFixColors.success),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Row(
                        children: <Widget>[
                          Icon(
                            CityFixIcons.check,
                            color: CityFixColors.success,
                            size: 20,
                          ),
                          SizedBox(width: CityFixSpacing.xs),
                          Expanded(
                            child: Text(
                              'Reset Request Recorded',
                              style: CityFixTypography.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: CityFixSpacing.xs),
                      Text(
                        AppConfig.isFirebaseRuntimeConnected
                            ? 'A password reset email has been dispatched to ${_emailController.text.trim()}.'
                            : 'Local UI session active (Firebase Auth is not yet configured). Use Sign In or Sign Up to continue.',
                        style: CityFixTypography.bodySmall,
                      ),
                      const SizedBox(height: CityFixSpacing.sm),
                      CityFixButton(
                        label: 'Back to Sign In',
                        variant: CityFixButtonVariant.outlined,
                        size: CityFixButtonSize.small,
                        onPressed: () => context.go('/auth/sign-in'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
