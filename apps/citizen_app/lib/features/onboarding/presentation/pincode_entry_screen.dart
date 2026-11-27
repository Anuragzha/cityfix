import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 9: `/setup/pincode` — Indian 6-digit PIN lookup via `OfflineIndiaPinLookupService`.
class PinCodeEntryScreen extends ConsumerStatefulWidget {
  const PinCodeEntryScreen({super.key});

  @override
  ConsumerState<PinCodeEntryScreen> createState() => _PinCodeEntryScreenState();
}

class _PinCodeEntryScreenState extends ConsumerState<PinCodeEntryScreen> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _citySearchController = TextEditingController();
  PinCodeResolution? _resolved;
  List<IndiaCity> _cityMatches = const <IndiaCity>[];

  @override
  void initState() {
    super.initState();
    final existingPin = ref.read(userProfileProvider)?.pinCode;
    if (existingPin != null && existingPin.isNotEmpty) {
      _pinController.text = existingPin;
      unawaited(_resolveInitialPin(existingPin));
    }
  }

  Future<void> _resolveInitialPin(String pin) async {
    final res = await ref
        .read(locationLookupServiceProvider)
        .lookupPinCode(pin);
    if (mounted && res != null) {
      setState(() => _resolved = res);
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    _citySearchController.dispose();
    super.dispose();
  }

  Future<void> _onCitySearchChanged(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _cityMatches = const <IndiaCity>[]);
      return;
    }
    final matches = await ref
        .read(locationLookupServiceProvider)
        .searchCities(query);
    if (mounted) {
      setState(() => _cityMatches = matches.take(6).toList());
    }
  }

  Future<void> _selectCity(IndiaCity city) async {
    _pinController.text = city.primaryPinCode;
    final res = await ref
        .read(locationLookupServiceProvider)
        .lookupPinCode(city.primaryPinCode);
    if (mounted) {
      setState(() {
        _resolved = res;
        _cityMatches = const <IndiaCity>[];
        _citySearchController.clear();
      });
    }
  }

  void _continueToConfirmation() {
    final resolution = _resolved;
    if (resolution == null) return;
    ref.read(pendingPinResolutionProvider.notifier).setResolution(resolution);
    context.go('/setup/location-confirm');
  }

  @override
  Widget build(BuildContext context) {
    final lookupService = ref.watch(locationLookupServiceProvider);

    return CitizenPageScaffold(
      title: 'Indian PIN Code',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Verify Your Indian City',
              style: CityFixTypography.headlineLarge,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            const Text(
              'Step 2 of 3 • Enter your 6-digit Indian PIN code to center maps and civic alerts on your municipality.',
              style: CityFixTypography.bodyMedium,
            ),
            const SizedBox(height: CityFixSpacing.lg),
            CityFixPinCodeField(
              controller: _pinController,
              label: '6-Digit Indian PIN Code',
              hintText: 'Enter 6-digit PIN (1-8xxxxx)',
              lookupService: lookupService,
              onPinResolved: (res) => setState(() => _resolved = res),
            ),
            if (_resolved != null) ...<Widget>[
              const SizedBox(height: CityFixSpacing.md),
              CityFixCard(
                borderColor: CityFixColors.borderTint(
                  CityFixColors.primaryAccent,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        Icon(
                          CityFixIcons.location,
                          size: 18,
                          color: CityFixColors.primaryAccent,
                        ),
                        SizedBox(width: CityFixSpacing.xs),
                        Expanded(
                          child: Text(
                            'Resolved Indian Region',
                            style: CityFixTypography.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    _DetailRow(label: 'City / Hub', value: _resolved!.city),
                    _DetailRow(label: 'District', value: _resolved!.district),
                    _DetailRow(
                      label: 'State / UT',
                      value: _resolved!.state.name,
                    ),
                    _DetailRow(
                      label: 'Match Level',
                      value: _resolved!.precision.label,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: CityFixSpacing.lg),
            Text(
              'Need to look up a city?',
              style: CityFixTypography.labelMedium.copyWith(
                color: CityFixColors.textSecondary,
              ),
            ),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixSearchBar(
              controller: _citySearchController,
              hintText: 'Search Indian city or state...',
              onChanged: _onCitySearchChanged,
            ),
            if (_cityMatches.isNotEmpty) ...<Widget>[
              const SizedBox(height: CityFixSpacing.xs),
              CityFixCard(
                padding: EdgeInsets.zero,
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _cityMatches.map((city) {
                      return ListTile(
                        dense: true,
                        leading: const Icon(
                          CityFixIcons.pinCode,
                          size: 18,
                          color: CityFixColors.primaryAccent,
                        ),
                        title: Text(
                          '${city.name}, ${city.stateName}',
                          style: CityFixTypography.titleSmall,
                        ),
                        subtitle: Text(
                          'PIN ${city.primaryPinCode}',
                          style: CityFixTypography.numericLabel.copyWith(
                            color: CityFixColors.textSecondary,
                          ),
                        ),
                        trailing: const Icon(
                          CityFixIcons.chevronRight,
                          size: 18,
                          color: CityFixColors.textMuted,
                        ),
                        onTap: () => _selectCity(city),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
            const SizedBox(height: CityFixSpacing.xl),
            CityFixButton(
              label: 'Preview on Map',
              isExpanded: true,
              size: CityFixButtonSize.large,
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: _resolved != null ? _continueToConfirmation : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 2,
            child: Text(label, style: CityFixTypography.bodySmall),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CityFixTypography.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
