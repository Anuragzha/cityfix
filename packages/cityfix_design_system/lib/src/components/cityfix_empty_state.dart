import 'package:flutter/material.dart';

import '../icons/cityfix_icons.dart';
import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';
import 'cityfix_button.dart';
import 'cityfix_card.dart';

/// Honest empty-state panel used when no live records or filters match.
class CityFixEmptyState extends StatelessWidget {
  const CityFixEmptyState({
    required this.title,
    required this.message,
    super.key,
    this.icon = CityFixIcons.issues,
    this.accentColor = CityFixColors.primaryAccent,
    this.actionLabel,
    this.onActionTap,
    this.compact = false,
    this.wrapInCard = true,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color accentColor;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final bool compact;
  final bool wrapInCard;

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: compact ? 42 : 52,
              height: compact ? 42 : 52,
              decoration: BoxDecoration(
                color: CityFixColors.tint(accentColor, 0.14),
                borderRadius: CityFixRadii.cardRadius,
                border: Border.all(
                  color: CityFixColors.borderTint(accentColor, 0.30),
                ),
              ),
              child: Icon(icon, size: compact ? 22 : 26, color: accentColor),
            ),
            SizedBox(height: compact ? CityFixSpacing.xs : CityFixSpacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: compact
                  ? CityFixTypography.titleSmall
                  : CityFixTypography.titleMedium,
            ),
            const SizedBox(height: CityFixSpacing.xxs),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: CityFixTypography.bodySmall.copyWith(
                color: CityFixColors.textSecondary,
              ),
            ),
            if (actionLabel != null && onActionTap != null) ...<Widget>[
              SizedBox(height: compact ? CityFixSpacing.sm : CityFixSpacing.md),
              CityFixButton(
                label: actionLabel!,
                onPressed: onActionTap,
                size: compact
                    ? CityFixButtonSize.small
                    : CityFixButtonSize.medium,
              ),
            ],
          ],
        ),
      ),
    );

    if (!wrapInCard) return content;
    return CityFixCard(
      variant: CityFixCardVariant.subtle,
      padding: EdgeInsets.all(compact ? CityFixSpacing.md : CityFixSpacing.xl),
      child: content,
    );
  }
}

/// Error-state panel with optional retry action.
class CityFixErrorState extends StatelessWidget {
  const CityFixErrorState({
    required this.title,
    required this.message,
    super.key,
    this.retryLabel = 'Try Again',
    this.onRetry,
    this.compact = false,
    this.wrapInCard = true,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;
  final bool compact;
  final bool wrapInCard;

  @override
  Widget build(BuildContext context) {
    return CityFixEmptyState(
      title: title,
      message: message,
      icon: CityFixIcons.error,
      accentColor: CityFixColors.critical,
      actionLabel: onRetry != null ? retryLabel : null,
      onActionTap: onRetry,
      compact: compact,
      wrapInCard: wrapInCard,
    );
  }
}
