import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_category_rule.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

/// Screen 10: Category Management (`/categories`) — manage civic categories,
/// SLA target hours, priority weights, active toggles, and add category rules.
class CategoryManagementScreen extends ConsumerWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(adminCategoriesProvider);
    final summary = ref.watch(analyticsSummaryProvider);

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Category Management',
            subtitle:
                'Configure civic categories, department routing, SLA target hours, and priority weights',
            actions: <Widget>[
              CityFixButton(
                label: 'Add Category Rule',
                size: CityFixButtonSize.small,
                icon: CityFixIcons.add,
                onPressed: () => _showCategoryDialog(context, ref),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1040
                  ? 3
                  : constraints.maxWidth >= 660
                  ? 2
                  : 1;
              const spacing = CityFixSpacing.md;
              final cardWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: rules.map((rule) {
                  final liveCount =
                      summary.categoryCounts[rule.baseCategory] ?? 0;

                  return SizedBox(
                    width: cardWidth,
                    child: CityFixCard(
                      padding: const EdgeInsets.all(CityFixSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: CityFixColors.tint(rule.color, 0.16),
                                  borderRadius: CityFixRadii.badgeRadius,
                                  border: Border.all(
                                    color: CityFixColors.borderTint(
                                      rule.color,
                                      0.35,
                                    ),
                                  ),
                                ),
                                child: Icon(
                                  rule.icon,
                                  size: 20,
                                  color: rule.color,
                                ),
                              ),
                              const SizedBox(width: CityFixSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      rule.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: CityFixTypography.titleMedium,
                                    ),
                                    Text(
                                      rule.departmentName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: CityFixTypography.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: rule.isActive,
                                activeThumbColor: CityFixColors.primaryAccent,
                                onChanged: (next) => ref
                                    .read(adminCategoriesProvider.notifier)
                                    .toggleActive(rule.id, next),
                              ),
                            ],
                          ),
                          const SizedBox(height: CityFixSpacing.sm),
                          Text(
                            rule.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.bodySmall,
                          ),
                          const SizedBox(height: CityFixSpacing.md),
                          const Divider(height: 1),
                          const SizedBox(height: CityFixSpacing.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              _MetricChip(
                                label: 'SLA Target',
                                value: '${rule.slaTargetHours}h',
                              ),
                              _MetricChip(
                                label: 'Weight',
                                value:
                                    '${rule.priorityWeight.toStringAsFixed(1)}x',
                              ),
                              _MetricChip(
                                label: 'Live Issues',
                                value: '$liveCount',
                              ),
                            ],
                          ),
                          const SizedBox(height: CityFixSpacing.sm),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CityFixButton(
                              label: 'Configure SLA & Weight',
                              size: CityFixButtonSize.small,
                              variant: CityFixButtonVariant.outlined,
                              onPressed: () => _showCategoryDialog(
                                context,
                                ref,
                                existing: rule,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showCategoryDialog(
    BuildContext context,
    WidgetRef ref, {
    AdminCategoryRule? existing,
  }) async {
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final deptCtrl = TextEditingController(
      text: existing?.departmentName ?? '',
    );
    final slaCtrl = TextEditingController(
      text: '${existing?.slaTargetHours ?? 24}',
    );
    var baseCategory = existing?.baseCategory ?? IssueCategory.others;
    var priorityWeight = existing?.priorityWeight ?? 3.0;
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: CityFixColors.cardBg,
              shape: const RoundedRectangleBorder(
                borderRadius: CityFixRadii.modalRadius,
                side: BorderSide(color: CityFixColors.border),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(CityFixSpacing.lg),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          existing == null
                              ? 'Add Civic Category Rule'
                              : 'Configure ${existing.label}',
                          style: CityFixTypography.headlineSmall,
                        ),
                        const SizedBox(height: CityFixSpacing.md),
                        CityFixTextField(
                          controller: labelCtrl,
                          label: 'Category Label',
                          hintText: 'e.g. Water Supply',
                          validator: (v) =>
                              (v ?? '').trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        CityFixTextField(
                          controller: deptCtrl,
                          label: 'Assigned Department',
                          hintText: 'e.g. Municipal Water Board',
                          validator: (v) =>
                              (v ?? '').trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        CityFixTextField(
                          controller: descCtrl,
                          label: 'Description',
                          hintText: 'Scope of civic faults handled...',
                          maxLines: 2,
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        if (existing == null) ...<Widget>[
                          Text(
                            'Base Category Group',
                            style: CityFixTypography.labelMedium.copyWith(
                              color: CityFixColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: CityFixSpacing.xs),
                          DropdownButtonFormField<IssueCategory>(
                            initialValue: baseCategory,
                            isExpanded: true,
                            dropdownColor: CityFixColors.cardBg,
                            items: IssueCategory.values
                                .map(
                                  (c) => DropdownMenuItem<IssueCategory>(
                                    value: c,
                                    child: Text(c.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() => baseCategory = value);
                              }
                            },
                          ),
                          const SizedBox(height: CityFixSpacing.sm),
                        ],
                        CityFixTextField(
                          controller: slaCtrl,
                          label: 'SLA Target Hours',
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (v) {
                            final parsed = int.tryParse((v ?? '').trim());
                            if (parsed == null || parsed <= 0) {
                              return 'Must be > 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text(
                              'Priority Weight',
                              style: CityFixTypography.labelMedium,
                            ),
                            Text(
                              '${priorityWeight.toStringAsFixed(1)}x',
                              style: CityFixTypography.numericLabel,
                            ),
                          ],
                        ),
                        Slider(
                          value: priorityWeight,
                          min: 1.0,
                          max: 5.0,
                          divisions: 8,
                          activeColor: CityFixColors.primaryAccent,
                          onChanged: (v) =>
                              setDialogState(() => priorityWeight = v),
                        ),
                        const SizedBox(height: CityFixSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            CityFixButton(
                              label: 'Cancel',
                              size: CityFixButtonSize.small,
                              variant: CityFixButtonVariant.outlined,
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(),
                            ),
                            const SizedBox(width: CityFixSpacing.xs),
                            CityFixButton(
                              label: 'Save Rule',
                              size: CityFixButtonSize.small,
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) return;
                                final cfg = CategoryConfig.forCategory(
                                  baseCategory,
                                );
                                final nextRule = AdminCategoryRule(
                                  id:
                                      existing?.id ??
                                      'cat_${DateTime.now().microsecondsSinceEpoch}',
                                  baseCategory: baseCategory,
                                  label: labelCtrl.text.trim(),
                                  description: descCtrl.text.trim().isEmpty
                                      ? cfg.description
                                      : descCtrl.text.trim(),
                                  departmentName: deptCtrl.text.trim(),
                                  slaTargetHours: int.parse(
                                    slaCtrl.text.trim(),
                                  ),
                                  priorityWeight: priorityWeight,
                                  icon: existing?.icon ?? cfg.icon,
                                  color: existing?.color ?? cfg.color,
                                  isActive: existing?.isActive ?? true,
                                );
                                await ref
                                    .read(adminCategoriesProvider.notifier)
                                    .saveCategory(nextRule);
                                if (dialogContext.mounted) {
                                  Navigator.of(dialogContext).pop();
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    labelCtrl.dispose();
    descCtrl.dispose();
    deptCtrl.dispose();
    slaCtrl.dispose();
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: CityFixTypography.labelSmall),
        Text(
          value,
          style: CityFixTypography.numericLabel.copyWith(fontSize: 13),
        ),
      ],
    );
  }
}
