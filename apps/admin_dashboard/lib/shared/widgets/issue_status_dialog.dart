import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers/admin_providers.dart';

/// Reusable status update form + timestamp preview shared by `/issues/:id/status`
/// and quick-status modal dialogs.
class IssueStatusForm extends ConsumerStatefulWidget {
  const IssueStatusForm({
    required this.issue,
    super.key,
    this.onUpdated,
    this.onCancel,
  });

  final CivicIssue issue;
  final ValueChanged<CivicIssue>? onUpdated;
  final VoidCallback? onCancel;

  @override
  ConsumerState<IssueStatusForm> createState() => _IssueStatusFormState();
}

class _IssueStatusFormState extends ConsumerState<IssueStatusForm> {
  late IssueStatus _selectedStatus;
  late final TextEditingController _noteController;
  bool _isSaving = false;

  static final DateFormat _previewFormat = DateFormat('MMM d, yyyy • h:mm a');

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.issue.status;
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSaving = true);
    try {
      final updated = await ref
          .read(adminIssuesProvider.notifier)
          .updateIssueStatus(
            issueId: widget.issue.id,
            nextStatus: _selectedStatus,
            note: _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
          );
      if (mounted) {
        widget.onUpdated?.call(updated);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nowPreview = _previewFormat.format(DateTime.now());
    final marksResolved =
        _selectedStatus == IssueStatus.resolved ||
        _selectedStatus == IssueStatus.closed;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.issue.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: CityFixTypography.titleMedium,
        ),
        const SizedBox(height: CityFixSpacing.xs),
        Wrap(
          spacing: CityFixSpacing.xs,
          runSpacing: CityFixSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            const Text('Current:', style: CityFixTypography.bodySmall),
            CityFixStatusBadge(status: widget.issue.status, compact: true),
            CityFixPriorityBadge(
              severity: widget.issue.severity,
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: CityFixSpacing.md),

        const Text(
          'Target Lifecycle Status',
          style: CityFixTypography.labelMedium,
        ),
        const SizedBox(height: CityFixSpacing.xs),
        Wrap(
          spacing: CityFixSpacing.xs,
          runSpacing: CityFixSpacing.xs,
          children: IssueStatus.values.map((status) {
            return CityFixFilterChip(
              label: status.label,
              icon: CityFixIcons.forStatus(status),
              isSelected: _selectedStatus == status,
              onTap: () => setState(() => _selectedStatus = status),
            );
          }).toList(),
        ),
        const SizedBox(height: CityFixSpacing.md),

        CityFixTextField(
          controller: _noteController,
          label: 'Resolution / Audit Note',
          hintText: 'Document field progress or verification remarks...',
          maxLines: 3,
          minLines: 2,
        ),
        const SizedBox(height: CityFixSpacing.md),

        // Timestamp preview
        CityFixCard(
          variant: CityFixCardVariant.subtle,
          padding: const EdgeInsets.all(CityFixSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: CityFixColors.primaryAccent,
                  ),
                  SizedBox(width: CityFixSpacing.xs),
                  Text(
                    'Audit Timestamp Preview',
                    style: CityFixTypography.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Transition logged at $nowPreview',
                style: CityFixTypography.bodySmall,
              ),
              if (marksResolved)
                Text(
                  'Sets resolvedAt timestamp upon confirmation.',
                  style: CityFixTypography.labelSmall.copyWith(
                    color: CityFixColors.success,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: CityFixSpacing.lg),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            if (widget.onCancel != null) ...<Widget>[
              CityFixButton(
                label: 'Cancel',
                variant: CityFixButtonVariant.outlined,
                size: CityFixButtonSize.small,
                onPressed: _isSaving ? null : widget.onCancel,
              ),
              const SizedBox(width: CityFixSpacing.xs),
            ],
            CityFixButton(
              label: 'Save Status',
              icon: CityFixIcons.check,
              size: CityFixButtonSize.small,
              isLoading: _isSaving,
              onPressed: _submit,
            ),
          ],
        ),
      ],
    );
  }
}

/// Modal dialog wrapper for updating civic issue status.
class IssueStatusDialog extends StatelessWidget {
  const IssueStatusDialog({required this.issue, super.key});

  final CivicIssue issue;

  static Future<CivicIssue?> show(BuildContext context, CivicIssue issue) {
    return showDialog<CivicIssue>(
      context: context,
      builder: (dialogContext) => IssueStatusDialog(issue: issue),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: CityFixColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: CityFixRadii.modalRadius,
        side: BorderSide(color: CityFixColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(CityFixSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.published_with_changes_rounded,
                    size: 20,
                    color: CityFixColors.primaryAccent,
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  const Expanded(
                    child: Text(
                      'Update Issue Status',
                      style: CityFixTypography.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(CityFixIcons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: CityFixSpacing.sm),
              const Divider(height: 1),
              const SizedBox(height: CityFixSpacing.md),
              IssueStatusForm(
                issue: issue,
                onCancel: () => Navigator.of(context).pop(),
                onUpdated: (updated) => Navigator.of(context).pop(updated),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
