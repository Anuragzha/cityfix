import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

enum _RegionKindFilter {
  all('All (36)'),
  states('28 States'),
  unionTerritories('8 Union Territories');

  const _RegionKindFilter(this.label);
  final String label;
}

/// Screen 11: State and City Filters (`/filters/region`) — browse and filter
/// all 28 States & 8 UTs + major Indian cities, synchronized with global state.
class RegionFiltersScreen extends ConsumerStatefulWidget {
  const RegionFiltersScreen({super.key});

  @override
  ConsumerState<RegionFiltersScreen> createState() =>
      _RegionFiltersScreenState();
}

class _RegionFiltersScreenState extends ConsumerState<RegionFiltersScreen> {
  final TextEditingController _queryController = TextEditingController();
  _RegionKindFilter _kindFilter = _RegionKindFilter.all;
  String _searchText = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final notifier = ref.read(adminFilterProvider.notifier);
    final allIssues = ref.watch(adminIssuesProvider);

    final matchingStates = OfflineIndiaPinLookupService.allStates.where((st) {
      if (_kindFilter == _RegionKindFilter.states &&
          st.regionType != IndiaRegionType.state) {
        return false;
      }
      if (_kindFilter == _RegionKindFilter.unionTerritories &&
          st.regionType != IndiaRegionType.unionTerritory) {
        return false;
      }
      if (_searchText.isEmpty) return true;
      final q = _searchText.toLowerCase();
      return st.name.toLowerCase().contains(q) ||
          st.code.toLowerCase().contains(q) ||
          st.capital.toLowerCase().contains(q);
    }).toList();

    final matchingCities = const OfflineIndiaPinLookupService()
        .searchCitiesSync(_searchText, stateCode: filter.selectedStateCode);

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'State & City Filters',
            subtitle:
                'Browse all 28 Indian States, 8 Union Territories, and 75+ municipal hubs',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              if (filter.selectedStateCode != null ||
                  filter.selectedCityName != null)
                CityFixButton(
                  label: 'Clear Region',
                  size: CityFixButtonSize.small,
                  variant: CityFixButtonVariant.outlined,
                  icon: CityFixIcons.close,
                  onPressed: () => notifier.setStateFilter(null),
                ),
              CityFixButton(
                label: 'Apply on Map',
                size: CityFixButtonSize.small,
                icon: CityFixIcons.map,
                onPressed: () => context.go('/map'),
              ),
              CityFixButton(
                label: 'Priority Intel',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.secondary,
                icon: CityFixIcons.intelligence,
                onPressed: () => context.go('/intelligence'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.md),

          CityFixCard(
            variant: CityFixCardVariant.subtle,
            padding: const EdgeInsets.all(CityFixSpacing.sm),
            child: Wrap(
              spacing: CityFixSpacing.sm,
              runSpacing: CityFixSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 320,
                  child: CityFixSearchBar(
                    controller: _queryController,
                    hintText: 'Search State, UT, Capital, City, or PIN...',
                    onChanged: (value) =>
                        setState(() => _searchText = value.trim()),
                  ),
                ),
                ..._RegionKindFilter.values.map((kind) {
                  return CityFixFilterChip(
                    label: kind.label,
                    isSelected: _kindFilter == kind,
                    onTap: () => setState(() => _kindFilter = kind),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 980;

              final statesPanel = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CityFixSectionHeader(
                      title: 'States & Union Territories',
                      subtitle: '${matchingStates.length} region(s) listed',
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    if (matchingStates.isEmpty)
                      const CityFixEmptyState(
                        compact: true,
                        wrapInCard: false,
                        title: 'No matching states',
                        message: 'Try another state name, code, or capital.',
                      )
                    else
                      Wrap(
                        spacing: CityFixSpacing.xs,
                        runSpacing: CityFixSpacing.xs,
                        children: matchingStates.map((st) {
                          final isSelected =
                              filter.selectedStateCode == st.code;
                          final count = allIssues.where((issue) {
                            final rawState =
                                issue.location.state?.trim().toLowerCase() ??
                                '';
                            return rawState == st.code.toLowerCase() ||
                                rawState == st.name.toLowerCase();
                          }).length;

                          return InkWell(
                            onTap: () {
                              notifier.setStateFilter(
                                isSelected ? null : st.code,
                              );
                            },
                            borderRadius: CityFixRadii.inputRadius,
                            child: Container(
                              width: isSplit ? 250 : 220,
                              padding: const EdgeInsets.all(CityFixSpacing.sm),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? CityFixColors.tint(
                                        CityFixColors.primaryAccent,
                                        0.16,
                                      )
                                    : CityFixColors.secondaryBg,
                                borderRadius: CityFixRadii.inputRadius,
                                border: Border.all(
                                  color: isSelected
                                      ? CityFixColors.primaryAccent
                                      : CityFixColors.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          st.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: CityFixTypography.titleSmall,
                                        ),
                                      ),
                                      Text(
                                        st.code,
                                        style: CityFixTypography.numericLabel
                                            .copyWith(
                                              color: isSelected
                                                  ? CityFixColors.primaryAccent
                                                  : CityFixColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${st.capital} • ${st.regionType.label}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CityFixTypography.labelSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$count issue(s) • PIN ${st.pinPrefixes.join(', ')}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CityFixTypography.labelSmall
                                        .copyWith(
                                          color: CityFixColors.textSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              );

              final citiesPanel = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CityFixSectionHeader(
                      title: 'Major Indian Cities',
                      subtitle: filter.selectedStateCode != null
                          ? 'Cities in ${filter.selectedStateCode} (${matchingCities.length})'
                          : '${matchingCities.length} municipal hub(s)',
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    if (matchingCities.isEmpty)
                      const CityFixEmptyState(
                        compact: true,
                        wrapInCard: false,
                        title: 'No matching cities',
                        message:
                            'Clear search or select another State/UT to browse cities.',
                      )
                    else
                      Column(
                        children: matchingCities.take(18).map((city) {
                          final isSelected =
                              filter.selectedCityName == city.name;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: InkWell(
                              onTap: () {
                                notifier.setCityFilter(
                                  isSelected ? null : city,
                                );
                              },
                              borderRadius: CityFixRadii.inputRadius,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: CityFixSpacing.sm,
                                  vertical: CityFixSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? CityFixColors.tint(
                                          CityFixColors.primaryAccent,
                                          0.16,
                                        )
                                      : CityFixColors.secondaryBg,
                                  borderRadius: CityFixRadii.inputRadius,
                                  border: Border.all(
                                    color: isSelected
                                        ? CityFixColors.primaryAccent
                                        : CityFixColors.border,
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            city.name,
                                            style: CityFixTypography.titleSmall,
                                          ),
                                          Text(
                                            '${city.stateName} • PIN ${city.primaryPinCode}',
                                            style: CityFixTypography.labelSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (city.isCapital)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: CityFixColors.tint(
                                            CityFixColors.secondaryAccent,
                                            0.16,
                                          ),
                                          borderRadius:
                                              CityFixRadii.badgeRadius,
                                        ),
                                        child: Text(
                                          'Capital',
                                          style: CityFixTypography.labelSmall
                                              .copyWith(
                                                color: CityFixColors
                                                    .secondaryAccent,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 13, child: statesPanel),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 9, child: citiesPanel),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  statesPanel,
                  const SizedBox(height: CityFixSpacing.md),
                  citiesPanel,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
