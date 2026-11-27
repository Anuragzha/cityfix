import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';
import '../../shared/widgets/issue_assignment_dialog.dart';

/// Screen 8: Issue Assignment Interface (`/issues/:id/assign`) — dedicated
/// assignment route backed by the reusable [IssueAssignmentForm].
class IssueAssignmentScreen extends ConsumerWidget {
  const IssueAssignmentScreen({required this.issueId, super.key});

  final String issueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issue = ref.watch(issueByIdProvider(issueId));
    if (issue == null) {
      return Padding(
        padding: CityFixSpacing.pagePaddingDesktop,
        child: CityFixEmptyState(
          icon: CityFixIcons.issues,
          title: 'Issue Not Found',
          message: 'Cannot assign missing issue "$issueId".',
          actionLabel: 'Back to Issues',
          onActionTap: () => context.go('/issues'),
        ),
      );
    }

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Assign Civic Issue',
            subtitle:
                'Dispatch municipal department, field officer, and SLA target',
            leadingAction: IconButton(
              tooltip: 'Back to Issue Details',
              onPressed: () => context.go('/issues/${issue.id}'),
              icon: const Icon(CityFixIcons.back),
            ),
          ),
          const SizedBox(height: CityFixSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: CityFixCard(
              padding: const EdgeInsets.all(CityFixSpacing.lg),
              child: IssueAssignmentForm(
                issue: issue,
                onCancel: () => context.go('/issues/${issue.id}'),
                onAssigned: (updated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Assigned ${updated.id} to ${updated.assignedDepartmentId}',
                      ),
                    ),
                  );
                  context.go('/issues/${updated.id}');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
