import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 24: `/report/confirmation` — Post-submission receipt & tracking links.
class SubmissionConfirmationScreen extends ConsumerWidget {
  const SubmissionConfirmationScreen({super.key, this.issueId});

  final String? issueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issues = ref.watch(issuesProvider);
    final issue = issueId != null
        ? issues.where((item) => item.id == issueId).firstOrNull
        : issues.firstOrNull;

    return CitizenPageScaffold(
      title: 'Submission Confirmed',
      onBackPressed: () => context.go('/home'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: CityFixSpacing.md),
            Center(
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: CityFixColors.tint(CityFixColors.success, 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: CityFixColors.borderTint(
                      CityFixColors.success,
                      0.45,
                    ),
                  ),
                ),
                child: const Icon(
                  CityFixIcons.check,
                  size: 42,
                  color: CityFixColors.success,
                ),
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text(
              'Civic Report Logged',
              textAlign: TextAlign.center,
              style: CityFixTypography.headlineLarge,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            Text(
              issue != null
                  ? 'Your report ${issue.id} has been saved and queued for municipal review.'
                  : 'Your civic report has been submitted.',
              textAlign: TextAlign.center,
              style: CityFixTypography.bodyMedium,
            ),
            if (issue != null) ...<Widget>[
              const SizedBox(height: CityFixSpacing.lg),
              CityFixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      runSpacing: CityFixSpacing.xs,
                      children: <Widget>[
                        CityFixPriorityBadge(severity: issue.severity),
                        CityFixStatusBadge(status: issue.status),
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    Text(issue.title, style: CityFixTypography.titleMedium),
                    const SizedBox(height: CityFixSpacing.xs),
                    Text(
                      issue.location.formattedSummary,
                      style: CityFixTypography.bodySmall,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Text(
                      'Department: ${issue.assignedDepartmentId ?? issue.category.departmentHint}',
                      style: CityFixTypography.labelSmall.copyWith(
                        color: CityFixColors.primaryAccent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CityFixSpacing.xl),
              CityFixButton(
                label: 'Track Issue Status',
                isExpanded: true,
                size: CityFixButtonSize.large,
                onPressed: () => context.go('/issues/${issue.id}'),
              ),
              const SizedBox(height: CityFixSpacing.sm),
            ] else ...<Widget>[const SizedBox(height: CityFixSpacing.xl)],
            CityFixButton(
              label: 'View My Reports',
              variant: CityFixButtonVariant.secondary,
              isExpanded: true,
              onPressed: () => context.go('/reports'),
            ),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixButton(
              label: 'Back to Home',
              variant: CityFixButtonVariant.ghost,
              isExpanded: true,
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      ),
    );
  }
}
