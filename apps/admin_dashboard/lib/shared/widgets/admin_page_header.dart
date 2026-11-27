import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';

/// Responsive page title header with subtitle, scope pill, and action widgets.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({
    required this.title,
    required this.subtitle,
    super.key,
    this.scopeLabel,
    this.actions = const <Widget>[],
    this.leadingAction,
  });

  final String title;
  final String subtitle;
  final String? scopeLabel;
  final List<Widget> actions;
  final Widget? leadingAction;

  @override
  Widget build(BuildContext context) {
    final titleBlock = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (leadingAction != null) ...<Widget>[
          leadingAction!,
          const SizedBox(width: CityFixSpacing.xs),
        ],
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: CityFixSpacing.xs,
                runSpacing: CityFixSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CityFixTypography.headlineLarge,
                  ),
                  if (scopeLabel != null && scopeLabel!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CityFixSpacing.xs,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: CityFixColors.tint(
                          CityFixColors.primaryAccent,
                          0.14,
                        ),
                        borderRadius: CityFixRadii.badgeRadius,
                        border: Border.all(
                          color: CityFixColors.borderTint(
                            CityFixColors.primaryAccent,
                            0.32,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            CityFixIcons.location,
                            size: 12,
                            color: CityFixColors.primaryAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            scopeLabel!,
                            style: CityFixTypography.labelSmall.copyWith(
                              color: CityFixColors.primaryAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < 760;
        if (stackVertically || actions.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              titleBlock,
              if (actions.isNotEmpty) ...<Widget>[
                const SizedBox(height: CityFixSpacing.sm),
                Wrap(
                  spacing: CityFixSpacing.xs,
                  runSpacing: CityFixSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actions
                      .map((w) => IntrinsicWidth(child: w))
                      .toList(),
                ),
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: titleBlock),
            const SizedBox(width: CityFixSpacing.md),
            Flexible(
              flex: 0,
              child: Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: CityFixSpacing.xs,
                  runSpacing: CityFixSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.end,
                  children: actions
                      .map((w) => IntrinsicWidth(child: w))
                      .toList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
