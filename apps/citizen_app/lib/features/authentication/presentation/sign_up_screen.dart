import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 5: `/auth/sign-up` — Citizen registration leading to OTP & India PIN setup.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submitSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final session = await ref
          .read(authControllerProvider.notifier)
          .signUp(
            displayName: _nameController.text,
            email: _emailController.text,
            phoneNumber: _phoneController.text,
            password: _passwordController.text,
          );
      if (!mounted) return;
      if (session.isAuthenticated) {
        context.go('/setup/profile');
      } else {
        unawaited(context.push('/auth/otp'));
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
      title: 'Create Account',
      onBackPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/welcome');
        }
      },
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Join CityFix India',
                style: CityFixTypography.headlineLarge,
              ),
              const SizedBox(height: CityFixSpacing.xxs),
              const Text(
                'Create your citizen account to report civic issues and track municipal resolutions.',
                style: CityFixTypography.bodyMedium,
              ),
              const SizedBox(height: CityFixSpacing.lg),
              CityFixTextField(
                controller: _nameController,
                label: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: CityFixIcons.profile,
                textInputAction: TextInputAction.next,
                validator: (val) =>
                    CitizenValidators.requiredField(val, 'Full name'),
              ),
              const SizedBox(height: CityFixSpacing.sm),
              CityFixTextField(
                controller: _emailController,
                label: 'Email Address',
                hintText: 'name@example.com',
                prefixIcon: CityFixIcons.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: CitizenValidators.email,
              ),
              const SizedBox(height: CityFixSpacing.sm),
              CityFixTextField(
                controller: _phoneController,
                label: 'Indian Mobile Number (Optional)',
                hintText: '+91 98XXXXXXXX',
                prefixIcon: CityFixIcons.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: CitizenValidators.optionalIndianPhone,
              ),
              const SizedBox(height: CityFixSpacing.sm),
              CityFixTextField(
                controller: _passwordController,
                label: 'Password',
                hintText: 'Minimum 6 characters',
                prefixIcon: CityFixIcons.lock,
                obscureText: _obscurePassword,
                suffixIcon: _obscurePassword
                    ? CityFixIcons.visibility
                    : CityFixIcons.visibilityOff,
                onSuffixTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                textInputAction: TextInputAction.next,
                validator: CitizenValidators.password,
              ),
              const SizedBox(height: CityFixSpacing.sm),
              CityFixTextField(
                controller: _confirmController,
                label: 'Confirm Password',
                hintText: 'Re-enter password',
                prefixIcon: CityFixIcons.lock,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitSignUp(),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (val != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: CityFixSpacing.xl),
              CityFixButton(
                label: 'Create Account',
                isExpanded: true,
                size: CityFixButtonSize.large,
                trailingIcon: Icons.arrow_forward_rounded,
                isLoading: _isSubmitting,
                onPressed: _submitSignUp,
              ),
              const SizedBox(height: CityFixSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  const Text(
                    'Already have an account?',
                    style: CityFixTypography.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => context.go('/auth/sign-in'),
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
