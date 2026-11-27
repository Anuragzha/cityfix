import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 11: `/setup/location-permission` — Location permission prompt & PIN fallback.
class LocationPermissionScreen extends ConsumerWidget {
  const LocationPermissionScreen({super.key});

  Future<void> _handleDecision(
    BuildContext context,
    WidgetRef ref, {
    required bool granted,
  }) async {
    await ref
        .read(authControllerProvider.notifier)
        .setLocationPermission(granted: granted);
    if (context.mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final cityText = profile?.city != null && profile?.state != null
        ? '${profile!.city}, ${profile.state}'
        : 'your verified Indian city';

    return CitizenPageScaffold(
      title: 'Location Access',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: CityFixSpacing.md),
            Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: CityFixColors.tint(
                    CityFixColors.secondaryAccent,
                    0.16,
                  ),
                  borderRadius: CityFixRadii.modalRadius,
                  border: Border.all(
                    color: CityFixColors.borderTint(
                      CityFixColors.secondaryAccent,
                      0.35,
                    ),
                  ),
                ),
                child: const Icon(
                  CityFixIcons.myLocation,
                  size: 38,
                  color: CityFixColors.secondaryAccent,
                ),
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text(
              'Enable Precise Location',
              textAlign: TextAlign.center,
              style: CityFixTypography.headlineLarge,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            Text(
              'Pinpoint exact street locations when filing reports in $cityText and measure distances to nearby civic issues.',
              textAlign: TextAlign.center,
              style: CityFixTypography.bodyMedium,
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const CityFixCard(
              variant: CityFixCardVariant.subtle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _PermissionBullet(
                    icon: CityFixIcons.location,
                    text: 'Restricted strictly to Indian coordinates.',
                  ),
                  SizedBox(height: CityFixSpacing.xs),
                  _PermissionBullet(
                    icon: CityFixIcons.pinCode,
                    text:
                        'You can adjust every issue pin manually on the map at any time.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.xl),
            CityFixButton(
              label: 'Allow Location Access',
              isExpanded: true,
              size: CityFixButtonSize.large,
              icon: CityFixIcons.myLocation,
              onPressed: () => _handleDecision(context, ref, granted: true),
            ),
            const SizedBox(height: CityFixSpacing.sm),
            CityFixButton(
              label: 'Use PIN City Only',
              variant: CityFixButtonVariant.outlined,
              isExpanded: true,
              onPressed: () => _handleDecision(context, ref, granted: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionBullet extends StatelessWidget {
  const _PermissionBullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 17, color: CityFixColors.primaryAccent),
        const SizedBox(width: CityFixSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: CityFixTypography.bodySmall.copyWith(
              color: CityFixColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
