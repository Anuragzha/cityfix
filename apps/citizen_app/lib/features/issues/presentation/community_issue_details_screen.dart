import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/citizen_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';
import '../../../shared/widgets/issue_attachment_preview.dart';

/// Route 31: `/community/issues/:id` — Community corroboration & local updates view.
class CommunityIssueDetailsScreen extends ConsumerStatefulWidget {
  const CommunityIssueDetailsScreen({required this.issueId, super.key});

  final String issueId;

  @override
  ConsumerState<CommunityIssueDetailsScreen> createState() =>
      _CommunityIssueDetailsScreenState();
}

class _CommunityIssueDetailsScreenState
    extends ConsumerState<CommunityIssueDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  static final DateFormat _dateFormat = DateFormat('MMM d, h:mm a');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(issueCommentsProvider.notifier)
          .watchIssueComments(widget.issueId);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    await ref
        .read(issueCommentsProvider.notifier)
        .addComment(issueId: widget.issueId, message: text);
    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final issue = ref
        .watch(issuesProvider)
        .where((i) => i.id == widget.issueId)
        .firstOrNull;
    final comments =
        ref.watch(issueCommentsProvider)[widget.issueId] ??
        const <IssueComment>[];

    if (issue == null) {
      return CitizenPageScaffold(
        title: 'Community Issue',
        body: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.lg),
          child: CityFixEmptyState(
            title: 'Issue Not Found',
            message:
                'No community issue matching "${widget.issueId}" is available in this session.',
            icon: CityFixIcons.issues,
            actionLabel: 'Explore Issues',
            onActionTap: () => context.go('/issues/nearby'),
          ),
        ),
      );
    }

    return CitizenPageScaffold(
      title: 'Community Details',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            IssueAttachmentPreview(issue: issue, height: 170),
            const SizedBox(height: CityFixSpacing.md),
            Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: <Widget>[
                CityFixPriorityBadge(severity: issue.severity),
                CityFixStatusBadge(status: issue.status),
              ],
            ),
            const SizedBox(height: CityFixSpacing.sm),
            Text(issue.title, style: CityFixTypography.headlineSmall),
            const SizedBox(height: CityFixSpacing.xxs),
            Text(
              issue.location.formattedSummary,
              style: CityFixTypography.bodySmall,
            ),
            const SizedBox(height: CityFixSpacing.sm),
            Text(
              issue.description,
              style: CityFixTypography.bodyMedium.copyWith(
                color: CityFixColors.textPrimary,
              ),
            ),
            const SizedBox(height: CityFixSpacing.md),
            CityFixCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${issue.upvoteCount} Citizen Support${issue.upvoteCount == 1 ? '' : 's'}',
                          style: CityFixTypography.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Higher community support signals neighborhood urgency.',
                          style: CityFixTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  CityFixButton(
                    label: 'Upvote View',
                    size: CityFixButtonSize.small,
                    icon: CityFixIcons.upvote,
                    onPressed: () =>
                        context.push('/community/issues/${issue.id}/upvote'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text('Community Notes', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            Row(
              children: <Widget>[
                Expanded(
                  child: CityFixTextField(
                    controller: _commentController,
                    hintText: 'Add a verified field observation...',
                    textInputAction: TextInputAction.send,
                    onFieldSubmitted: (_) => _submitComment(),
                  ),
                ),
                const SizedBox(width: CityFixSpacing.xs),
                CityFixButton(
                  label: 'Post',
                  size: CityFixButtonSize.medium,
                  onPressed: _submitComment,
                ),
              ],
            ),
            const SizedBox(height: CityFixSpacing.md),
            if (comments.isEmpty)
              const CityFixEmptyState(
                title: 'No community notes yet',
                message:
                    'Add a local observation to help neighbors and inspection crews.',
                icon: CityFixIcons.issues,
                compact: true,
              )
            else
              Column(
                children: comments.map((comment) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: CityFixSpacing.xs),
                    child: CityFixCard(
                      variant: CityFixCardVariant.subtle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  comment.authorName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.labelMedium,
                                ),
                              ),
                              Text(
                                _dateFormat.format(comment.createdAt),
                                style: CityFixTypography.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: CityFixSpacing.xxs),
                          Text(
                            comment.message,
                            style: CityFixTypography.bodySmall.copyWith(
                              color: CityFixColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
