import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

const List<({String prefix, String zoneLabel})> _postalZonePrefixes =
    <({String prefix, String zoneLabel})>[
      (prefix: '1', zoneLabel: '1 • Delhi, HR, PB, HP, JK, LA'),
      (prefix: '2', zoneLabel: '2 • Uttar Pradesh & Uttarakhand'),
      (prefix: '3', zoneLabel: '3 • Rajasthan, Gujarat, DNH & DD'),
      (prefix: '4', zoneLabel: '4 • MH, MP, Chhattisgarh, Goa'),
      (prefix: '5', zoneLabel: '5 • Telangana, AP, Karnataka'),
      (prefix: '6', zoneLabel: '6 • Tamil Nadu, Kerala, PY, LD'),
      (prefix: '7', zoneLabel: '7 • WB, Odisha, NE States, SK, AN'),
      (prefix: '8', zoneLabel: '8 • Bihar & Jharkhand'),
    ];

/// Reusable PIN Code Filter Panel shared by [PinCodeFiltersScreen] and drawers.
class PinCodeFilterPanel extends ConsumerStatefulWidget {
  const PinCodeFilterPanel({super.key, this.onPinResolved});

  final ValueChanged<PinCodeResolution?>? onPinResolved;

  @override
  ConsumerState<PinCodeFilterPanel> createState() => _PinCodeFilterPanelState();
}

class _PinCodeFilterPanelState extends ConsumerState<PinCodeFilterPanel> {
  final TextEditingController _pinController = TextEditingController();
  PinCodeResolution? _resolved;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _addCurrentPin() {
    final value = _pinController.text.trim();
    if (value.isEmpty) return;
    ref.read(adminFilterProvider.notifier).addPinTag(value);
    _pinController.clear();
    setState(() => _resolved = null);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final notifier = ref.read(adminFilterProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        CityFixPinCodeField(
          controller: _pinController,
          label: '6-Digit Indian PIN Code',
          hintText: 'Enter 6-digit PIN (e.g. 173205, 560001)',
          lookupService: ref.read(locationLookupServiceProvider),
          onPinResolved: (resolution) {
            setState(() => _resolved = resolution);
            widget.onPinResolved?.call(resolution);
          },
        ),
        if (_resolved != null) ...<Widget>[
          const SizedBox(height: CityFixSpacing.xs),
          Text(
            'District: ${_resolved!.district} • Precision: ${_resolved!.precision.label}',
            style: CityFixTypography.labelSmall.copyWith(
              color: CityFixColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: CityFixSpacing.sm),
        Row(
          children: <Widget>[
            CityFixButton(
              label: 'Add PIN Filter',
              size: CityFixButtonSize.small,
              icon: CityFixIcons.add,
              onPressed: _pinController.text.trim().isNotEmpty
                  ? _addCurrentPin
                  : null,
            ),
            const SizedBox(width: CityFixSpacing.xs),
            if (filter.selectedPinCodes.isNotEmpty)
              CityFixButton(
                label: 'Clear All PINs',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                onPressed: () => notifier.setPinTags(const <String>[]),
              ),
          ],
        ),
        const SizedBox(height: CityFixSpacing.md),

        const Text(
          'India Post Zone Prefixes',
          style: CityFixTypography.labelMedium,
        ),
        const SizedBox(height: CityFixSpacing.xs),
        Wrap(
          spacing: CityFixSpacing.xs,
          runSpacing: CityFixSpacing.xs,
          children: _postalZonePrefixes.map((zone) {
            final selected = filter.selectedPinCodes.contains(zone.prefix);
            return CityFixFilterChip(
              label: zone.zoneLabel,
              isSelected: selected,
              onTap: () {
                if (selected) {
                  notifier.removePinTag(zone.prefix);
                } else {
                  notifier.addPinTag(zone.prefix);
                }
              },
            );
          }).toList(),
        ),

        if (filter.selectedPinCodes.isNotEmpty) ...<Widget>[
          const SizedBox(height: CityFixSpacing.md),
          const Text(
            'Active Multi-PIN Filter Tags',
            style: CityFixTypography.labelMedium,
          ),
          const SizedBox(height: CityFixSpacing.xs),
          Wrap(
            spacing: CityFixSpacing.xs,
            runSpacing: CityFixSpacing.xs,
            children: filter.selectedPinCodes
                .map(
                  (tag) => InputChip(
                    label: Text('PIN $tag'),
                    onDeleted: () => notifier.removePinTag(tag),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}

/// Screen 12: PIN Code Filters (`/filters/pincode`) — 6-digit Indian PIN code
/// filter, postal zone prefixes, multi-PIN tags, and live India map preview.
class PinCodeFiltersScreen extends ConsumerStatefulWidget {
  const PinCodeFiltersScreen({super.key});

  @override
  ConsumerState<PinCodeFiltersScreen> createState() =>
      _PinCodeFiltersScreenState();
}

class _PinCodeFiltersScreenState extends ConsumerState<PinCodeFiltersScreen> {
  late final CityFixMapController _mapController;

  @override
  void initState() {
    super.initState();
    final filter = ref.read(adminFilterProvider);
    final target = resolveCameraTargetForFilter(filter);
    _mapController = CityFixMapController(
      initialCenter: target.center,
      initialZoom: target.zoom,
      initialStyle: ref.read(adminSettingsProvider).defaultMapStyle,
      initialLayers: const CityFixMapLayerConfig(
        showHeatmap: true,
        showMarkers: true,
        showClusters: true,
        showStateBoundaries: true,
        showCityLabels: true,
        showUserLocation: false,
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final issues = ref.watch(filteredIssuesProvider);

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'PIN Code Filters',
            subtitle:
                'Resolve 6-digit Indian PIN codes, filter by postal zone prefixes, and combine multi-PIN tags',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              CityFixButton(
                label: 'Open Issues Queue',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                icon: CityFixIcons.issues,
                onPressed: () => context.go('/issues'),
              ),
              CityFixButton(
                label: 'Priority Intel',
                size: CityFixButtonSize.small,
                icon: CityFixIcons.intelligence,
                onPressed: () => context.go('/intelligence'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 980;

              final panelCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: PinCodeFilterPanel(
                  onPinResolved: (resolution) {
                    if (resolution != null) {
                      _mapController.focusOn(resolution.coordinates, zoom: 8.5);
                    }
                  },
                ),
              );

              final previewCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CityFixSectionHeader(
                      title: 'PIN Zone Map Preview',
                      subtitle: issues.isEmpty
                          ? 'Zero civic issues match active PIN tags'
                          : '${issues.length} issue(s) matching active PIN tags',
                      leadingIcon: CityFixIcons.pinCode,
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    CityFixMapView(
                      issues: issues,
                      controller: _mapController,
                      height: isSplit ? 460 : 340,
                      emptyMessage:
                          'Enter a 6-digit Indian PIN or select a postal zone',
                      onIssueTap: (issue) => context.go('/issues/${issue.id}'),
                    ),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 10, child: panelCard),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 12, child: previewCard),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  panelCard,
                  const SizedBox(height: CityFixSpacing.md),
                  previewCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
