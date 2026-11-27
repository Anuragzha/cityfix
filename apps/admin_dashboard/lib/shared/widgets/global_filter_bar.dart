import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_providers.dart';
import 'global_region_filter_drawer.dart';

/// Reusable responsive filter toolbar synchronized with [adminFilterProvider].
class GlobalFilterBar extends ConsumerWidget {
  const GlobalFilterBar({
    super.key,
    this.showCategoryChips = false,
    this.showStatusChips = false,
    this.showQuickRouteLinks = true,
  });

  final bool showCategoryChips;
  final bool showStatusChips;
  final bool showQuickRouteLinks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(adminFilterProvider);
    final notifier = ref.read(adminFilterProvider.notifier);
    const states = OfflineIndiaPinLookupService.allStates;
    final cities = filter.selectedStateCode != null
        ? OfflineIndiaPinLookupService.citiesForState(filter.selectedStateCode!)
        : OfflineIndiaPinLookupService.majorCities;

    return CityFixCard(
      variant: CityFixCardVariant.subtle,
      padding: const EdgeInsets.all(CityFixSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: CityFixSpacing.sm,
            runSpacing: CityFixSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              // Date range selector
              SizedBox(
                width: 184,
                child: DropdownButtonFormField<DateRangePreset>(
                  key: ValueKey<DateRangePreset>(filter.dateRange.preset),
                  initialValue: filter.dateRange.preset,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: CityFixColors.cardBg,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.sm,
                      vertical: 10,
                    ),
                    prefixIcon: Icon(CityFixIcons.calendar, size: 16),
                  ),
                  items: const <DropdownMenuItem<DateRangePreset>>[
                    DropdownMenuItem(
                      value: DateRangePreset.allTime,
                      child: Text('All Time'),
                    ),
                    DropdownMenuItem(
                      value: DateRangePreset.last7Days,
                      child: Text('Last 7 Days'),
                    ),
                    DropdownMenuItem(
                      value: DateRangePreset.last30Days,
                      child: Text('Last 30 Days'),
                    ),
                    DropdownMenuItem(
                      value: DateRangePreset.last90Days,
                      child: Text('Last 90 Days'),
                    ),
                  ],
                  onChanged: (preset) {
                    if (preset == null) return;
                    notifier.setDateRange(DateRangeFilter(preset: preset));
                  },
                ),
              ),

              // State / UT dropdown
              SizedBox(
                width: 210,
                child: DropdownButtonFormField<String?>(
                  key: ValueKey<String?>(filter.selectedStateCode),
                  initialValue: filter.selectedStateCode,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: CityFixColors.cardBg,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.sm,
                      vertical: 10,
                    ),
                    prefixIcon: Icon(Icons.public_rounded, size: 16),
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All States & UTs'),
                    ),
                    ...states.map(
                      (s) => DropdownMenuItem<String?>(
                        value: s.code,
                        child: Text(
                          '${s.name} (${s.code})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: notifier.setStateFilter,
                ),
              ),

              // City selector
              SizedBox(
                width: 195,
                child: DropdownButtonFormField<String?>(
                  key: ValueKey<String?>(
                    '${filter.selectedStateCode}_${filter.selectedCityName}',
                  ),
                  initialValue:
                      cities.any((c) => c.name == filter.selectedCityName)
                      ? filter.selectedCityName
                      : null,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: CityFixColors.cardBg,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.sm,
                      vertical: 10,
                    ),
                    prefixIcon: Icon(Icons.location_city_rounded, size: 16),
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Cities'),
                    ),
                    ...cities.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.name,
                        child: Text(
                          '${c.name} (${c.stateCode})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      notifier.setCityFilter(null);
                      return;
                    }
                    final match = cities.firstWhere((c) => c.name == value);
                    notifier.setCityFilter(match);
                  },
                ),
              ),

              if (showQuickRouteLinks) ...<Widget>[
                IntrinsicWidth(
                  child: CityFixButton(
                    label: filter.selectedPinCodes.isEmpty
                        ? 'PIN Filter'
                        : 'PIN (${filter.selectedPinCodes.length})',
                    size: CityFixButtonSize.small,
                    variant: filter.selectedPinCodes.isEmpty
                        ? CityFixButtonVariant.outlined
                        : CityFixButtonVariant.secondary,
                    icon: CityFixIcons.pinCode,
                    onPressed: () => context.go('/filters/pincode'),
                  ),
                ),
                IntrinsicWidth(
                  child: CityFixButton(
                    label: 'More Filters',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.outlined,
                    icon: CityFixIcons.filter,
                    onPressed: () => GlobalRegionFilterDrawer.show(context),
                  ),
                ),
              ],

              if (filter.hasActiveFilters)
                IntrinsicWidth(
                  child: CityFixButton(
                    label: 'Clear',
                    size: CityFixButtonSize.small,
                    variant: CityFixButtonVariant.ghost,
                    icon: CityFixIcons.close,
                    onPressed: notifier.resetAll,
                  ),
                ),
            ],
          ),

          if (filter.selectedPinCodes.isNotEmpty) ...<Widget>[
            const SizedBox(height: CityFixSpacing.xs),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: filter.selectedPinCodes
                  .map(
                    (pin) => InputChip(
                      label: Text('PIN $pin'),
                      onDeleted: () => notifier.removePinTag(pin),
                    ),
                  )
                  .toList(),
            ),
          ],

          if (showCategoryChips) ...<Widget>[
            const SizedBox(height: CityFixSpacing.xs),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: IssueCategory.values.map((category) {
                return CityFixFilterChip(
                  label: category.label,
                  icon: CityFixIcons.forCategory(category),
                  isSelected: filter.selectedCategories.contains(category),
                  onTap: () => notifier.toggleCategory(category),
                );
              }).toList(),
            ),
          ],

          if (showStatusChips) ...<Widget>[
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
          ],
        ],
      ),
    );
  }
}
