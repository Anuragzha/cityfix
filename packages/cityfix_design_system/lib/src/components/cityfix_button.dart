import 'package:flutter/material.dart';

import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';

/// Visual hierarchy variants for [CityFixButton].
enum CityFixButtonVariant { primary, secondary, outlined, ghost, critical }

/// Height and padding presets for [CityFixButton].
enum CityFixButtonSize {
  small(height: 36, horizontalPadding: 12, fontSize: 13, iconSize: 16),
  medium(height: 44, horizontalPadding: 16, fontSize: 14, iconSize: 18),
  large(height: 52, horizontalPadding: 20, fontSize: 15, iconSize: 20);

  const CityFixButtonSize({
    required this.height,
    required this.horizontalPadding,
    required this.fontSize,
    required this.iconSize,
  });

  final double height;
  final double horizontalPadding;
  final double fontSize;
  final double iconSize;
}

/// Overflow-safe, token-aligned action button shared across CityFix apps.
class CityFixButton extends StatelessWidget {
  const CityFixButton({
    required this.label,
    this.onPressed,
    super.key,
    this.variant = CityFixButtonVariant.primary,
    this.size = CityFixButtonSize.medium,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.isExpanded = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final CityFixButtonVariant variant;
  final CityFixButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool isExpanded;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    final (
      Color background,
      Color foreground,
      BorderSide borderSide,
    ) = switch (variant) {
      CityFixButtonVariant.primary => (
        isEnabled ? CityFixColors.primaryAccent : CityFixColors.elevatedSurface,
        isEnabled ? CityFixColors.textOnAccent : CityFixColors.textMuted,
        BorderSide.none,
      ),
      CityFixButtonVariant.secondary => (
        isEnabled ? CityFixColors.elevatedSurface : CityFixColors.secondaryBg,
        isEnabled ? CityFixColors.textPrimary : CityFixColors.textMuted,
        const BorderSide(color: CityFixColors.border),
      ),
      CityFixButtonVariant.outlined => (
        Colors.transparent,
        isEnabled ? CityFixColors.textPrimary : CityFixColors.textMuted,
        BorderSide(
          color: isEnabled
              ? CityFixColors.border
              : CityFixColors.border.withValues(alpha: 0.45),
        ),
      ),
      CityFixButtonVariant.ghost => (
        Colors.transparent,
        isEnabled ? CityFixColors.primaryAccent : CityFixColors.textMuted,
        BorderSide.none,
      ),
      CityFixButtonVariant.critical => (
        Colors.transparent,
        isEnabled ? CityFixColors.critical : CityFixColors.textMuted,
        BorderSide(
          color: isEnabled
              ? CityFixColors.borderTint(CityFixColors.critical, 0.65)
              : CityFixColors.border.withValues(alpha: 0.45),
        ),
      ),
    };

    final child = Row(
      mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (isLoading) ...<Widget>[
          SizedBox(
            width: size.iconSize,
            height: size.iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          ),
          const SizedBox(width: CityFixSpacing.xs),
        ] else if (icon != null) ...<Widget>[
          Icon(icon, size: size.iconSize, color: foreground),
          const SizedBox(width: CityFixSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: CityFixTypography.labelLarge.copyWith(
              fontSize: size.fontSize,
              color: foreground,
            ),
          ),
        ),
        if (!isLoading && trailingIcon != null) ...<Widget>[
          const SizedBox(width: CityFixSpacing.xs),
          Icon(trailingIcon, size: size.iconSize, color: foreground),
        ],
      ],
    );

    final button = Material(
      color: background,
      borderRadius: CityFixRadii.buttonRadius,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: CityFixRadii.buttonRadius,
        child: Container(
          constraints: BoxConstraints(minHeight: size.height),
          padding: EdgeInsets.symmetric(
            horizontal: size.horizontalPadding,
            vertical: CityFixSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: CityFixRadii.buttonRadius,
            border: borderSide == BorderSide.none
                ? null
                : Border.fromBorderSide(borderSide),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    final sized = isExpanded
        ? SizedBox(width: double.infinity, child: button)
        : button;

    if (semanticLabel != null) {
      return Semantics(
        button: true,
        enabled: isEnabled,
        label: semanticLabel,
        child: sized,
      );
    }
    return sized;
  }
}
