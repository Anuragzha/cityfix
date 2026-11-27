import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 8: `/setup/profile` — Citizen profile setup (zero mock defaults).
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    final auth = ref.read(authControllerProvider);
    _nameController = TextEditingController(
      text: profile?.displayName ?? auth.pendingDisplayName ?? '',
    );
    _emailController = TextEditingController(
      text: profile?.email ?? auth.email ?? '',
    );
    _phoneController = TextEditingController(
      text: profile?.phoneNumber ?? auth.phoneNumber ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(userProfileProvider.notifier)
          .upsertBasicDetails(
            displayName: _nameController.text,
            email: _emailController.text,
            phoneNumber: _phoneController.text,
          );
      if (!mounted) return;
      context.go('/setup/pincode');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CitizenPageScaffold(
      title: 'Profile Setup',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Tell Us About You',
                style: CityFixTypography.headlineLarge,
              ),
              const SizedBox(height: CityFixSpacing.xs),
              const Text(
                'Step 1 of 3 • Personalize your civic identity before verifying your Indian PIN code.',
                style: CityFixTypography.bodyMedium,
              ),
              const SizedBox(height: CityFixSpacing.lg),
              CityFixTextField(
                controller: _nameController,
                label: 'Display Name',
                hintText: 'Your full name',
                prefixIcon: CityFixIcons.profile,
                textInputAction: TextInputAction.next,
                validator: (val) =>
                    CitizenValidators.requiredField(val, 'Display name'),
              ),
              const SizedBox(height: CityFixSpacing.sm),
              CityFixTextField(
                controller: _emailController,
                label: 'Email Address (Optional)',
                hintText: 'name@example.com',
                prefixIcon: CityFixIcons.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: CitizenValidators.optionalEmail,
              ),
              const SizedBox(height: CityFixSpacing.sm),
              CityFixTextField(
                controller: _phoneController,
                label: 'Indian Mobile Number (Optional)',
                hintText: '+91 98XXXXXXXX',
                prefixIcon: CityFixIcons.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _saveAndContinue(),
                validator: CitizenValidators.optionalIndianPhone,
              ),
              const SizedBox(height: CityFixSpacing.xl),
              CityFixButton(
                label: 'Continue to PIN Code',
                isExpanded: true,
                size: CityFixButtonSize.large,
                trailingIcon: Icons.arrow_forward_rounded,
                isLoading: _isSaving,
                onPressed: _saveAndContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
