import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/admin_providers.dart';

/// Reusable assignment form + modal dialog used by `/issues/:id/assign` as well
/// as quick-assign actions on Issue Management, Map Overview, and Issue Details.
class IssueAssignmentForm extends ConsumerStatefulWidget {
  const IssueAssignmentForm({
    required this.issue,
    super.key,
    this.onAssigned,
    this.onCancel,
  });

  final CivicIssue issue;
  final ValueChanged<CivicIssue>? onAssigned;
  final VoidCallback? onCancel;

  @override
  ConsumerState<IssueAssignmentForm> createState() =>
      _IssueAssignmentFormState();
}

class _IssueAssignmentFormState extends ConsumerState<IssueAssignmentForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late String _selectedDepartment;
  late final TextEditingController _staffController;
  late final TextEditingController _slaController;
  late final TextEditingController _noteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final categories = ref.read(adminCategoriesProvider);
    final categoryRule = categories.firstWhere(
      (c) => c.baseCategory == widget.issue.category,
      orElse: () => categories.first,
    );
    _selectedDepartment =
        widget.issue.assignedDepartmentId ?? categoryRule.departmentName;
    _staffController = TextEditingController(
      text: widget.issue.assignedStaffId ?? '',
    );
    _slaController = TextEditingController(
      text: '${categoryRule.slaTargetHours}',
    );
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _staffController.dispose();
    _slaController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final slaHours = int.tryParse(_slaController.text.trim());
      final updated = await ref
          .read(adminIssuesProvider.notifier)
          .assignIssue(
            issueId: widget.issue.id,
            departmentId: _selectedDepartment,
            staffId: _staffController.text.trim().isEmpty
                ? null
                : _staffController.text.trim(),
            targetSlaHours: slaHours,
            note: _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
          );
      if (mounted) {
        widget.onAssigned?.call(updated);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(adminCategoriesProvider);
    final users = ref.watch(adminUsersProvider);
    final staffUsers = users.where((u) => u.role.isStaff).toList();
    final departments = <String>{
      for (final rule in categories) rule.departmentName,
      _selectedDepartment,
    }.toList();

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            widget.issue.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.titleMedium,
          ),
          const SizedBox(height: CityFixSpacing.xxs),
          Text(
            '${widget.issue.id} • ${widget.issue.location.formattedSummary}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.bodySmall,
          ),
          const SizedBox(height: CityFixSpacing.md),

          // Department selector
          Text(
            'Municipal Department',
            style: CityFixTypography.labelMedium.copyWith(
              color: CityFixColors.textSecondary,
            ),
          ),
          const SizedBox(height: CityFixSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _selectedDepartment,
            isExpanded: true,
            dropdownColor: CityFixColors.cardBg,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.apartment_rounded, size: 18),
            ),
            items: departments
                .map(
                  (dept) => DropdownMenuItem<String>(
                    value: dept,
                    child: Text(dept, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedDepartment = value);
            },
          ),
          const SizedBox(height: CityFixSpacing.md),

          // Staff dropdown if staff accounts exist + officer/team text field
          if (staffUsers.isNotEmpty) ...<Widget>[
            Text(
              'Select Onboarded Staff Member (Optional)',
              style: CityFixTypography.labelMedium.copyWith(
                color: CityFixColors.textSecondary,
              ),
            ),
            const SizedBox(height: CityFixSpacing.xs),
            DropdownButtonFormField<String?>(
              initialValue:
                  staffUsers.any((u) => u.displayName == _staffController.text)
                  ? _staffController.text
                  : null,
              isExpanded: true,
              dropdownColor: CityFixColors.cardBg,
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Choose from staff directory'),
                ),
                ...staffUsers.map(
                  (staff) => DropdownMenuItem<String?>(
                    value: staff.displayName,
                    child: Text('${staff.displayName} (${staff.role.label})'),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  _staffController.text = value;
                }
              },
            ),
            const SizedBox(height: CityFixSpacing.md),
          ],

          CityFixTextField(
            controller: _staffController,
            label: 'Officer / Field Team Identifier',
            hintText: 'Enter assigned officer name or crew ID',
            prefixIcon: Icons.engineering_rounded,
          ),
          const SizedBox(height: CityFixSpacing.md),

          CityFixTextField(
            controller: _slaController,
            label: 'Target SLA (Hours)',
            hintText: 'e.g. 24',
            prefixIcon: Icons.timer_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            validator: (value) {
              final parsed = int.tryParse((value ?? '').trim());
              if (parsed == null || parsed <= 0) {
                return 'Enter a valid SLA target in hours (> 0)';
              }
              return null;
            },
          ),
          const SizedBox(height: CityFixSpacing.md),

          CityFixTextField(
            controller: _noteController,
            label: 'Dispatch / Assignment Note',
            hintText: 'Operational instructions for the field unit...',
            maxLines: 3,
            minLines: 2,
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
                label: 'Confirm Assignment',
                icon: Icons.assignment_turned_in_rounded,
                size: CityFixButtonSize.small,
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modal dialog wrapper for quick issue assignment from tables and map drawers.
class IssueAssignmentDialog extends StatelessWidget {
  const IssueAssignmentDialog({required this.issue, super.key});

  final CivicIssue issue;

  static Future<CivicIssue?> show(BuildContext context, CivicIssue issue) {
    return showDialog<CivicIssue>(
      context: context,
      builder: (dialogContext) => IssueAssignmentDialog(issue: issue),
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
                    Icons.assignment_ind_rounded,
                    size: 20,
                    color: CityFixColors.primaryAccent,
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  const Expanded(
                    child: Text(
                      'Assign Civic Issue',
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
              IssueAssignmentForm(
                issue: issue,
                onCancel: () => Navigator.of(context).pop(),
                onAssigned: (updated) => Navigator.of(context).pop(updated),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
