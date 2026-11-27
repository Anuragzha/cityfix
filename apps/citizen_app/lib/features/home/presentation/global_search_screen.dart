import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 13: `/search` — Global Issue Search across title, location, category & status.
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key, this.initialCategoryId});

  final String? initialCategoryId;

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  IssueCategory? _selectedCategory;
  IssueStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryId != null &&
        widget.initialCategoryId!.isNotEmpty) {
      _selectedCategory = IssueCategory.fromId(widget.initialCategoryId!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allIssues = ref.watch(issuesProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);
    final query = _searchController.text;

    final filtered = MapFilterState(
      searchQuery: query,
      selectedCategories: _selectedCategory != null
          ? <IssueCategory>{_selectedCategory!}
          : const <IssueCategory>{},
      selectedStatuses: _selectedStatus != null
          ? <IssueStatus>{_selectedStatus!}
          : const <IssueStatus>{},
    ).apply(allIssues);

    final hasFilters =
        query.trim().isNotEmpty ||
        _selectedCategory != null ||
        _selectedStatus != null;

    return CitizenPageScaffold(
      title: 'Search Issues',
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CityFixSpacing.md,
              CityFixSpacing.sm,
              CityFixSpacing.md,
              CityFixSpacing.xs,
            ),
            child: CityFixSearchBar(
              controller: _searchController,
              hintText: 'Search by title, city, PIN, or ID...',
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() {}),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.md,
              ),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                  child: CityFixFilterChip(
                    label: 'All Categories',
                    isSelected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                ),
                ...CategoryConfig.defaults.map((cfg) {
                  return Padding(
                    padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                    child: CityFixFilterChip(
                      label: cfg.label,
                      icon: cfg.icon,
                      isSelected: _selectedCategory == cfg.category,
                      onTap: () => setState(() {
                        _selectedCategory = _selectedCategory == cfg.category
                            ? null
                            : cfg.category;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.xs),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.md,
              ),
              children: <Widget>[
                for (final status in const <IssueStatus>[
                  IssueStatus.submitted,
                  IssueStatus.inProgress,
                  IssueStatus.resolved,
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                    child: CityFixFilterChip(
                      label: status.label,
                      isSelected: _selectedStatus == status,
                      onTap: () => setState(() {
                        _selectedStatus = _selectedStatus == status
                            ? null
                            : status;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.xs),
          Expanded(
            child: filtered.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(CityFixSpacing.lg),
                    child: CityFixEmptyState(
                      title: allIssues.isEmpty
                          ? 'No civic issues to search yet'
                          : 'No matching issues found',
                      message: allIssues.isEmpty
                          ? 'Submit an issue report first, then search across categories, PIN codes, and status.'
                          : 'Try adjusting your search keywords or clearing active filters.',
                      icon: CityFixIcons.search,
                      actionLabel: hasFilters
                          ? 'Clear Filters'
                          : 'Report an Issue',
                      onActionTap: hasFilters
                          ? () {
                              _searchController.clear();
                              setState(() {
                                _selectedCategory = null;
                                _selectedStatus = null;
                              });
                            }
                          : () => context.push('/report'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: CityFixSpacing.xs),
                    itemBuilder: (context, index) {
                      final issue = filtered[index];
                      final dist = DistanceUtils.formatDistance(
                        userCoords,
                        issue.location.coordinates,
                      );
                      return CityFixIssueCard(
                        issue: issue,
                        distanceLabel: dist.isNotEmpty ? dist : null,
                        showUpvote: true,
                        onTap: () => context.push('/issues/${issue.id}'),
                        onUpvoteTap: () => ref
                            .read(issuesProvider.notifier)
                            .toggleUpvote(issue.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
