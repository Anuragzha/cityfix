import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';

import '../models/citizen_models.dart';

/// Firebase-ready repository contract for civic issues and community upvotes.
abstract interface class IssueRepository {
  List<CivicIssue> get currentIssues;

  Stream<List<CivicIssue>> watchIssues();

  CivicIssue? getIssueById(String issueId);

  Future<CivicIssue> createIssue({
    required String title,
    required String description,
    required IssueCategory category,
    required IssueSeverity severity,
    required IssueLocation location,
    required String reporterId,
    String? reporterName,
    List<String> attachmentUrls = const <String>[],
  });

  Future<CivicIssue?> toggleUpvote({
    required String issueId,
    required String userId,
  });

  List<IssueComment> getComments(String issueId);

  Future<IssueComment> addComment({
    required String issueId,
    required String authorId,
    required String authorName,
    required String message,
  });

  Future<void> clearSessionIssues();
}

/// Empty-by-default in-memory issue repository containing zero sample issues.
class InMemoryIssueRepository implements IssueRepository {
  InMemoryIssueRepository();

  final List<CivicIssue> _issues = <CivicIssue>[];
  final Map<String, List<IssueComment>> _comments =
      <String, List<IssueComment>>{};
  final StreamController<List<CivicIssue>> _controller =
      StreamController<List<CivicIssue>>.broadcast();
  int _sequence = 100;

  @override
  List<CivicIssue> get currentIssues => List<CivicIssue>.unmodifiable(_issues);

  @override
  Stream<List<CivicIssue>> watchIssues() => _controller.stream;

  @override
  CivicIssue? getIssueById(String issueId) {
    for (final issue in _issues) {
      if (issue.id == issueId) return issue;
    }
    return null;
  }

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(List<CivicIssue>.unmodifiable(_issues));
    }
  }

  @override
  Future<CivicIssue> createIssue({
    required String title,
    required String description,
    required IssueCategory category,
    required IssueSeverity severity,
    required IssueLocation location,
    required String reporterId,
    String? reporterName,
    List<String> attachmentUrls = const <String>[],
  }) async {
    final now = DateTime.now();
    final id = 'CF-${++_sequence}';
    final categoryConfig = CategoryConfig.forCategory(category);
    final issue = CivicIssue(
      id: id,
      title: title.trim(),
      description: description.trim(),
      category: category,
      status: IssueStatus.submitted,
      severity: severity,
      location: location,
      reporterId: reporterId,
      reporterName: reporterName,
      attachmentUrls: attachmentUrls,
      assignedDepartmentId: categoryConfig.departmentName,
      createdAt: now,
      updatedAt: now,
      upvoteCount: 0,
      isUpvotedByCurrentUser: false,
      timeline: <IssueTimelineStep>[
        IssueTimelineStep(
          id: '${id}_step_1',
          status: IssueStatus.submitted,
          title: 'Reported',
          note: 'Submitted for ${categoryConfig.departmentName} review.',
          timestamp: now,
          isCompleted: true,
          actorName: reporterName,
          actorRole: 'Citizen',
        ),
        const IssueTimelineStep(
          id: 'step_in_progress',
          status: IssueStatus.inProgress,
          title: 'In Progress',
          note: 'Awaiting municipal inspection and crew dispatch.',
          isCurrent: true,
        ),
        const IssueTimelineStep(
          id: 'step_resolved',
          status: IssueStatus.resolved,
          title: 'Resolved',
        ),
      ],
    );

    _issues.insert(0, issue);
    _emit();
    return issue;
  }

  @override
  Future<CivicIssue?> toggleUpvote({
    required String issueId,
    required String userId,
  }) async {
    final index = _issues.indexWhere((item) => item.id == issueId);
    if (index < 0) return null;

    final existing = _issues[index];
    final nextUpvoted = !existing.isUpvotedByCurrentUser;
    final nextCount = nextUpvoted
        ? existing.upvoteCount + 1
        : (existing.upvoteCount > 0 ? existing.upvoteCount - 1 : 0);

    final updated = existing.copyWith(
      isUpvotedByCurrentUser: nextUpvoted,
      upvoteCount: nextCount,
      updatedAt: DateTime.now(),
    );
    _issues[index] = updated;
    _emit();
    return updated;
  }

  @override
  List<IssueComment> getComments(String issueId) {
    return List<IssueComment>.unmodifiable(
      _comments[issueId] ?? const <IssueComment>[],
    );
  }

  @override
  Future<IssueComment> addComment({
    required String issueId,
    required String authorId,
    required String authorName,
    required String message,
  }) async {
    final comment = IssueComment(
      id: 'cmt_${DateTime.now().microsecondsSinceEpoch}',
      issueId: issueId,
      authorId: authorId,
      authorName: authorName.trim().isNotEmpty ? authorName.trim() : 'Citizen',
      message: message.trim(),
      createdAt: DateTime.now(),
    );
    final list = _comments.putIfAbsent(issueId, () => <IssueComment>[]);
    list.insert(0, comment);
    return comment;
  }

  @override
  Future<void> clearSessionIssues() async {
    _issues.clear();
    _comments.clear();
    _emit();
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
