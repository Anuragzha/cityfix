import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 34: `/profile/edit` — Edit citizen profile details & jump to PIN update.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _nameController = TextEditingController(text: profile?.displayName ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
    _phoneController = TextEditingController(text: profile?.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile details saved.')));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/profile');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);

    return CitizenPageScaffold(
      title: 'Edit Profile',
      bottomBar: CityFixButton(
        label: 'Save Changes',
        isExpanded: true,
        size: CityFixButtonSize.large,
        isLoading: _isSaving,
        onPressed: _saveChanges,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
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
                validator: CitizenValidators.optionalIndianPhone,
              ),
              const SizedBox(height: CityFixSpacing.lg),
              CityFixCard(
                variant: CityFixCardVariant.subtle,
                onTap: () => context.push('/setup/pincode'),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      CityFixIcons.pinCode,
                      color: CityFixColors.primaryAccent,
                    ),
                    const SizedBox(width: CityFixSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Indian City & PIN Code',
                            style: CityFixTypography.titleSmall,
                          ),
                          Text(
                            profile?.city != null
                                ? '${profile!.city}, ${profile.state ?? ''} (${profile.pinCode ?? ''})'
                                : 'Not configured yet',
                            style: CityFixTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      CityFixIcons.chevronRight,
                      color: CityFixColors.textMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
