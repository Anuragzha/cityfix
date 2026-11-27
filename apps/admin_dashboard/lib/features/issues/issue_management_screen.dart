import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/global_filter_bar.dart';
import '../../shared/widgets/issue_assignment_dialog.dart';
import '../../shared/widgets/issue_status_dialog.dart';

enum _IssueSortOrder {
  newest('Newest First'),
  severity('Highest Severity'),
  upvotes('Most Upvoted');

  const _IssueSortOrder(this.label);
  final String label;
}

/// Screen 6: Issue Management (`/issues`) — filterable civic issue queue with
/// search, State/City/PIN/category/status/priority filters, quick triggers, and
/// clean empty state.
class IssueManagementScreen extends ConsumerStatefulWidget {
  const IssueManagementScreen({super.key});

  @override
  ConsumerState<IssueManagementScreen> createState() =>
      _IssueManagementScreenState();
}

class _IssueManagementScreenState extends ConsumerState<IssueManagementScreen> {
  _IssueSortOrder _sortOrder = _IssueSortOrder.newest;
  final TextEditingController _searchController = TextEditingController();

  static final DateFormat _dateFmt = DateFormat('MMM d, yyyy');

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(adminFilterProvider).searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CivicIssue> _sorted(List<CivicIssue> input) {
    final copy = List<CivicIssue>.from(input);
    switch (_sortOrder) {
      case _IssueSortOrder.newest:
        copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _IssueSortOrder.severity:
        copy.sort((a, b) {
          final cmp = b.severity.weight.compareTo(a.severity.weight);
          return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
        });
      case _IssueSortOrder.upvotes:
        copy.sort((a, b) {
          final cmp = b.upvoteCount.compareTo(a.upvoteCount);
          return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
        });
    }
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final allIssues = ref.watch(adminIssuesProvider);
    final filtered = _sorted(ref.watch(filteredIssuesProvider));

    if (_searchController.text != filter.searchQuery) {
      _searchController.value = TextEditingValue(
        text: filter.searchQuery,
        selection: TextSelection.collapsed(offset: filter.searchQuery.length),
      );
    }

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Issue Management',
            subtitle: 'Triage, assign, and track civic infrastructure reports',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              SizedBox(
                width: 196,
                child: DropdownButtonFormField<_IssueSortOrder>(
                  initialValue: _sortOrder,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: CityFixColors.cardBg,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.sm,
                      vertical: 10,
                    ),
                    prefixIcon: Icon(Icons.sort_rounded, size: 16),
                  ),
                  items: _IssueSortOrder.values
                      .map(
                        (order) => DropdownMenuItem<_IssueSortOrder>(
                          value: order,
                          child: Text(order.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _sortOrder = value);
                  },
                ),
              ),
              CityFixButton(
                label: 'Manage Categories',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                icon: Icons.category_rounded,
                onPressed: () => context.go('/categories'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.md),

          // Search + Severity row
          CityFixCard(
            variant: CityFixCardVariant.subtle,
            padding: const EdgeInsets.all(CityFixSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: CityFixSpacing.sm,
                      runSpacing: CityFixSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        SizedBox(
                          width: constraints.maxWidth > 540
                              ? 340
                              : constraints.maxWidth,
                          child: CityFixSearchBar(
                            controller: _searchController,
                            hintText: 'Filter by title, ID, city, PIN, dept...',
                            onChanged: (q) => ref
                                .read(adminFilterProvider.notifier)
                                .setSearchQuery(q),
                          ),
                        ),
                        ...IssueSeverity.values.map((severity) {
                          return CityFixFilterChip(
                            label: severity.label,
                            icon: CityFixIcons.forSeverity(severity),
                            isSelected: filter.selectedSeverities.contains(
                              severity,
                            ),
                            onTap: () => ref
                                .read(adminFilterProvider.notifier)
                                .toggleSeverity(severity),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.xs),

          const GlobalFilterBar(showCategoryChips: true, showStatusChips: true),
          const SizedBox(height: CityFixSpacing.md),

          if (filtered.isEmpty)
            CityFixEmptyState(
              icon: CityFixIcons.issues,
              title: allIssues.isEmpty
                  ? 'No civic issues reported yet'
                  : 'No issues match active filters',
              message: allIssues.isEmpty
                  ? 'Citizen submissions and Firestore issue documents will populate this triage queue.'
                  : 'Adjust or clear your region, PIN, category, status, or search filters.',
              actionLabel: filter.hasActiveFilters ? 'Clear Filters' : null,
              onActionTap: filter.hasActiveFilters
                  ? () => ref.read(adminFilterProvider.notifier).resetAll()
                  : null,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 980) {
                  return _DesktopIssueTable(
                    issues: filtered,
                    dateFmt: _dateFmt,
                  );
                }
                return Column(
                  children: filtered.map((issue) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: CityFixSpacing.sm),
                      child: Column(
                        children: <Widget>[
                          CityFixIssueCard(
                            issue: issue,
                            onTap: () => context.go('/issues/${issue.id}'),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: <Widget>[
                              CityFixButton(
                                label: 'Assign',
                                size: CityFixButtonSize.small,
                                variant: CityFixButtonVariant.secondary,
                                onPressed: () =>
                                    IssueAssignmentDialog.show(context, issue),
                              ),
                              const SizedBox(width: CityFixSpacing.xs),
                              CityFixButton(
                                label: 'Status',
                                size: CityFixButtonSize.small,
                                variant: CityFixButtonVariant.outlined,
                                onPressed: () =>
                                    IssueStatusDialog.show(context, issue),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _DesktopIssueTable extends StatelessWidget {
  const _DesktopIssueTable({required this.issues, required this.dateFmt});

  final List<CivicIssue> issues;
  final DateFormat dateFmt;

  @override
  Widget build(BuildContext context) {
    return CityFixCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: CityFixSpacing.md,
              vertical: CityFixSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: CityFixColors.secondaryBg,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(CityFixRadii.md),
              ),
              border: Border(bottom: BorderSide(color: CityFixColors.border)),
            ),
            child: const Row(
              children: <Widget>[
                Expanded(
                  flex: 4,
                  child: Text(
                    'Issue & Category',
                    style: CityFixTypography.labelMedium,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Location & PIN',
                    style: CityFixTypography.labelMedium,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Priority', style: CityFixTypography.labelMedium),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Status', style: CityFixTypography.labelMedium),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Assignment',
                    style: CityFixTypography.labelMedium,
                  ),
                ),
                SizedBox(
                  width: 248,
                  child: Text(
                    'Actions',
                    textAlign: TextAlign.right,
                    style: CityFixTypography.labelMedium,
                  ),
                ),
              ],
            ),
          ),
          ...issues.map((issue) {
            final catColor = CityFixIcons.colorForCategory(issue.category);
            return InkWell(
              onTap: () => context.go('/issues/${issue.id}'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: CityFixSpacing.md,
                  vertical: CityFixSpacing.sm,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: CityFixColors.divider),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: 4,
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: CityFixColors.tint(catColor, 0.14),
                              borderRadius: CityFixRadii.badgeRadius,
                            ),
                            child: Icon(
                              CityFixIcons.forCategory(issue.category),
                              size: 18,
                              color: catColor,
                            ),
                          ),
                          const SizedBox(width: CityFixSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  issue.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.titleSmall,
                                ),
                                Text(
                                  '${issue.id} • ${issue.category.label} • ${dateFmt.format(issue.createdAt)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          right: CityFixSpacing.xs,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              issue.location.shortLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CityFixTypography.bodySmall.copyWith(
                                color: CityFixColors.textPrimary,
                              ),
                            ),
                            Text(
                              issue.location.pinCode ?? 'No PIN',
                              style: CityFixTypography.numericLabel.copyWith(
                                color: CityFixColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: CityFixPriorityBadge(
                          severity: issue.severity,
                          compact: true,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: CityFixStatusBadge(
                          status: issue.status,
                          compact: true,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        issue.assignedDepartmentId ?? 'Unassigned',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CityFixTypography.bodySmall,
                      ),
                    ),
                    SizedBox(
                      width: 248,
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: <Widget>[
                          Tooltip(
                            message: 'View Details',
                            child: IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 34,
                                height: 34,
                              ),
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.visibility_rounded,
                                size: 18,
                              ),
                              onPressed: () =>
                                  context.go('/issues/${issue.id}'),
                            ),
                          ),
                          IntrinsicWidth(
                            child: CityFixButton(
                              label: 'Assign',
                              size: CityFixButtonSize.small,
                              variant: CityFixButtonVariant.secondary,
                              onPressed: () =>
                                  IssueAssignmentDialog.show(context, issue),
                            ),
                          ),
                          IntrinsicWidth(
                            child: CityFixButton(
                              label: 'Status',
                              size: CityFixButtonSize.small,
                              variant: CityFixButtonVariant.outlined,
                              onPressed: () =>
                                  IssueStatusDialog.show(context, issue),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
