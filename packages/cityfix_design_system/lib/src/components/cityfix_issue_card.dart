import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../icons/cityfix_icons.dart';
import '../models/issue_models.dart';
import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';
import 'cityfix_badges.dart';
import 'cityfix_card.dart';

/// Responsive civic issue list/preview card safe down to `320px` widths.
class CityFixIssueCard extends StatelessWidget {
  const CityFixIssueCard({
    required this.issue,
    super.key,
    this.thumbnail,
    this.distanceLabel,
    this.showUpvote = false,
    this.onTap,
    this.onUpvoteTap,
    this.compact = false,
  });

  final CivicIssue issue;
  final Widget? thumbnail;
  final String? distanceLabel;
  final bool showUpvote;
  final VoidCallback? onTap;
  final VoidCallback? onUpvoteTap;
  final bool compact;

  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy • h:mm a');

  @override
  Widget build(BuildContext context) {
    final categoryConfig = CategoryConfig.forCategory(issue.category);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isVeryNarrow = constraints.maxWidth < 310;
        final thumbSize = compact || isVeryNarrow ? 52.0 : 64.0;

        final leadingThumb = ClipRRect(
          borderRadius: CityFixRadii.badgeRadius,
          child: SizedBox(
            width: thumbSize,
            height: thumbSize,
            child:
                thumbnail ??
                Container(
                  decoration: BoxDecoration(
                    color: CityFixColors.tint(categoryConfig.color, 0.14),
                    borderRadius: CityFixRadii.badgeRadius,
                    border: Border.all(
                      color: CityFixColors.borderTint(
                        categoryConfig.color,
                        0.30,
                      ),
                    ),
                  ),
                  child: Icon(
                    categoryConfig.icon,
                    color: categoryConfig.color,
                    size: thumbSize * 0.44,
                  ),
                ),
          ),
        );

        final locationParts = <String>[
          issue.location.shortLabel,
          if (distanceLabel != null && distanceLabel!.trim().isNotEmpty)
            distanceLabel!.trim(),
        ];
        final locationLine = locationParts.join(' • ');
        final timeLine = _dateFormat.format(issue.createdAt);

        return CityFixCard(
          onTap: onTap,
          padding: compact
              ? CityFixSpacing.compactCardPadding
              : CityFixSpacing.cardPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              leadingThumb,
              const SizedBox(width: CityFixSpacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      runSpacing: CityFixSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        CityFixPriorityBadge(
                          severity: issue.severity,
                          compact: true,
                        ),
                        CityFixStatusBadge(status: issue.status, compact: true),
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Text(
                      issue.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.titleSmall,
                    ),
                    const SizedBox(height: CityFixSpacing.xxs),
                    Row(
                      children: <Widget>[
                        const Icon(
                          CityFixIcons.location,
                          size: 13,
                          color: CityFixColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            locationLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            timeLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelSmall,
                          ),
                        ),
                        if (showUpvote) ...<Widget>[
                          const SizedBox(width: CityFixSpacing.xs),
                          InkWell(
                            onTap: onUpvoteTap,
                            borderRadius: CityFixRadii.badgeRadius,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: CityFixSpacing.xxs + 2,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    CityFixIcons.upvote,
                                    size: 13,
                                    color: issue.isUpvotedByCurrentUser
                                        ? CityFixColors.primaryAccent
                                        : CityFixColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${issue.upvoteCount}',
                                    style: CityFixTypography.numericLabel
                                        .copyWith(
                                          color: issue.isUpvotedByCurrentUser
                                              ? CityFixColors.primaryAccent
                                              : CityFixColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (onTap != null && !isVeryNarrow) ...<Widget>[
                const SizedBox(width: CityFixSpacing.xxs),
                const Padding(
                  padding: EdgeInsets.only(top: CityFixSpacing.md),
                  child: Icon(
                    CityFixIcons.chevronRight,
                    size: 18,
                    color: CityFixColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
