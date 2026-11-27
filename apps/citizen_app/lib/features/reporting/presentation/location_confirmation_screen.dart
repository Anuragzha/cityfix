import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 23: `/report/location` — Interactive India map pin & PIN confirmation for reports.
class LocationConfirmationScreen extends ConsumerStatefulWidget {
  const LocationConfirmationScreen({super.key});

  @override
  ConsumerState<LocationConfirmationScreen> createState() =>
      _LocationConfirmationScreenState();
}

class _LocationConfirmationScreenState
    extends ConsumerState<LocationConfirmationScreen> {
  late final CityFixMapController _mapController;
  late final TextEditingController _wardController;
  late final TextEditingController _pinController;

  LatLng _selectedPoint = IndiaBounds.defaultCenter;
  String? _city;
  String? _state;
  String? _pinCode;

  @override
  void initState() {
    super.initState();
    final draftLoc = ref.read(reportDraftProvider).location;
    final profile = ref.read(userProfileProvider);
    final userCoords = ref.read(userLocationCoordinatesProvider);

    _selectedPoint =
        draftLoc?.coordinates ?? userCoords ?? IndiaBounds.defaultCenter;
    _city = draftLoc?.city ?? profile?.city;
    _state = draftLoc?.state ?? profile?.state;
    _pinCode = draftLoc?.pinCode ?? profile?.pinCode;

    _wardController = TextEditingController(
      text: draftLoc?.addressLabel ?? draftLoc?.ward ?? '',
    );
    _pinController = TextEditingController(text: _pinCode ?? '');

    _mapController = CityFixMapController(
      initialCenter: _selectedPoint,
      initialZoom: userCoords != null || draftLoc != null ? 7.0 : 1.5,
      userLocation: _selectedPoint,
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    _wardController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _onMapTap(LatLng tappedPoint) async {
    final clamped = IndiaBounds.clamp(tappedPoint);
    final nearestState = await ref
        .read(locationLookupServiceProvider)
        .findNearestState(clamped);
    if (!mounted) return;
    setState(() {
      _selectedPoint = clamped;
      if (nearestState != null) {
        _state = nearestState.name;
        _city = nearestState.capital;
      }
    });
    _mapController.setUserLocation(clamped);
    _mapController.focusOn(clamped);
  }

  void _onPinResolved(PinCodeResolution? resolution) {
    if (resolution == null) return;
    setState(() {
      _selectedPoint = resolution.coordinates;
      _city = resolution.city;
      _state = resolution.state.name;
      _pinCode = resolution.pinCode;
    });
    _mapController.setUserLocation(resolution.coordinates);
    _mapController.focusOn(resolution.coordinates, zoom: 7.0);
  }

  void _confirmSelection() {
    final address = _wardController.text.trim();
    final location = IssueLocation(
      coordinates: _selectedPoint,
      addressLabel: address.isNotEmpty ? address : null,
      city: _city,
      state: _state,
      pinCode: _pinCode?.trim().isNotEmpty == true ? _pinCode!.trim() : null,
    );
    ref.read(reportDraftProvider.notifier).setLocation(location);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/report');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lookupService = ref.watch(locationLookupServiceProvider);
    final profile = ref.watch(userProfileProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);

    return CitizenPageScaffold(
      title: 'Confirm Issue Location',
      bottomBar: CityFixButton(
        label: 'Use This Location',
        isExpanded: true,
        size: CityFixButtonSize.large,
        trailingIcon: Icons.check_rounded,
        onPressed: _confirmSelection,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Tap anywhere on the India map or enter a 6-digit PIN code to place the issue marker.',
              style: CityFixTypography.bodySmall,
            ),
            const SizedBox(height: CityFixSpacing.sm),
            CityFixMapView(
              issues: const <CivicIssue>[],
              controller: _mapController,
              height: 230,
              emptyMessage:
                  'Selected: ${_selectedPoint.latitude.toStringAsFixed(3)}, ${_selectedPoint.longitude.toStringAsFixed(3)}',
              onMapTap: _onMapTap,
            ),
            if (userCoords != null && profile?.city != null) ...<Widget>[
              const SizedBox(height: CityFixSpacing.xs),
              Align(
                alignment: Alignment.centerLeft,
                child: CityFixButton(
                  label: 'Use Saved City (${profile!.city})',
                  icon: CityFixIcons.myLocation,
                  variant: CityFixButtonVariant.secondary,
                  size: CityFixButtonSize.small,
                  onPressed: () {
                    setState(() {
                      _selectedPoint = userCoords;
                      _city = profile.city;
                      _state = profile.state;
                      _pinCode = profile.pinCode;
                      _pinController.text = profile.pinCode ?? '';
                    });
                    _mapController.setUserLocation(userCoords);
                    _mapController.focusOn(userCoords, zoom: 7.0);
                  },
                ),
              ),
            ],
            const SizedBox(height: CityFixSpacing.md),
            CityFixPinCodeField(
              controller: _pinController,
              lookupService: lookupService,
              onPinResolved: _onPinResolved,
            ),
            const SizedBox(height: CityFixSpacing.md),
            CityFixTextField(
              controller: _wardController,
              label: 'Landmark / Street / Ward (Optional)',
              hintText: 'e.g. Near Bus Stand, Ward 4',
              prefixIcon: CityFixIcons.location,
            ),
            const SizedBox(height: CityFixSpacing.md),
            CityFixCard(
              variant: CityFixCardVariant.subtle,
              child: Row(
                children: <Widget>[
                  const Icon(
                    CityFixIcons.pinCode,
                    color: CityFixColors.primaryAccent,
                    size: 18,
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  Expanded(
                    child: Text(
                      _city != null && _state != null
                          ? '$_city, $_state${_pinCode != null ? ' • $_pinCode' : ''}'
                          : 'Coordinates: ${_selectedPoint.latitude.toStringAsFixed(4)}, ${_selectedPoint.longitude.toStringAsFixed(4)}',
                      style: CityFixTypography.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
