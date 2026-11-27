import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';
import '../../../shared/widgets/issue_attachment_preview.dart';

/// Route 19: `/issues/:id` — Detailed view with photo, timeline, map, and upvote CTA.
class IssueDetailsScreen extends ConsumerStatefulWidget {
  const IssueDetailsScreen({required this.issueId, super.key});

  final String issueId;

  @override
  ConsumerState<IssueDetailsScreen> createState() => _IssueDetailsScreenState();
}

class _IssueDetailsScreenState extends ConsumerState<IssueDetailsScreen> {
  CityFixMapController? _miniMapController;

  @override
  void dispose() {
    _miniMapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final issues = ref.watch(issuesProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);
    final issue = issues.where((i) => i.id == widget.issueId).firstOrNull;

    if (issue == null) {
      return CitizenPageScaffold(
        title: 'Issue Details',
        body: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.lg),
          child: CityFixEmptyState(
            title: 'Issue Not Found',
            message:
                'No civic report with ID "${widget.issueId}" exists in your current session.',
            icon: CityFixIcons.issues,
            actionLabel: 'Back to Home',
            onActionTap: () => context.go('/home'),
          ),
        ),
      );
    }

    _miniMapController ??= CityFixMapController(
      initialCenter: issue.location.coordinates,
      initialZoom: 9.0,
    );

    final distanceText = DistanceUtils.formatDistance(
      userCoords,
      issue.location.coordinates,
    );
    final categoryConfig = CategoryConfig.forCategory(issue.category);

    return CitizenPageScaffold(
      title: 'Issue Details',
      actions: <Widget>[
        IconButton(
          tooltip: 'Share summary',
          icon: const Icon(CityFixIcons.share),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${issue.id}: ${issue.title} (${issue.location.shortLabel})',
                ),
              ),
            );
          },
        ),
      ],
      bottomBar: Row(
        children: <Widget>[
          Expanded(
            child: CityFixButton(
              label: 'Upvote (${issue.upvoteCount})',
              icon: CityFixIcons.upvote,
              variant: issue.isUpvotedByCurrentUser
                  ? CityFixButtonVariant.secondary
                  : CityFixButtonVariant.primary,
              onPressed: () =>
                  ref.read(issuesProvider.notifier).toggleUpvote(issue.id),
            ),
          ),
          const SizedBox(width: CityFixSpacing.xs),
          CityFixButton(
            label: 'Community',
            variant: CityFixButtonVariant.outlined,
            onPressed: () => context.push('/community/issues/${issue.id}'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Stack(
              children: <Widget>[
                IssueAttachmentPreview(issue: issue, height: 196),
                Positioned(
                  top: CityFixSpacing.sm,
                  right: CityFixSpacing.sm,
                  child: CityFixPriorityBadge(severity: issue.severity),
                ),
              ],
            ),
            const SizedBox(height: CityFixSpacing.md),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                CityFixStatusBadge(status: issue.status),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CityFixSpacing.xs,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: CityFixColors.tint(categoryConfig.color, 0.14),
                    borderRadius: CityFixRadii.badgeRadius,
                    border: Border.all(
                      color: CityFixColors.borderTint(
                        categoryConfig.color,
                        0.32,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        categoryConfig.icon,
                        size: 13,
                        color: categoryConfig.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        categoryConfig.label,
                        style: CityFixTypography.labelSmall.copyWith(
                          color: categoryConfig.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  issue.id,
                  style: CityFixTypography.numericLabel.copyWith(
                    color: CityFixColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: CityFixSpacing.sm),
            Text(issue.title, style: CityFixTypography.headlineSmall),
            const SizedBox(height: CityFixSpacing.xxs),
            Row(
              children: <Widget>[
                const Icon(
                  CityFixIcons.location,
                  size: 15,
                  color: CityFixColors.primaryAccent,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    distanceText.isNotEmpty
                        ? '${issue.location.formattedSummary} • $distanceText'
                        : issue.location.formattedSummary,
                    style: CityFixTypography.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: CityFixSpacing.md),

            // Status Timeline Section
            CityFixSectionHeader(
              title: 'Resolution Timeline',
              actionLabel: 'Full Timeline',
              onActionTap: () => context.push('/reports/${issue.id}/timeline'),
            ),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixTimelineStepper(steps: issue.timeline),
            const SizedBox(height: CityFixSpacing.md),

            // Description Section
            const Text('Description', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixCard(
              variant: CityFixCardVariant.subtle,
              child: Text(
                issue.description,
                style: CityFixTypography.bodyMedium.copyWith(
                  color: CityFixColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: CityFixSpacing.md),

            // Location Map Preview
            const Text('Pinned Location', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixMapView(
              issues: <CivicIssue>[issue],
              controller: _miniMapController,
              compactPreview: true,
              height: 150,
              showSurfaceToggle: false,
            ),
            const SizedBox(height: CityFixSpacing.md),
          ],
        ),
      ),
    );
  }
}
