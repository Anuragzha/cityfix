import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/issue_models.dart';
import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';
import 'cityfix_card.dart';

/// Vertical issue resolution timeline stepper matching CityFix Issue Details.
class CityFixTimelineStepper extends StatelessWidget {
  const CityFixTimelineStepper({
    required this.steps,
    super.key,
    this.wrapInCard = true,
    this.pendingTimestampText = 'Pending...',
  });

  final List<IssueTimelineStep> steps;
  final bool wrapInCard;
  final String pendingTimestampText;

  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy • h:mm a');

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return const SizedBox.shrink();
    }

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        return _TimelineStepRow(
          step: step,
          isLast: isLast,
          formattedTimestamp: step.timestamp != null
              ? _dateFormat.format(step.timestamp!)
              : pendingTimestampText,
        );
      }),
    );

    if (!wrapInCard) return column;
    return CityFixCard(child: column);
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({
    required this.step,
    required this.isLast,
    required this.formattedTimestamp,
  });

  final IssueTimelineStep step;
  final bool isLast;
  final String formattedTimestamp;

  @override
  Widget build(BuildContext context) {
    final Color nodeColor;
    if (step.status == IssueStatus.rejected) {
      nodeColor = CityFixColors.critical;
    } else if (step.isCompleted) {
      nodeColor = CityFixColors.success;
    } else if (step.isCurrent) {
      nodeColor = CityFixColors.secondaryAccent;
    } else {
      nodeColor = CityFixColors.textMuted;
    }

    final railColor = step.isCompleted
        ? CityFixColors.success.withValues(alpha: 0.45)
        : CityFixColors.divider;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 26,
            child: Column(
              children: <Widget>[
                _TimelineNode(
                  color: nodeColor,
                  isCompleted: step.isCompleted,
                  isCurrent: step.isCurrent,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: railColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: CityFixSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : CityFixSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    step.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CityFixTypography.titleSmall.copyWith(
                      color: (step.isCompleted || step.isCurrent)
                          ? CityFixColors.textPrimary
                          : CityFixColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formattedTimestamp,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CityFixTypography.labelSmall.copyWith(
                      color: step.timestamp != null
                          ? CityFixColors.textSecondary
                          : CityFixColors.textMuted,
                    ),
                  ),
                  if (step.note != null &&
                      step.note!.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: CityFixSpacing.xxs),
                    Text(
                      step.note!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({
    required this.color,
    required this.isCompleted,
    required this.isCurrent,
  });

  final Color color;
  final bool isCompleted;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: const Icon(
          Icons.check_rounded,
          size: 14,
          color: CityFixColors.textOnAccent,
        ),
      );
    }

    if (isCurrent) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: CityFixColors.tint(color, 0.2),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      );
    }

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: CityFixColors.secondaryBg,
        shape: BoxShape.circle,
        border: Border.all(color: CityFixColors.border, width: 1.5),
      ),
    );
  }
}
