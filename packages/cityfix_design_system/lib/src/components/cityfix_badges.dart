import 'package:flutter/material.dart';

import '../icons/cityfix_icons.dart';
import '../models/issue_models.dart';
import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';

/// Semantic badge showing an [IssueStatus] (`8px` radius).
class CityFixStatusBadge extends StatelessWidget {
  const CityFixStatusBadge({
    required this.status,
    super.key,
    this.showIcon = true,
    this.compact = false,
  });

  final IssueStatus status;
  final bool showIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = CityFixIcons.colorForStatus(status);
    return _SemanticPill(
      label: status.label,
      color: color,
      icon: showIcon ? CityFixIcons.forStatus(status) : null,
      compact: compact,
    );
  }
}

/// Semantic badge showing an [IssueSeverity] priority level (`8px` radius).
class CityFixPriorityBadge extends StatelessWidget {
  const CityFixPriorityBadge({
    required this.severity,
    super.key,
    this.showIcon = false,
    this.compact = false,
  });

  final IssueSeverity severity;
  final bool showIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = CityFixIcons.colorForSeverity(severity);
    return _SemanticPill(
      label: severity.badgeLabel,
      color: color,
      icon: showIcon ? CityFixIcons.forSeverity(severity) : null,
      compact: compact,
    );
  }
}

class _SemanticPill extends StatelessWidget {
  const _SemanticPill({
    required this.label,
    required this.color,
    this.icon,
    this.compact = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? CityFixSpacing.xs : CityFixSpacing.sm - 2,
        vertical: compact ? 3 : CityFixSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: CityFixColors.tint(color, 0.14),
        borderRadius: CityFixRadii.badgeRadius,
        border: Border.all(color: CityFixColors.borderTint(color, 0.34)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: compact ? 12 : 14, color: color),
            const SizedBox(width: CityFixSpacing.xxs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CityFixTypography.labelSmall.copyWith(
                color: color,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter chip with optional tabular count badge matching mobile & web filters.
class CityFixFilterChip extends StatelessWidget {
  const CityFixFilterChip({
    required this.label,
    required this.isSelected,
    this.onTap,
    super.key,
    this.count,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final int? count;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? CityFixColors.primaryAccent
        : CityFixColors.secondaryBg;
    final fg = isSelected
        ? CityFixColors.textOnAccent
        : CityFixColors.textSecondary;
    final border = isSelected
        ? CityFixColors.primaryAccent
        : CityFixColors.border;

    final displayLabel = count != null ? '$label ($count)' : label;

    return Material(
      color: bg,
      borderRadius: CityFixRadii.chipRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: CityFixRadii.chipRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: CityFixSpacing.sm,
            vertical: CityFixSpacing.xs - 1,
          ),
          decoration: BoxDecoration(
            borderRadius: CityFixRadii.chipRadius,
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: CityFixSpacing.xxs + 2),
              ],
              Flexible(
                child: Text(
                  displayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CityFixTypography.numericLabel.copyWith(
                    color: fg,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
