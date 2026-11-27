import 'package:flutter/material.dart';

import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';
import 'cityfix_card.dart';

/// Metric KPI card with colored icon tile, tabular count, and optional trend.
///
/// Adapts safely to narrow `320px` multi-column grids as well as wide desktop rows.
class CityFixKpiCard extends StatelessWidget {
  const CityFixKpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    super.key,
    this.trendLabel,
    this.isPositiveTrend = true,
    this.caption,
    this.compact = false,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String? trendLabel;
  final bool isPositiveTrend;
  final String? caption;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTight = compact || constraints.maxWidth < 180;
        final trendColor = isPositiveTrend
            ? CityFixColors.success
            : CityFixColors.critical;

        final iconBox = Container(
          width: isTight ? 32 : 40,
          height: isTight ? 32 : 40,
          decoration: BoxDecoration(
            color: CityFixColors.tint(accentColor, 0.16),
            borderRadius: CityFixRadii.badgeRadius,
            border: Border.all(
              color: CityFixColors.borderTint(accentColor, 0.35),
            ),
          ),
          child: Icon(icon, size: isTight ? 17 : 20, color: accentColor),
        );

        final valueText = Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: isTight
              ? CityFixTypography.kpiValueCompact
              : CityFixTypography.kpiValue,
        );

        final labelText = Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: CityFixTypography.labelSmall.copyWith(
            color: CityFixColors.textSecondary,
            fontSize: isTight ? 11 : 12,
          ),
        );

        final trendBadge = trendLabel != null && trendLabel!.trim().isNotEmpty
            ? Text(
                trendLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.numericLabel.copyWith(
                  color: trendColor,
                  fontSize: 11,
                ),
              )
            : null;

        return CityFixCard(
          onTap: onTap,
          padding: isTight
              ? const EdgeInsets.all(CityFixSpacing.sm)
              : CityFixSpacing.cardPadding,
          child: isTight
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        iconBox,
                        if (trendBadge != null) ...<Widget>[
                          const SizedBox(width: CityFixSpacing.xxs),
                          Flexible(child: trendBadge),
                        ],
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    valueText,
                    const SizedBox(height: 2),
                    labelText,
                  ],
                )
              : Row(
                  children: <Widget>[
                    iconBox,
                    const SizedBox(width: CityFixSpacing.sm),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          labelText,
                          const SizedBox(height: CityFixSpacing.xxs),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: <Widget>[
                              Flexible(child: valueText),
                              if (trendBadge != null) ...<Widget>[
                                const SizedBox(width: CityFixSpacing.xs),
                                trendBadge,
                              ],
                            ],
                          ),
                          if (caption != null &&
                              caption!.trim().isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              caption!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CityFixTypography.labelSmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
