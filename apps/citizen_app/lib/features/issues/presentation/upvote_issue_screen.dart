import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 32: `/community/issues/:id/upvote` — Dedicated community corroboration & upvote screen.
class UpvoteIssueScreen extends ConsumerWidget {
  const UpvoteIssueScreen({required this.issueId, super.key});

  final String issueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issue = ref
        .watch(issuesProvider)
        .where((i) => i.id == issueId)
        .firstOrNull;

    if (issue == null) {
      return CitizenPageScaffold(
        title: 'Support Issue',
        body: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.lg),
          child: CityFixEmptyState(
            title: 'Issue Not Found',
            message:
                'Cannot record an upvote because "$issueId" is not present in session state.',
            icon: CityFixIcons.upvote,
            actionLabel: 'Back to Home',
            onActionTap: () => context.go('/home'),
          ),
        ),
      );
    }

    final isUpvoted = issue.isUpvotedByCurrentUser;

    return CitizenPageScaffold(
      title: 'Community Support',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: CityFixColors.tint(
                    isUpvoted
                        ? CityFixColors.primaryAccent
                        : CityFixColors.secondaryAccent,
                    0.16,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: CityFixColors.borderTint(
                      isUpvoted
                          ? CityFixColors.primaryAccent
                          : CityFixColors.secondaryAccent,
                      0.45,
                    ),
                  ),
                ),
                child: Icon(
                  CityFixIcons.upvote,
                  size: 36,
                  color: isUpvoted
                      ? CityFixColors.primaryAccent
                      : CityFixColors.secondaryAccent,
                ),
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            Text(
              '${issue.upvoteCount}',
              textAlign: TextAlign.center,
              style: CityFixTypography.kpiValue.copyWith(fontSize: 36),
            ),
            const Text(
              'Verified Citizen Endorsements',
              textAlign: TextAlign.center,
              style: CityFixTypography.bodySmall,
            ),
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
                  const SizedBox(height: CityFixSpacing.xxs),
                  Text(
                    issue.location.formattedSummary,
                    style: CityFixTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text(
              'Upvoting confirms you are also affected by this civic issue and helps municipal dispatchers prioritize field inspection.',
              textAlign: TextAlign.center,
              style: CityFixTypography.bodySmall,
            ),
            const SizedBox(height: CityFixSpacing.xl),
            CityFixButton(
              label: isUpvoted ? 'Remove Upvote' : 'Upvote This Issue',
              icon: CityFixIcons.upvote,
              variant: isUpvoted
                  ? CityFixButtonVariant.secondary
                  : CityFixButtonVariant.primary,
              isExpanded: true,
              size: CityFixButtonSize.large,
              onPressed: () =>
                  ref.read(issuesProvider.notifier).toggleUpvote(issue.id),
            ),
            const SizedBox(height: CityFixSpacing.sm),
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
