import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 10: `/setup/location-confirm` — Displays resolved City & State on `CityFixMapView`.
class LocationConfirmScreen extends ConsumerStatefulWidget {
  const LocationConfirmScreen({super.key});

  @override
  ConsumerState<LocationConfirmScreen> createState() =>
      _LocationConfirmScreenState();
}

class _LocationConfirmScreenState extends ConsumerState<LocationConfirmScreen> {
  CityFixMapController? _mapController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(pendingPinResolutionProvider);
    if (initial != null) {
      _mapController = CityFixMapController(
        initialCenter: initial.coordinates,
        initialZoom: 7.0,
        userLocation: initial.coordinates,
      );
    }
    ref.listenManual<PinCodeResolution?>(pendingPinResolutionProvider, (
      _,
      next,
    ) {
      if (next == null) return;
      final ctrl = _mapController;
      if (ctrl != null) {
        ctrl.setUserLocation(next.coordinates);
        ctrl.focusOn(next.coordinates, zoom: 7.0);
      }
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _confirmLocation(PinCodeResolution resolution) async {
    await ref.read(userProfileProvider.notifier).applyPinResolution(resolution);
    if (!mounted) return;
    context.go('/setup/location-permission');
  }

  @override
  Widget build(BuildContext context) {
    final resolution = ref.watch(pendingPinResolutionProvider);

    if (resolution == null) {
      return CitizenPageScaffold(
        title: 'Confirm Location',
        body: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.xl),
          child: CityFixEmptyState(
            title: 'No PIN Code Selected',
            message:
                'Enter your 6-digit Indian PIN code first to preview your city and state on the map.',
            icon: CityFixIcons.pinCode,
            actionLabel: 'Enter PIN Code',
            onActionTap: () => context.go('/setup/pincode'),
          ),
        ),
      );
    }

    _mapController ??= CityFixMapController(
      initialCenter: resolution.coordinates,
      initialZoom: 7.0,
      userLocation: resolution.coordinates,
    );

    return CitizenPageScaffold(
      title: 'Confirm City & State',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Confirm Your Service Area',
              style: CityFixTypography.headlineLarge,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            const Text(
              'Step 3 of 3 • Your Home dashboard and City Map will center on this Indian region.',
              style: CityFixTypography.bodyMedium,
            ),
            const SizedBox(height: CityFixSpacing.md),
            CityFixMapView(
              issues: const <CivicIssue>[],
              controller: _mapController,
              height: 250,
              emptyMessage:
                  'Centered on ${resolution.city}, ${resolution.state.code}',
            ),
            const SizedBox(height: CityFixSpacing.md),
            CityFixCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: CityFixColors.tint(
                            CityFixColors.primaryAccent,
                          ),
                          borderRadius: CityFixRadii.badgeRadius,
                        ),
                        child: const Icon(
                          CityFixIcons.location,
                          color: CityFixColors.primaryAccent,
                        ),
                      ),
                      const SizedBox(width: CityFixSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${resolution.city}, ${resolution.state.name}',
                              style: CityFixTypography.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'District: ${resolution.district} • PIN ${resolution.pinCode}',
                              style: CityFixTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            CityFixButton(
              label: 'Confirm Location',
              isExpanded: true,
              size: CityFixButtonSize.large,
              trailingIcon: Icons.check_rounded,
              onPressed: () => _confirmLocation(resolution),
            ),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixButton(
              label: 'Change PIN Code',
              variant: CityFixButtonVariant.outlined,
              isExpanded: true,
              onPressed: () => context.go('/setup/pincode'),
            ),
          ],
        ),
      ),
    );
  }
}
