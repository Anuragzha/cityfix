import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/citizen_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 20: `/report` — Civic issue submission screen matching approved reference.
class ReportIssueScreen extends ConsumerStatefulWidget {
  const ReportIssueScreen({super.key, this.initialCategoryId});

  final String? initialCategoryId;

  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(reportDraftProvider);
    _titleController = TextEditingController(text: draft.title);
    _descriptionController = TextEditingController(text: draft.description);
    if (widget.initialCategoryId != null &&
        widget.initialCategoryId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(reportDraftProvider.notifier)
            .setCategory(IssueCategory.fromId(widget.initialCategoryId!));
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    final draft = ref.read(reportDraftProvider);
    if (!_formKey.currentState!.validate()) return;

    if (draft.category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an issue category before submitting.'),
        ),
      );
      return;
    }

    final profile = ref.read(userProfileProvider);
    final userCoords = ref.read(userLocationCoordinatesProvider);
    final hasLocation = draft.location != null || userCoords != null;
    if (!hasLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm an Indian location on the map before submitting.',
          ),
        ),
      );
      return;
    }

    final effectiveDraft = draft.location != null
        ? draft
        : draft.copyWith(
            location: IssueLocation(
              coordinates: userCoords!,
              city: profile?.city,
              state: profile?.state,
              pinCode: profile?.pinCode,
            ),
          );

    setState(() => _isSubmitting = true);
    try {
      final issue = await ref
          .read(issuesProvider.notifier)
          .submitReportFromDraft(effectiveDraft);
      if (!mounted) return;
      context.go('/report/confirmation?id=${issue.id}');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(reportDraftProvider);
    final profile = ref.watch(userProfileProvider);
    final draftNotifier = ref.read(reportDraftProvider.notifier);

    final locationDisplay =
        draft.location?.formattedSummary ??
        (profile?.city != null
            ? '${profile!.city}, ${profile.state ?? ''} (${profile.pinCode ?? ''})'
            : 'Confirm Indian location on map');

    return CitizenPageScaffold(
      title: 'Report Issue',
      bottomBar: CityFixButton(
        label: 'Submit Report',
        isExpanded: true,
        size: CityFixButtonSize.large,
        trailingIcon: Icons.arrow_forward_rounded,
        isLoading: _isSubmitting,
        onPressed: _submitReport,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Photo Evidence Selector Card
              _PhotoUploadPanel(
                mediaItems: draft.mediaItems,
                onTap: () => context.push('/report/media'),
              ),
              const SizedBox(height: CityFixSpacing.lg),

              // Issue Title
              CityFixTextField(
                controller: _titleController,
                label: 'Issue Title',
                hintText: 'Brief summary (e.g. Damaged road near junction)',
                textInputAction: TextInputAction.next,
                onChanged: draftNotifier.setTitle,
                maxLength: 150,
                validator: (value) {
                  final base = CitizenValidators.requiredField(
                    value,
                    'Issue title',
                  );
                  if (base != null) return base;
                  if (value!.trim().length < 3) {
                    return 'Issue title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: CityFixSpacing.md),

              // Issue Category 3x2 Grid
              CityFixSectionHeader(
                title: 'Issue Category',
                actionLabel: 'Select category',
                onActionTap: () => context.push('/report/category'),
              ),
              const SizedBox(height: CityFixSpacing.xs),
              _ReportCategoryGrid(
                selected: draft.category,
                onSelect: draftNotifier.setCategory,
              ),
              const SizedBox(height: CityFixSpacing.md),

              // Priority / Severity Selector
              const Text('Priority Level', style: CityFixTypography.titleSmall),
              const SizedBox(height: CityFixSpacing.xs),
              Wrap(
                spacing: CityFixSpacing.xs,
                runSpacing: CityFixSpacing.xs,
                children: IssueSeverity.values.map((severity) {
                  return CityFixFilterChip(
                    label: severity.label,
                    icon: CityFixIcons.forSeverity(severity),
                    isSelected: draft.severity == severity,
                    onTap: () => draftNotifier.setSeverity(severity),
                  );
                }).toList(),
              ),
              const SizedBox(height: CityFixSpacing.md),

              // Description Input
              CityFixTextField(
                controller: _descriptionController,
                label: 'Description',
                hintText: 'Describe the issue in detail...',
                minLines: 3,
                maxLines: 5,
                maxLength: 500,
                onChanged: draftNotifier.setDescription,
                validator: (value) {
                  final base = CitizenValidators.requiredField(
                    value,
                    'Description',
                  );
                  if (base != null) return base;
                  if (value!.trim().length < 5) {
                    return 'Description must be at least 5 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: CityFixSpacing.md),

              // Location Selector Row
              const Text('Location', style: CityFixTypography.titleSmall),
              const SizedBox(height: CityFixSpacing.xs),
              CityFixCard(
                variant: CityFixCardVariant.subtle,
                onTap: () => context.push('/report/location'),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: CityFixColors.tint(CityFixColors.primaryAccent),
                        borderRadius: CityFixRadii.badgeRadius,
                      ),
                      child: const Icon(
                        CityFixIcons.location,
                        size: 18,
                        color: CityFixColors.primaryAccent,
                      ),
                    ),
                    const SizedBox(width: CityFixSpacing.sm),
                    Expanded(
                      child: Text(
                        locationDisplay,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: CityFixTypography.bodyMedium.copyWith(
                          color: CityFixColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: CityFixSpacing.xs),
                    const Icon(
                      CityFixIcons.myLocation,
                      size: 20,
                      color: CityFixColors.primaryAccent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CityFixSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoUploadPanel extends StatelessWidget {
  const _PhotoUploadPanel({required this.mediaItems, required this.onTap});

  final List<PickedIssueMedia> mediaItems;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (mediaItems.isEmpty) {
      return CityFixCard(
        variant: CityFixCardVariant.subtle,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: CityFixSpacing.md,
          vertical: CityFixSpacing.xl,
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              CityFixIcons.camera,
              size: 36,
              color: CityFixColors.textSecondary,
            ),
            SizedBox(height: CityFixSpacing.xs),
            Text(
              'Tap to upload photo',
              textAlign: TextAlign.center,
              style: CityFixTypography.titleSmall,
            ),
            SizedBox(height: 2),
            Text(
              'or choose from gallery',
              textAlign: TextAlign.center,
              style: CityFixTypography.bodySmall,
            ),
          ],
        ),
      );
    }

    final first = mediaItems.first;
    return CityFixCard(
      onTap: onTap,
      padding: const EdgeInsets.all(CityFixSpacing.sm),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: CityFixRadii.badgeRadius,
            child: SizedBox(
              width: 68,
              height: 68,
              child: first.bytes != null
                  ? Image.memory(first.bytes!, fit: BoxFit.cover)
                  : Container(
                      color: CityFixColors.secondaryBg,
                      child: const Icon(
                        CityFixIcons.gallery,
                        color: CityFixColors.primaryAccent,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: CityFixSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${mediaItems.length} photo${mediaItems.length == 1 ? '' : 's'} attached',
                  style: CityFixTypography.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${first.name} • ${first.formattedSize}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CityFixTypography.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to manage photos',
                  style: CityFixTypography.labelSmall.copyWith(
                    color: CityFixColors.primaryAccent,
                  ),
                ),
              ],
            ),
          ),
          const Icon(CityFixIcons.chevronRight, color: CityFixColors.textMuted),
        ],
      ),
    );
  }
}

class _ReportCategoryGrid extends StatelessWidget {
  const _ReportCategoryGrid({required this.selected, required this.onSelect});

  final IssueCategory? selected;
  final ValueChanged<IssueCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    const configs = CategoryConfig.defaults;
    return Column(
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List<Widget>.generate(3, (index) {
              final cfg = configs[index];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < 2 ? CityFixSpacing.xs : 0,
                  ),
                  child: CityFixCategoryTile(
                    config: cfg,
                    isSelected: selected == cfg.category,
                    onTap: () => onSelect(cfg.category),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: CityFixSpacing.xs),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List<Widget>.generate(3, (index) {
              final cfg = configs[index + 3];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < 2 ? CityFixSpacing.xs : 0,
                  ),
                  child: CityFixCategoryTile(
                    config: cfg,
                    isSelected: selected == cfg.category,
                    onTap: () => onSelect(cfg.category),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
