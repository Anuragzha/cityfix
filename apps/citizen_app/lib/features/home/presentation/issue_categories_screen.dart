import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 14: `/categories` — Civic issue category directory & municipal departments.
class IssueCategoriesScreen extends ConsumerWidget {
  const IssueCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issues = ref.watch(issuesProvider);
    final counts = <IssueCategory, int>{
      for (final category in IssueCategory.values) category: 0,
    };
    for (final issue in issues) {
      counts[issue.category] = (counts[issue.category] ?? 0) + 1;
    }

    return CitizenPageScaffold(
      title: 'Issue Categories',
      body: ListView.separated(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        itemCount: CategoryConfig.defaults.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: CityFixSpacing.sm),
        itemBuilder: (context, index) {
          final cfg = CategoryConfig.defaults[index];
          final count = counts[cfg.category] ?? 0;

          return CityFixCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                          Text(cfg.label, style: CityFixTypography.titleMedium),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CityFixSpacing.xs,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: CityFixColors.secondaryBg,
                        borderRadius: CityFixRadii.badgeRadius,
                        border: Border.all(color: CityFixColors.border),
                      ),
                      child: Text(
                        '$count',
                        style: CityFixTypography.numericLabel,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CityFixSpacing.xs),
                Text(cfg.description, style: CityFixTypography.bodySmall),
                const SizedBox(height: CityFixSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: CityFixButton(
                        label: 'View Issues',
                        variant: CityFixButtonVariant.outlined,
                        size: CityFixButtonSize.small,
                        onPressed: () => context.push(
                          '/issues/nearby?category=${cfg.category.id}',
                        ),
                      ),
                    ),
                    const SizedBox(width: CityFixSpacing.xs),
                    Expanded(
                      child: CityFixButton(
                        label: 'Report',
                        size: CityFixButtonSize.small,
                        onPressed: () {
                          ref
                              .read(reportDraftProvider.notifier)
                              .setCategory(cfg.category);
                          unawaited(context.push('/report'));
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
