import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_providers.dart';

/// Slide-over / dialog filter drawer synchronizing State/UT, City, 6-digit PIN,
/// Date Range, Category, Status, and Severity filters across the application.
class GlobalRegionFilterDrawer extends ConsumerStatefulWidget {
  const GlobalRegionFilterDrawer({super.key});

  static Future<void> show(BuildContext context) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Region & Operational Filters',
      barrierColor: Colors.black54,
      transitionDuration: CityFixDurations.normal,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: const GlobalRegionFilterDrawer(),
            ),
          ),
        );
      },
    );
  }

  @override
  ConsumerState<GlobalRegionFilterDrawer> createState() =>
      _GlobalRegionFilterDrawerState();
}

class _GlobalRegionFilterDrawerState
    extends ConsumerState<GlobalRegionFilterDrawer> {
  final TextEditingController _pinController = TextEditingController();
  PinCodeResolution? _resolvedPin;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final notifier = ref.read(adminFilterProvider.notifier);
    const states = OfflineIndiaPinLookupService.allStates;
    final cities = filter.selectedStateCode != null
        ? OfflineIndiaPinLookupService.citiesForState(filter.selectedStateCode!)
        : OfflineIndiaPinLookupService.majorCities;

    return Container(
      width: 420,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: CityFixColors.sidebarBg,
        border: Border(left: BorderSide(color: CityFixColors.border)),
      ),
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(CityFixSpacing.md),
              child: Row(
                children: <Widget>[
                  const Icon(
                    CityFixIcons.filter,
                    size: 20,
                    color: CityFixColors.primaryAccent,
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  const Expanded(
                    child: Text(
                      'Global Region & Issue Filters',
                      style: CityFixTypography.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close filters',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(CityFixIcons.close, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Date Range
                    const Text(
                      'Date Window',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      runSpacing: CityFixSpacing.xs,
                      children:
                          <DateRangeFilter>[
                            const DateRangeFilter.allTime(),
                            const DateRangeFilter.last7Days(),
                            const DateRangeFilter.last30Days(),
                            const DateRangeFilter.last90Days(),
                          ].map((preset) {
                            return CityFixFilterChip(
                              label: preset.label,
                              isSelected:
                                  filter.dateRange.preset == preset.preset,
                              onTap: () => notifier.setDateRange(preset),
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: CityFixSpacing.md),

                    // State / UT dropdown
                    const Text(
                      'Indian State / Union Territory (36)',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    DropdownButtonFormField<String?>(
                      key: ValueKey<String?>(filter.selectedStateCode),
                      initialValue: filter.selectedStateCode,
                      isExpanded: true,
                      dropdownColor: CityFixColors.cardBg,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.public_rounded, size: 18),
                      ),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All India (28 States & 8 UTs)'),
                        ),
                        ...states.map(
                          (st) => DropdownMenuItem<String?>(
                            value: st.code,
                            child: Text('${st.name} (${st.code})'),
                          ),
                        ),
                      ],
                      onChanged: notifier.setStateFilter,
                    ),
                    const SizedBox(height: CityFixSpacing.md),

                    // City dropdown
                    const Text(
                      'City / Municipal Hub',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    DropdownButtonFormField<String?>(
                      key: ValueKey<String?>(
                        '${filter.selectedStateCode}_${filter.selectedCityName}',
                      ),
                      initialValue:
                          cities.any((c) => c.name == filter.selectedCityName)
                          ? filter.selectedCityName
                          : null,
                      isExpanded: true,
                      dropdownColor: CityFixColors.cardBg,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_city_rounded, size: 18),
                      ),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Cities in Selected Region'),
                        ),
                        ...cities.map(
                          (city) => DropdownMenuItem<String?>(
                            value: city.name,
                            child: Text('${city.name} (${city.stateCode})'),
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
                    const SizedBox(height: CityFixSpacing.md),

                    // PIN Code filter
                    CityFixPinCodeField(
                      controller: _pinController,
                      label: 'Add 6-Digit Indian PIN Code Filter',
                      hintText: 'Enter 6-digit PIN (e.g. 110001)',
                      onPinResolved: (res) {
                        setState(() {
                          _resolvedPin = res;
                        });
                      },
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Row(
                      children: <Widget>[
                        CityFixButton(
                          label: 'Add PIN Tag',
                          size: CityFixButtonSize.small,
                          variant: CityFixButtonVariant.secondary,
                          icon: CityFixIcons.add,
                          onPressed: _pinController.text.trim().length >= 2
                              ? () {
                                  notifier.addPinTag(_pinController.text);
                                  if (_resolvedPin != null &&
                                      filter.selectedStateCode == null) {
                                    notifier.setStateFilter(
                                      _resolvedPin!.state.code,
                                    );
                                  }
                                  _pinController.clear();
                                  setState(() => _resolvedPin = null);
                                }
                              : null,
                        ),
                        const SizedBox(width: CityFixSpacing.xs),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            context.go('/filters/pincode');
                          },
                          child: const Text('PIN Filter Studio'),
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
                              (tag) => InputChip(
                                label: Text('PIN $tag'),
                                onDeleted: () => notifier.removePinTag(tag),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: CityFixSpacing.md),

                    // Categories
                    const Text(
                      'Categories',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      runSpacing: CityFixSpacing.xs,
                      children: IssueCategory.values.map((category) {
                        return CityFixFilterChip(
                          label: category.label,
                          icon: CityFixIcons.forCategory(category),
                          isSelected: filter.selectedCategories.contains(
                            category,
                          ),
                          onTap: () => notifier.toggleCategory(category),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: CityFixSpacing.md),

                    // Statuses
                    const Text(
                      'Lifecycle Status',
                      style: CityFixTypography.labelMedium,
                    ),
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
                    const SizedBox(height: CityFixSpacing.md),

                    // Severities
                    const Text(
                      'Severity Level',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      runSpacing: CityFixSpacing.xs,
                      children: IssueSeverity.values.map((severity) {
                        return CityFixFilterChip(
                          label: severity.label,
                          isSelected: filter.selectedSeverities.contains(
                            severity,
                          ),
                          onTap: () => notifier.toggleSeverity(severity),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(CityFixSpacing.md),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: CityFixButton(
                      label: 'Reset All',
                      variant: CityFixButtonVariant.outlined,
                      size: CityFixButtonSize.small,
                      onPressed: filter.hasActiveFilters
                          ? notifier.resetAll
                          : null,
                    ),
                  ),
                  const SizedBox(width: CityFixSpacing.sm),
                  Expanded(
                    child: CityFixButton(
                      label: 'Apply Filters',
                      size: CityFixButtonSize.small,
                      onPressed: () => Navigator.of(context).pop(),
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
