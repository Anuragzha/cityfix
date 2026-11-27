import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 4: `/auth/sign-in` — Email | Phone tabs, Forgot Password link, Sign Up link.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _phoneFormKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitEmailSignIn() async {
    if (!_emailFormKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signInWithEmail(
            email: _emailController.text,
            password: _passwordController.text,
          );
      if (!mounted) return;
      final profile = ref.read(userProfileProvider);
      if (profile?.pinCode != null && profile!.pinCode!.isNotEmpty) {
        context.go('/home');
      } else {
        context.go('/setup/profile');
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

  Future<void> _submitPhoneOtp() async {
    if (!_phoneFormKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final session = await ref
          .read(authControllerProvider.notifier)
          .requestPhoneOtp(phoneNumber: _phoneController.text);
      if (!mounted) return;
      if (session.isAuthenticated) {
        final profile = ref.read(userProfileProvider);
        if (profile?.pinCode != null && profile!.pinCode!.isNotEmpty) {
          context.go('/home');
        } else {
          context.go('/setup/profile');
        }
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
    final isEmailTab = _tabController.index == 0;

    return CitizenPageScaffold(
      onBackPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/welcome');
        }
      },
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: CityFixSpacing.xl,
              vertical: CityFixSpacing.md,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - CityFixSpacing.xl).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Center(child: CityFixLogoMark(size: 46)),
                      const SizedBox(height: CityFixSpacing.md),
                      const Text(
                        'Welcome Back',
                        textAlign: TextAlign.center,
                        style: CityFixTypography.displaySmall,
                      ),
                      const SizedBox(height: CityFixSpacing.xxs),
                      const Text(
                        'Sign in to continue',
                        textAlign: TextAlign.center,
                        style: CityFixTypography.bodyMedium,
                      ),
                      const SizedBox(height: CityFixSpacing.lg),
                      TabBar(
                        controller: _tabController,
                        tabs: const <Tab>[
                          Tab(text: 'Email'),
                          Tab(text: 'Phone'),
                        ],
                      ),
                      const SizedBox(height: CityFixSpacing.lg),
                      if (isEmailTab)
                        Form(
                          key: _emailFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              CityFixTextField(
                                controller: _emailController,
                                hintText: 'Email Address',
                                prefixIcon: CityFixIcons.email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                validator: CitizenValidators.email,
                              ),
                              const SizedBox(height: CityFixSpacing.sm),
                              CityFixTextField(
                                controller: _passwordController,
                                hintText: 'Password',
                                prefixIcon: CityFixIcons.lock,
                                obscureText: _obscurePassword,
                                suffixIcon: _obscurePassword
                                    ? CityFixIcons.visibility
                                    : CityFixIcons.visibilityOff,
                                onSuffixTap: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submitEmailSignIn(),
                                validator: CitizenValidators.password,
                              ),
                              const SizedBox(height: CityFixSpacing.xs),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () =>
                                      context.push('/auth/forgot-password'),
                                  child: const Text('Forgot Password?'),
                                ),
                              ),
                              const SizedBox(height: CityFixSpacing.sm),
                              CityFixButton(
                                label: 'Sign In',
                                isExpanded: true,
                                size: CityFixButtonSize.large,
                                isLoading: _isSubmitting,
                                onPressed: _submitEmailSignIn,
                              ),
                            ],
                          ),
                        )
                      else
                        Form(
                          key: _phoneFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              CityFixTextField(
                                controller: _phoneController,
                                label: 'Indian Mobile Number',
                                hintText: '+91 98XXXXXXXX',
                                prefixIcon: CityFixIcons.phone,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submitPhoneOtp(),
                                validator: CitizenValidators.indianPhone,
                              ),
                              const SizedBox(height: CityFixSpacing.lg),
                              CityFixButton(
                                label: 'Send OTP',
                                isExpanded: true,
                                size: CityFixButtonSize.large,
                                isLoading: _isSubmitting,
                                onPressed: _submitPhoneOtp,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: CityFixSpacing.lg),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          const Text(
                            "Don't have an account?",
                            style: CityFixTypography.bodySmall,
                          ),
                          TextButton(
                            onPressed: () => context.go('/auth/sign-up'),
                            child: const Text('Sign Up'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: CityFixSpacing.md),
                    child: CityFixSkylineArt(height: 76),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
