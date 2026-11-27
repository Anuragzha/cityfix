import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/admin_report_models.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/global_filter_bar.dart';

/// Screen 16: Reports and Insights (`/reports`) — configurable report templates,
/// region/date/category parameter filters, and structured CSV/JSON export preview.
class ReportsInsightsScreen extends ConsumerStatefulWidget {
  const ReportsInsightsScreen({super.key});

  @override
  ConsumerState<ReportsInsightsScreen> createState() =>
      _ReportsInsightsScreenState();
}

class _ReportsInsightsScreenState extends ConsumerState<ReportsInsightsScreen> {
  AdminReportTemplate _selectedTemplate = AdminReportTemplate.executiveSummary;

  void _openExportPreview(AdminExportFormat initialFormat) {
    final filter = ref.read(adminFilterProvider);
    final issues = ref.read(filteredIssuesProvider);
    final summary = ref.read(analyticsSummaryProvider);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        var format = initialFormat;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final payload = AdminReportBuilder.buildExport(
              template: _selectedTemplate,
              format: format,
              filter: filter,
              issues: issues,
              summary: summary,
            );

            return Dialog(
              backgroundColor: CityFixColors.cardBg,
              shape: const RoundedRectangleBorder(
                borderRadius: CityFixRadii.modalRadius,
                side: BorderSide(color: CityFixColors.border),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 740,
                  maxHeight: 620,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(CityFixSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${_selectedTemplate.title} — Export Preview',
                                  style: CityFixTypography.headlineSmall,
                                ),
                                Text(
                                  'Scope: ${filter.scopeLabel} • ${issues.length} record(s)',
                                  style: CityFixTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            icon: const Icon(CityFixIcons.close, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: CityFixSpacing.sm),
                      Wrap(
                        spacing: CityFixSpacing.xs,
                        children: AdminExportFormat.values.map((fmt) {
                          return CityFixFilterChip(
                            label: fmt.label,
                            isSelected: format == fmt,
                            onTap: () => setDialogState(() => format = fmt),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: CityFixSpacing.sm),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(CityFixSpacing.md),
                          decoration: BoxDecoration(
                            color: CityFixColors.primaryBg,
                            borderRadius: CityFixRadii.inputRadius,
                            border: Border.all(color: CityFixColors.border),
                          ),
                          child: SingleChildScrollView(
                            child: SelectableText(
                              payload,
                              style: CityFixTypography.numericBody.copyWith(
                                fontFamily: 'monospace',
                                color: CityFixColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: CityFixSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          CityFixButton(
                            label: 'Close',
                            size: CityFixButtonSize.small,
                            variant: CityFixButtonVariant.outlined,
                            onPressed: () => Navigator.of(dialogContext).pop(),
                          ),
                          const SizedBox(width: CityFixSpacing.xs),
                          CityFixButton(
                            label: 'Copy ${format.label}',
                            size: CityFixButtonSize.small,
                            icon: Icons.copy_rounded,
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: payload),
                              );
                              if (!dialogContext.mounted) return;
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${format.label} export copied to clipboard.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final issues = ref.watch(filteredIssuesProvider);
    final summary = ref.watch(analyticsSummaryProvider);

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Reports & Insights',
            subtitle:
                'Configure regional parameters and preview structured CSV/JSON operational exports',
            scopeLabel: filter.scopeLabel,
            actions: <Widget>[
              CityFixButton(
                label: 'Preview CSV',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.secondary,
                icon: Icons.table_view_rounded,
                onPressed: () => _openExportPreview(AdminExportFormat.csv),
              ),
              CityFixButton(
                label: 'Preview JSON',
                size: CityFixButtonSize.small,
                icon: Icons.code_rounded,
                onPressed: () => _openExportPreview(AdminExportFormat.json),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.md),

          const GlobalFilterBar(showCategoryChips: true, showStatusChips: true),
          const SizedBox(height: CityFixSpacing.lg),

          // Report Templates
          const Text('Report Templates', style: CityFixTypography.titleMedium),
          const SizedBox(height: CityFixSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 960 ? 2 : 1;
              const spacing = CityFixSpacing.md;
              final cardWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: AdminReportTemplate.values.map((template) {
                  final selected = _selectedTemplate == template;
                  return SizedBox(
                    width: cardWidth,
                    child: CityFixCard(
                      onTap: () => setState(() => _selectedTemplate = template),
                      borderColor: selected
                          ? CityFixColors.primaryAccent
                          : CityFixColors.border,
                      backgroundColor: selected
                          ? CityFixColors.elevatedSurface
                          : CityFixColors.cardBg,
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: CityFixColors.tint(
                                CityFixColors.primaryAccent,
                                selected ? 0.22 : 0.12,
                              ),
                              borderRadius: CityFixRadii.badgeRadius,
                            ),
                            child: const Icon(
                              Icons.description_rounded,
                              color: CityFixColors.primaryAccent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: CityFixSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  template.title,
                                  style: CityFixTypography.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  template.description,
                                  style: CityFixTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            const Icon(
                              CityFixIcons.check,
                              color: CityFixColors.primaryAccent,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: CityFixSpacing.lg),

          // Live Preview Readout
          CityFixCard(
            padding: const EdgeInsets.all(CityFixSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CityFixSectionHeader(
                  title: 'Report Scope Readout',
                  subtitle:
                      'Template: ${_selectedTemplate.title} • Window: ${filter.dateRange.label}',
                ),
                const SizedBox(height: CityFixSpacing.md),
                Wrap(
                  spacing: CityFixSpacing.lg,
                  runSpacing: CityFixSpacing.sm,
                  children: <Widget>[
                    _ReadoutItem(
                      label: 'Matching Issues',
                      value: '${issues.length}',
                    ),
                    _ReadoutItem(
                      label: 'Pending',
                      value: '${summary.pendingCount}',
                    ),
                    _ReadoutItem(
                      label: 'In Progress',
                      value: '${summary.inProgressCount}',
                    ),
                    _ReadoutItem(
                      label: 'Resolved',
                      value: '${summary.resolvedCount}',
                    ),
                    _ReadoutItem(
                      label: 'Hotspots Included',
                      value: '${summary.hotspots.length}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadoutItem extends StatelessWidget {
  const _ReadoutItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: CityFixTypography.labelSmall),
        Text(value, style: CityFixTypography.kpiValueCompact),
      ],
    );
  }
}
