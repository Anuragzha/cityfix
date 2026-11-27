import 'package:flutter/material.dart';

import '../models/issue_models.dart';
import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';

/// Layout modes for [CityFixCategoryTile].
enum CityFixCategoryTileLayout { grid, compact }

/// Selectable civic category tile matching CityFix Home and Report screens.
class CityFixCategoryTile extends StatelessWidget {
  const CityFixCategoryTile({
    required this.config,
    super.key,
    this.isSelected = false,
    this.count,
    this.layout = CityFixCategoryTileLayout.grid,
    this.onTap,
  });

  final CategoryConfig config;
  final bool isSelected;
  final int? count;
  final CityFixCategoryTileLayout layout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? CityFixColors.tint(CityFixColors.primaryAccent, 0.12)
        : CityFixColors.cardBg;
    final border = isSelected
        ? CityFixColors.primaryAccent
        : CityFixColors.border;

    final iconBox = Container(
      width: layout == CityFixCategoryTileLayout.grid ? 40 : 32,
      height: layout == CityFixCategoryTileLayout.grid ? 40 : 32,
      decoration: BoxDecoration(
        color: CityFixColors.tint(config.color, 0.16),
        borderRadius: CityFixRadii.badgeRadius,
        border: Border.all(color: CityFixColors.borderTint(config.color, 0.30)),
      ),
      child: Icon(
        config.icon,
        size: layout == CityFixCategoryTileLayout.grid ? 20 : 17,
        color: config.color,
      ),
    );

    return Material(
      color: bg,
      borderRadius: CityFixRadii.cardRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: CityFixRadii.cardRadius,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: layout == CityFixCategoryTileLayout.grid
                ? CityFixSpacing.xs
                : CityFixSpacing.sm,
            vertical: layout == CityFixCategoryTileLayout.grid
                ? CityFixSpacing.sm
                : CityFixSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: CityFixRadii.cardRadius,
            border: Border.all(color: border, width: isSelected ? 1.5 : 1),
          ),
          child: layout == CityFixCategoryTileLayout.grid
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    iconBox,
                    const SizedBox(height: CityFixSpacing.xs),
                    Text(
                      config.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: CityFixTypography.labelMedium.copyWith(
                        color: isSelected
                            ? CityFixColors.primaryAccent
                            : CityFixColors.textPrimary,
                      ),
                    ),
                    if (count != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        '$count',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CityFixTypography.numericLabel.copyWith(
                          color: CityFixColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    iconBox,
                    const SizedBox(width: CityFixSpacing.xs),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            config.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelMedium.copyWith(
                              color: isSelected
                                  ? CityFixColors.primaryAccent
                                  : CityFixColors.textPrimary,
                            ),
                          ),
                          if (count != null)
                            Text(
                              '$count issues',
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
      ),
    );
  }
}
