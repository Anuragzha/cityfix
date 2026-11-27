import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 29: `/reports/:id/timeline` — Dedicated audit timeline for a submitted issue.
class ReportTimelineScreen extends ConsumerWidget {
  const ReportTimelineScreen({required this.issueId, super.key});

  final String issueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issue = ref
        .watch(issuesProvider)
        .where((i) => i.id == issueId)
        .firstOrNull;

    if (issue == null) {
      return CitizenPageScaffold(
        title: 'Status Timeline',
        body: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.lg),
          child: CityFixEmptyState(
            title: 'Timeline Unavailable',
            message:
                'No report with ID "$issueId" exists in your current session.',
            icon: CityFixIcons.issues,
            actionLabel: 'View My Reports',
            onActionTap: () => context.go('/reports'),
          ),
        ),
      );
    }

    final dept = issue.assignedDepartmentId ?? issue.category.departmentHint;

    return CitizenPageScaffold(
      title: 'Status Timeline',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CityFixCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        issue.id,
                        style: CityFixTypography.numericLabel.copyWith(
                          color: CityFixColors.primaryAccent,
                        ),
                      ),
                      CityFixStatusBadge(status: issue.status, compact: true),
                    ],
                  ),
                  const SizedBox(height: CityFixSpacing.xs),
                  Text(issue.title, style: CityFixTypography.titleMedium),
                  const SizedBox(height: CityFixSpacing.xxs),
                  Text(
                    issue.location.formattedSummary,
                    style: CityFixTypography.bodySmall,
                  ),
                  const SizedBox(height: CityFixSpacing.xs),
                  Text(
                    'Assigned Division: $dept',
                    style: CityFixTypography.labelSmall.copyWith(
                      color: CityFixColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text(
              'Resolution Stages',
              style: CityFixTypography.titleSmall,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixTimelineStepper(steps: issue.timeline),
            const SizedBox(height: CityFixSpacing.lg),
            CityFixButton(
              label: 'Back to Issue Details',
              variant: CityFixButtonVariant.outlined,
              isExpanded: true,
              onPressed: () => context.go('/issues/${issue.id}'),
            ),
          ],
        ),
      ),
    );
  }
}
