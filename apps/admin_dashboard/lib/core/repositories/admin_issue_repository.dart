import 'package:cityfix_design_system/cityfix_design_system.dart';

/// Firebase-ready repository contract for civic issues and audit timelines.
abstract interface class AdminIssueRepository {
  List<CivicIssue> get currentIssues;
  List<ActivityLogItem> get currentActivities;

  Stream<List<CivicIssue>> watchIssues();
  Stream<List<ActivityLogItem>> watchActivities();

  Future<CivicIssue?> getIssueById(String issueId);

  Future<CivicIssue> createIssue(CivicIssue issue);

  Future<CivicIssue> assignIssue({
    required String issueId,
    required String departmentId,
    String? staffId,
    int? targetSlaHours,
    String? note,
    required String actorName,
    required String actorRole,
  });

  Future<CivicIssue> updateIssueStatus({
    required String issueId,
    required IssueStatus nextStatus,
    String? note,
    required String actorName,
    required String actorRole,
  });

  Future<CivicIssue> addAdminNote({
    required String issueId,
    required String note,
    required String actorName,
    required String actorRole,
  });

  void dispose();
}
