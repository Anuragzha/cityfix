import 'package:flutter/material.dart';

import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';
import 'cityfix_button.dart';

/// Surface emphasis options for [CityFixCard].
enum CityFixCardVariant { standard, subtle, elevated }

/// Restrained dark-surface container with crisp `1px` border and `12px` radius.
class CityFixCard extends StatelessWidget {
  const CityFixCard({
    required this.child,
    super.key,
    this.padding = CityFixSpacing.cardPadding,
    this.variant = CityFixCardVariant.standard,
    this.borderColor,
    this.backgroundColor,
    this.borderRadius = CityFixRadii.cardRadius,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final CityFixCardVariant variant;
  final Color? borderColor;
  final Color? backgroundColor;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg =
        backgroundColor ??
        switch (variant) {
          CityFixCardVariant.standard => CityFixColors.cardBg,
          CityFixCardVariant.subtle => CityFixColors.secondaryBg,
          CityFixCardVariant.elevated => CityFixColors.elevatedSurface,
        };

    final decoration = BoxDecoration(
      color: bg,
      borderRadius: borderRadius,
      border: Border.all(color: borderColor ?? CityFixColors.border),
    );

    if (onTap == null) {
      return Container(decoration: decoration, padding: padding, child: child);
    }

    return Material(
      color: bg,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(color: borderColor ?? CityFixColors.border),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Section title row with optional subtitle, leading icon, and trailing action.
class CityFixSectionHeader extends StatelessWidget {
  const CityFixSectionHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.leadingIcon,
    this.actionLabel,
    this.actionIcon = Icons.arrow_forward_rounded,
    this.onActionTap,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (leadingIcon != null) ...<Widget>[
          Icon(leadingIcon, size: 18, color: CityFixColors.textSecondary),
          const SizedBox(width: CityFixSpacing.xs),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.titleMedium,
              ),
              if (subtitle != null && subtitle!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: CityFixTypography.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onActionTap != null) ...<Widget>[
          const SizedBox(width: CityFixSpacing.xs),
          InkWell(
            onTap: onActionTap,
            borderRadius: CityFixRadii.badgeRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.xs,
                vertical: CityFixSpacing.xxs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    actionLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CityFixTypography.labelMedium.copyWith(
                      color: CityFixColors.primaryAccent,
                    ),
                  ),
                  if (actionIcon != null) ...<Widget>[
                    const SizedBox(width: CityFixSpacing.xxs),
                    Icon(
                      actionIcon,
                      size: 14,
                      color: CityFixColors.primaryAccent,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Modal confirmation dialog with restrained dark styling (`16px` radius).
class CityFixConfirmDialog extends StatelessWidget {
  const CityFixConfirmDialog({
    required this.title,
    required this.message,
    super.key,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.isDestructive = false,
    this.icon,
    this.onConfirm,
    this.onCancel,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final IconData? icon;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  /// Presents the confirmation dialog and resolves to `true` when confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => CityFixConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        icon: icon,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final accent = isDestructive
        ? CityFixColors.critical
        : CityFixColors.primaryAccent;

    return Dialog(
      backgroundColor: CityFixColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: CityFixRadii.modalRadius,
        side: BorderSide(color: CityFixColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: CityFixColors.tint(accent),
                    borderRadius: CityFixRadii.badgeRadius,
                    border: Border.all(color: CityFixColors.borderTint(accent)),
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
                const SizedBox(height: CityFixSpacing.sm),
              ],
              Text(title, style: CityFixTypography.headlineSmall),
              const SizedBox(height: CityFixSpacing.xs),
              Text(message, style: CityFixTypography.bodyMedium),
              const SizedBox(height: CityFixSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Flexible(
                    child: CityFixButton(
                      label: cancelLabel,
                      variant: CityFixButtonVariant.outlined,
                      size: CityFixButtonSize.small,
                      onPressed:
                          onCancel ??
                          () => Navigator.of(context).maybePop(false),
                    ),
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  Flexible(
                    child: CityFixButton(
                      label: confirmLabel,
                      variant: isDestructive
                          ? CityFixButtonVariant.critical
                          : CityFixButtonVariant.primary,
                      size: CityFixButtonSize.small,
                      onPressed:
                          onConfirm ??
                          () => Navigator.of(context).maybePop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
