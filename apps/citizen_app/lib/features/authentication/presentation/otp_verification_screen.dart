import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_config.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 7: `/auth/otp` — 6-digit OTP verification screen.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isVerifying = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .verifyOtp(code: _otpController.text);
      if (!mounted) return;
      final profile = ref.read(userProfileProvider);
      if (profile != null &&
          profile.displayName.trim().isNotEmpty &&
          profile.pinCode != null &&
          profile.pinCode!.isNotEmpty) {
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
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _resendCode(String identifier) async {
    try {
      await ref
          .read(authControllerProvider.notifier)
          .requestPhoneOtp(phoneNumber: identifier);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification code requested for $identifier.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider);
    final identifier = session.pendingIdentifier?.trim().isNotEmpty == true
        ? session.pendingIdentifier!
        : 'your registered contact';
    final isFirebaseConnected = AppConfig.isFirebaseRuntimeConnected;

    return CitizenPageScaffold(
      title: 'OTP Verification',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Verify Your Contact',
                style: CityFixTypography.headlineLarge,
              ),
              const SizedBox(height: CityFixSpacing.xs),
              Text(
                'Enter the 6-digit verification code sent to $identifier.',
                style: CityFixTypography.bodyMedium,
              ),
              if (!isFirebaseConnected) ...<Widget>[
                const SizedBox(height: CityFixSpacing.md),
                CityFixCard(
                  variant: CityFixCardVariant.subtle,
                  borderColor: CityFixColors.borderTint(
                    CityFixColors.secondaryAccent,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: CityFixColors.secondaryAccent,
                      ),
                      const SizedBox(width: CityFixSpacing.xs),
                      Expanded(
                        child: Text(
                          'Local UI session active (Firebase Auth not connected). Enter any 6 digits to verify and proceed.',
                          style: CityFixTypography.bodySmall.copyWith(
                            color: CityFixColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: CityFixSpacing.lg),
              CityFixTextField(
                controller: _otpController,
                label: '6-Digit Verification Code',
                hintText: 'Enter 6-digit code',
                prefixIcon: CityFixIcons.lock,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                onFieldSubmitted: (_) => _verifyCode(),
                validator: CitizenValidators.otpCode,
              ),
              const SizedBox(height: CityFixSpacing.xl),
              CityFixButton(
                label: 'Verify & Continue',
                isExpanded: true,
                size: CityFixButtonSize.large,
                isLoading: _isVerifying,
                onPressed: _verifyCode,
              ),
              const SizedBox(height: CityFixSpacing.sm),
              CityFixButton(
                label: 'Resend Verification Code',
                variant: CityFixButtonVariant.ghost,
                size: CityFixButtonSize.small,
                onPressed: () => _resendCode(identifier),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
