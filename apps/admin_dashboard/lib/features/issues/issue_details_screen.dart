import 'dart:convert';
import 'dart:typed_data';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/issue_assignment_dialog.dart';
import '../../shared/widgets/issue_status_dialog.dart';

/// Screen 7: Issue Details (`/issues/:id`) — Full inspection view, mini India/
/// city map, lifecycle timeline, internal admin notes, assignment, and status.
class IssueDetailsScreen extends ConsumerStatefulWidget {
  const IssueDetailsScreen({required this.issueId, super.key});

  final String issueId;

  @override
  ConsumerState<IssueDetailsScreen> createState() => _IssueDetailsScreenState();
}

class _IssueDetailsScreenState extends ConsumerState<IssueDetailsScreen> {
  final TextEditingController _noteController = TextEditingController();
  late final CityFixMapController _mapController;
  bool _isPostingNote = false;

  static final DateFormat _dateFmt = DateFormat('MMM d, yyyy • h:mm a');

  @override
  void initState() {
    super.initState();
    final initialIssue = ref.read(issueByIdProvider(widget.issueId));
    _mapController = CityFixMapController(
      initialCenter:
          initialIssue?.location.coordinates ?? IndiaBounds.defaultCenter,
      initialZoom: initialIssue != null ? 10.5 : 1.0,
      initialLayers: const CityFixMapLayerConfig(
        showHeatmap: false,
        showMarkers: true,
        showClusters: false,
        showStateBoundaries: true,
        showCityLabels: true,
        showUserLocation: false,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant IssueDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issueId != widget.issueId) {
      final issue = ref.read(issueByIdProvider(widget.issueId));
      if (issue != null) {
        _mapController.focusOn(issue.location.coordinates, zoom: 10.5);
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Uint8List? _tryDecodeDataUri(String value) {
    if (!value.startsWith('data:image/')) return null;
    final commaIndex = value.indexOf(',');
    if (commaIndex < 0 || commaIndex + 1 >= value.length) return null;
    try {
      return base64Decode(value.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  void _showPhotoDialog(BuildContext context, Widget image) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: CityFixColors.cardBg,
        shape: const RoundedRectangleBorder(
          borderRadius: CityFixRadii.modalRadius,
          side: BorderSide(color: CityFixColors.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CityFixSpacing.md,
                  vertical: CityFixSpacing.xs,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text(
                      'Citizen Photo Evidence',
                      style: CityFixTypography.titleSmall,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.all(CityFixSpacing.md),
                  child: ClipRRect(
                    borderRadius: CityFixRadii.cardRadius,
                    child: image,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitNote(CivicIssue issue) async {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isPostingNote = true);
    try {
      await ref
          .read(adminIssuesProvider.notifier)
          .addNote(issueId: issue.id, note: text);
      _noteController.clear();
    } finally {
      if (mounted) setState(() => _isPostingNote = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final issue = ref.watch(issueByIdProvider(widget.issueId));
    if (issue == null) {
      return Padding(
        padding: CityFixSpacing.pagePaddingDesktop,
        child: CityFixEmptyState(
          icon: CityFixIcons.issues,
          title: 'Issue Not Found',
          message:
              'Record "${widget.issueId}" is not present in the active issue repository.',
          actionLabel: 'Back to Issues',
          onActionTap: () => context.go('/issues'),
        ),
      );
    }

    final reporter = ref.watch(userByIdProvider(issue.reporterId));

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: issue.title,
            subtitle:
                'Issue ${issue.id} • Reported ${_dateFmt.format(issue.createdAt)}',
            leadingAction: IconButton(
              tooltip: 'Back to Issues',
              onPressed: () => context.go('/issues'),
              icon: const Icon(CityFixIcons.back),
            ),
            actions: <Widget>[
              CityFixButton(
                label: 'Assign',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.secondary,
                icon: Icons.assignment_ind_rounded,
                onPressed: () => context.go('/issues/${issue.id}/assign'),
              ),
              CityFixButton(
                label: 'Update Status',
                size: CityFixButtonSize.small,
                icon: Icons.published_with_changes_rounded,
                onPressed: () => context.go('/issues/${issue.id}/status'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.sm),

          Wrap(
            spacing: CityFixSpacing.xs,
            runSpacing: CityFixSpacing.xs,
            children: <Widget>[
              CityFixPriorityBadge(severity: issue.severity),
              CityFixStatusBadge(status: issue.status),
              Chip(
                avatar: Icon(
                  CityFixIcons.forCategory(issue.category),
                  size: 16,
                  color: CityFixIcons.colorForCategory(issue.category),
                ),
                label: Text(issue.category.label),
              ),
              Chip(
                avatar: const Icon(CityFixIcons.upvote, size: 15),
                label: Text('${issue.upvoteCount} upvotes'),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 980;

              final leftColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CityFixCard(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const CityFixSectionHeader(
                          title: 'Issue Description & Evidence',
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        Text(
                          issue.description,
                          style: CityFixTypography.bodyLarge,
                        ),
                        const SizedBox(height: CityFixSpacing.md),
                        const Divider(height: 1),
                        const SizedBox(height: CityFixSpacing.md),
                        if (issue.attachmentUrls.isEmpty)
                          const CityFixEmptyState(
                            compact: true,
                            wrapInCard: false,
                            icon: CityFixIcons.camera,
                            title: 'No photo attachments',
                            message:
                                'Uploaded citizen evidence photos will render here when connected to Cloud Storage.',
                          )
                        else
                          Wrap(
                            spacing: CityFixSpacing.sm,
                            runSpacing: CityFixSpacing.sm,
                            children: issue.attachmentUrls.map((url) {
                              final inlineBytes = _tryDecodeDataUri(url);
                              if (inlineBytes != null) {
                                return InkWell(
                                  borderRadius: CityFixRadii.badgeRadius,
                                  onTap: () => _showPhotoDialog(
                                    context,
                                    Image.memory(
                                      inlineBytes,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: CityFixRadii.badgeRadius,
                                    child: Image.memory(
                                      inlineBytes,
                                      width: 140,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                );
                              }
                              if (url.startsWith('http://') ||
                                  url.startsWith('https://')) {
                                return InkWell(
                                  borderRadius: CityFixRadii.badgeRadius,
                                  onTap: () => _showPhotoDialog(
                                    context,
                                    Image.network(url, fit: BoxFit.contain),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: CityFixRadii.badgeRadius,
                                    child: Image.network(
                                      url,
                                      width: 140,
                                      height: 100,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) => Chip(
                                            avatar: const Icon(
                                              CityFixIcons.gallery,
                                              size: 16,
                                            ),
                                            label: Text(url),
                                          ),
                                    ),
                                  ),
                                );
                              }
                              return Chip(
                                avatar: const Icon(
                                  CityFixIcons.gallery,
                                  size: 16,
                                ),
                                label: Text(url),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: CityFixSpacing.md),

                  CityFixCard(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CityFixSectionHeader(
                          title: 'Geospatial Pinpoint',
                          subtitle: issue.location.formattedSummary,
                          leadingIcon: CityFixIcons.location,
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        CityFixMapView(
                          issues: <CivicIssue>[issue],
                          controller: _mapController,
                          height: 280,
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        Wrap(
                          spacing: CityFixSpacing.md,
                          runSpacing: CityFixSpacing.xs,
                          children: <Widget>[
                            Text(
                              'Coordinates: ${issue.location.coordinates.latitude.toStringAsFixed(4)}, ${issue.location.coordinates.longitude.toStringAsFixed(4)}',
                              style: CityFixTypography.numericBody,
                            ),
                            if (issue.location.pinCode != null)
                              Text(
                                'PIN: ${issue.location.pinCode}',
                                style: CityFixTypography.numericBody,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final rightColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CityFixCard(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const CityFixSectionHeader(
                          title: 'Operational Ownership',
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        _MetaRow(
                          label: 'Department',
                          value: issue.assignedDepartmentId ?? 'Unassigned',
                        ),
                        _MetaRow(
                          label: 'Officer / Team',
                          value: issue.assignedStaffId ?? 'Unassigned',
                        ),
                        _MetaRow(
                          label: 'Reporter',
                          value:
                              issue.reporterName ??
                              reporter?.displayName ??
                              issue.reporterId,
                        ),
                        if (issue.resolvedAt != null)
                          _MetaRow(
                            label: 'Resolved At',
                            value: _dateFmt.format(issue.resolvedAt!),
                          ),
                        const SizedBox(height: CityFixSpacing.sm),
                        Wrap(
                          spacing: CityFixSpacing.xs,
                          runSpacing: CityFixSpacing.xs,
                          children: <Widget>[
                            IntrinsicWidth(
                              child: CityFixButton(
                                label: 'Quick Assign',
                                size: CityFixButtonSize.small,
                                variant: CityFixButtonVariant.secondary,
                                onPressed: () =>
                                    IssueAssignmentDialog.show(context, issue),
                              ),
                            ),
                            IntrinsicWidth(
                              child: CityFixButton(
                                label: 'Quick Status',
                                size: CityFixButtonSize.small,
                                variant: CityFixButtonVariant.outlined,
                                onPressed: () =>
                                    IssueStatusDialog.show(context, issue),
                              ),
                            ),
                            if (reporter != null)
                              IntrinsicWidth(
                                child: CityFixButton(
                                  label: 'Reporter Profile',
                                  size: CityFixButtonSize.small,
                                  variant: CityFixButtonVariant.ghost,
                                  onPressed: () =>
                                      context.go('/users/${reporter.uid}'),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: CityFixSpacing.md),

                  CityFixCard(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const CityFixSectionHeader(
                          title: 'Audit Timeline & Admin Notes',
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        if (issue.timeline.isEmpty)
                          const CityFixEmptyState(
                            compact: true,
                            wrapInCard: false,
                            icon: Icons.timeline_rounded,
                            title: 'No timeline entries yet',
                            message:
                                'Assigning, changing status, or posting an internal note appends audited steps here.',
                          )
                        else
                          CityFixTimelineStepper(
                            steps: issue.timeline,
                            wrapInCard: false,
                          ),
                        const SizedBox(height: CityFixSpacing.md),
                        const Divider(height: 1),
                        const SizedBox(height: CityFixSpacing.md),
                        CityFixTextField(
                          controller: _noteController,
                          label: 'Append Internal Operational Note',
                          hintText:
                              'Add inspection findings or dispatch log...',
                          maxLines: 3,
                          minLines: 2,
                        ),
                        const SizedBox(height: CityFixSpacing.xs),
                        Align(
                          alignment: Alignment.centerRight,
                          child: CityFixButton(
                            label: 'Add Note',
                            size: CityFixButtonSize.small,
                            isLoading: _isPostingNote,
                            onPressed: () => _submitNote(issue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 12, child: leftColumn),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 10, child: rightColumn),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  leftColumn,
                  const SizedBox(height: CityFixSpacing.md),
                  rightColumn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(label, style: CityFixTypography.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CityFixTypography.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
