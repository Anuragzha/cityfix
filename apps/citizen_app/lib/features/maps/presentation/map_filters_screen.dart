import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 18: `/map/filters` — Category, status, severity, Indian state/PIN, and map layers.
class MapFiltersScreen extends ConsumerStatefulWidget {
  const MapFiltersScreen({super.key});

  @override
  ConsumerState<MapFiltersScreen> createState() => _MapFiltersScreenState();
}

class _MapFiltersScreenState extends ConsumerState<MapFiltersScreen> {
  late final TextEditingController _pinPrefixController;

  @override
  void initState() {
    super.initState();
    _pinPrefixController = TextEditingController(
      text: ref.read(mapFilterProvider).selectedPinCode ?? '',
    );
  }

  @override
  void dispose() {
    _pinPrefixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(mapFilterProvider);
    final notifier = ref.read(mapFilterProvider.notifier);

    return CitizenPageScaffold(
      title: 'Map Filters',
      actions: <Widget>[
        TextButton(
          onPressed: () {
            _pinPrefixController.clear();
            notifier.resetAll();
          },
          child: const Text('Reset'),
        ),
      ],
      bottomBar: CityFixButton(
        label: 'Apply Filters',
        isExpanded: true,
        size: CityFixButtonSize.large,
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/map');
          }
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Categories', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: CategoryConfig.defaults.map((cfg) {
                return CityFixFilterChip(
                  label: cfg.label,
                  icon: cfg.icon,
                  isSelected: filter.selectedCategories.contains(cfg.category),
                  onTap: () => notifier.toggleCategory(cfg.category),
                );
              }).toList(),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text('Status', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: IssueStatus.values.map((status) {
                return CityFixFilterChip(
                  label: status.label,
                  isSelected: filter.selectedStatuses.contains(status),
                  onTap: () => notifier.toggleStatus(status),
                );
              }).toList(),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text('Severity', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: IssueSeverity.values.map((severity) {
                return CityFixFilterChip(
                  label: severity.label,
                  isSelected: filter.selectedSeverities.contains(severity),
                  onTap: () => notifier.toggleSeverity(severity),
                );
              }).toList(),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text(
              'Indian State / UT',
              style: CityFixTypography.titleSmall,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            DropdownButtonFormField<String?>(
              initialValue: filter.selectedStateCode,
              isExpanded: true,
              dropdownColor: CityFixColors.cardBg,
              decoration: const InputDecoration(
                hintText: 'All States & Union Territories',
              ),
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All States & Union Territories'),
                ),
                ...OfflineIndiaPinLookupService.allStates.map((state) {
                  return DropdownMenuItem<String?>(
                    value: state.name,
                    child: Text(
                      '${state.name} (${state.code})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }),
              ],
              onChanged: notifier.setStateCode,
            ),
            const SizedBox(height: CityFixSpacing.md),
            CityFixTextField(
              controller: _pinPrefixController,
              label: 'PIN Code or Prefix',
              hintText: 'e.g. 560 or 110001',
              prefixIcon: CityFixIcons.pinCode,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              onChanged: notifier.setPinCode,
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text('Date Range', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: <Widget>[
                for (final preset in const <DateRangePreset>[
                  DateRangePreset.last7Days,
                  DateRangePreset.last30Days,
                  DateRangePreset.last90Days,
                  DateRangePreset.allTime,
                ])
                  CityFixFilterChip(
                    label: preset.label,
                    isSelected:
                        (filter.dateRange?.preset ?? DateRangePreset.allTime) ==
                        preset,
                    onTap: () =>
                        notifier.setDateRange(DateRangeFilter(preset: preset)),
                  ),
              ],
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text('Map Layers', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixCard(
              padding: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      title: const Text(
                        'Density Heatmap',
                        style: CityFixTypography.titleSmall,
                      ),
                      subtitle: const Text(
                        'Show issue severity concentration zones',
                        style: CityFixTypography.bodySmall,
                      ),
                      value: filter.showHeatmap,
                      onChanged: (val) => notifier.setLayers(showHeatmap: val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text(
                        'Priority Markers',
                        style: CityFixTypography.titleSmall,
                      ),
                      subtitle: const Text(
                        'Display clickable civic pins on map',
                        style: CityFixTypography.bodySmall,
                      ),
                      value: filter.showMarkers,
                      onChanged: (val) => notifier.setLayers(showMarkers: val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text(
                        'Marker Clustering',
                        style: CityFixTypography.titleSmall,
                      ),
                      subtitle: const Text(
                        'Group nearby markers at city & state zoom levels',
                        style: CityFixTypography.bodySmall,
                      ),
                      value: filter.showClusters,
                      onChanged: (val) => notifier.setLayers(showClusters: val),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
