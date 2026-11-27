import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 22: `/report/category` — Dedicated civic category picker for report drafts.
class CategorySelectionScreen extends ConsumerWidget {
  const CategorySelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(reportDraftProvider).category;

    return CitizenPageScaffold(
      title: 'Select Category',
      body: ListView.separated(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        itemCount: CategoryConfig.defaults.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: CityFixSpacing.xs),
        itemBuilder: (context, index) {
          final cfg = CategoryConfig.defaults[index];
          final isSelected = selected == cfg.category;

          return CityFixCard(
            borderColor: isSelected
                ? CityFixColors.primaryAccent
                : CityFixColors.border,
            backgroundColor: isSelected
                ? CityFixColors.tint(CityFixColors.primaryAccent, 0.12)
                : CityFixColors.cardBg,
            onTap: () {
              ref.read(reportDraftProvider.notifier).setCategory(cfg.category);
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/report');
              }
            },
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: CityFixColors.tint(cfg.color, 0.16),
                    borderRadius: CityFixRadii.badgeRadius,
                    border: Border.all(
                      color: CityFixColors.borderTint(cfg.color, 0.35),
                    ),
                  ),
                  child: Icon(cfg.icon, color: cfg.color, size: 22),
                ),
                const SizedBox(width: CityFixSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(cfg.label, style: CityFixTypography.titleSmall),
                      const SizedBox(height: 2),
                      Text(cfg.description, style: CityFixTypography.bodySmall),
                      const SizedBox(height: 2),
                      Text(
                        cfg.departmentName,
                        style: CityFixTypography.labelSmall.copyWith(
                          color: CityFixColors.primaryAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: CityFixSpacing.xs),
                Icon(
                  isSelected
                      ? CityFixIcons.check
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected
                      ? CityFixColors.primaryAccent
                      : CityFixColors.textMuted,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
