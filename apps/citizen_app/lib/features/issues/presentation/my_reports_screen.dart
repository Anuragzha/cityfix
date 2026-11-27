import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';
import '../../../shared/widgets/issue_attachment_preview.dart';

/// Tab presets mapping to `/reports`, `/reports/pending`, `/reports/in-progress`, and `/reports/resolved`.
enum ReportFilterTab {
  all(title: 'My Reports', route: '/reports', chipLabel: 'All'),
  pending(
    title: 'Pending Reports',
    route: '/reports/pending',
    chipLabel: 'Pending',
  ),
  inProgress(
    title: 'In-Progress Reports',
    route: '/reports/in-progress',
    chipLabel: 'In Progress',
  ),
  resolved(
    title: 'Resolved Reports',
    route: '/reports/resolved',
    chipLabel: 'Resolved',
  );

  const ReportFilterTab({
    required this.title,
    required this.route,
    required this.chipLabel,
  });

  final String title;
  final String route;
  final String chipLabel;
}

/// Routes 25-28: `/reports`, `/reports/pending`, `/reports/in-progress`, `/reports/resolved`.
class MyReportsScreen extends ConsumerWidget {
  const MyReportsScreen({
    this.initialTab = ReportFilterTab.all,
    this.showBackButton = true,
    super.key,
  });

  final ReportFilterTab initialTab;
  final bool showBackButton;

  List<CivicIssue> _filterByTab(List<CivicIssue> items, ReportFilterTab tab) {
    switch (tab) {
      case ReportFilterTab.all:
        return items;
      case ReportFilterTab.pending:
        return items.where((i) => i.status.isOpen).toList();
      case ReportFilterTab.inProgress:
        return items.where((i) => i.status == IssueStatus.inProgress).toList();
      case ReportFilterTab.resolved:
        return items.where((i) => i.status.isCompleted).toList();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myIssues = ref.watch(myIssuesProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);

    final pendingList = _filterByTab(myIssues, ReportFilterTab.pending);
    final inProgressList = _filterByTab(myIssues, ReportFilterTab.inProgress);
    final resolvedList = _filterByTab(myIssues, ReportFilterTab.resolved);
    final visible = _filterByTab(myIssues, initialTab);

    final counts = <ReportFilterTab, int>{
      ReportFilterTab.all: myIssues.length,
      ReportFilterTab.pending: pendingList.length,
      ReportFilterTab.inProgress: inProgressList.length,
      ReportFilterTab.resolved: resolvedList.length,
    };

    return CitizenPageScaffold(
      title: initialTab.title,
      showBackButton: showBackButton,
      onBackPressed: () => context.go('/home'),
      actions: <Widget>[
        IconButton(
          tooltip: 'Report new issue',
          icon: const Icon(CityFixIcons.add),
          onPressed: () => context.push('/report'),
        ),
      ],
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.md,
                vertical: CityFixSpacing.xxs,
              ),
              children: ReportFilterTab.values.map((tab) {
                return Padding(
                  padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                  child: CityFixFilterChip(
                    label: tab.chipLabel,
                    count: counts[tab],
                    isSelected: initialTab == tab,
                    onTap: () => context.go(tab.route),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: CityFixSpacing.xs),
          Expanded(
            child: visible.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(CityFixSpacing.lg),
                    child: CityFixEmptyState(
                      title: initialTab == ReportFilterTab.all
                          ? 'No reports submitted yet'
                          : 'No ${initialTab.chipLabel.toLowerCase()} reports',
                      message: initialTab == ReportFilterTab.all
                          ? 'Your submitted civic infrastructure reports will appear here with live status tracking.'
                          : 'Reports matching the ${initialTab.chipLabel} status will appear here.',
                      icon: CityFixIcons.issues,
                      actionLabel: initialTab == ReportFilterTab.all
                          ? 'Report an Issue'
                          : 'View All Reports',
                      onActionTap: initialTab == ReportFilterTab.all
                          ? () => context.push('/report')
                          : () => context.go('/reports'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    itemCount: visible.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: CityFixSpacing.xs),
                    itemBuilder: (context, index) {
                      final issue = visible[index];
                      final dist = DistanceUtils.formatDistance(
                        userCoords,
                        issue.location.coordinates,
                      );
                      return CityFixIssueCard(
                        issue: issue,
                        thumbnail: IssueAttachmentPreview(
                          issue: issue,
                          compact: true,
                        ),
                        distanceLabel: dist.isNotEmpty ? dist : null,
                        onTap: () => context.push('/issues/${issue.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
