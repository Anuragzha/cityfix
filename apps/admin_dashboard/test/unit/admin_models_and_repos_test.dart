import 'package:admin_dashboard/core/models/admin_analytics_summary.dart';
import 'package:admin_dashboard/core/models/admin_category_rule.dart';
import 'package:admin_dashboard/core/models/admin_filter_state.dart';
import 'package:admin_dashboard/core/models/admin_report_models.dart';
import 'package:admin_dashboard/core/models/admin_user_record.dart';
import 'package:admin_dashboard/core/repositories/in_memory_admin_repositories.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

List<CivicIssue> _buildSampleIssues() {
  final t1 = DateTime(2026, 11, 20, 9, 0);
  final t2 = DateTime(2026, 11, 22, 14, 30);
  final t3 = DateTime(2026, 11, 24, 18, 0);

  return <CivicIssue>[
    CivicIssue(
      id: 'ISS-DEL-1',
      title: 'Arterial road crater near Connaught Place',
      description: 'Deep asphalt crater affecting traffic lanes.',
      category: IssueCategory.roads,
      status: IssueStatus.submitted,
      severity: IssueSeverity.critical,
      location: const IssueLocation(
        coordinates: LatLng(28.6315, 77.2167),
        addressLabel: 'Outer Circle',
        ward: 'Zone 4',
        city: 'New Delhi',
        state: 'Delhi',
        pinCode: '110001',
      ),
      reporterId: 'u_1',
      reporterName: 'Citizen 1',
      upvoteCount: 42,
      createdAt: t1,
      updatedAt: t1,
    ),
    CivicIssue(
      id: 'ISS-BLR-2',
      title: 'Stormwater drain blockage on MG Road',
      description: 'Waterlogging after evening showers.',
      category: IssueCategory.drainage,
      status: IssueStatus.inProgress,
      severity: IssueSeverity.high,
      location: const IssueLocation(
        coordinates: LatLng(12.9756, 77.6066),
        addressLabel: 'MG Road',
        ward: 'Ward 111',
        city: 'Bengaluru',
        state: 'Karnataka',
        pinCode: '560001',
      ),
      reporterId: 'u_2',
      reporterName: 'Citizen 2',
      assignedDepartmentId: 'Stormwater & Sewerage',
      upvoteCount: 19,
      createdAt: t2,
      updatedAt: t2,
    ),
    CivicIssue(
      id: 'ISS-HP-3',
      title: 'Streetlight outage near industrial highway',
      description: 'Three lighting poles dark along junction.',
      category: IssueCategory.electricity,
      status: IssueStatus.resolved,
      severity: IssueSeverity.medium,
      location: const IssueLocation(
        coordinates: LatLng(30.9578, 76.7914),
        addressLabel: 'Sai Road',
        ward: 'Ward 5',
        city: 'Baddi',
        state: 'Himachal Pradesh',
        pinCode: '173205',
      ),
      reporterId: 'u_1',
      reporterName: 'Citizen 1',
      assignedDepartmentId: 'Municipal Lighting & Power',
      createdAt: t2,
      updatedAt: t3,
      resolvedAt: t3,
    ),
  ];
}

void main() {
  group('In-memory repositories start strictly empty by default', () {
    test(
      'auth, issues, activities, users, notifications start empty',
      () async {
        final authRepo = InMemoryAdminAuthRepository();
        final issueRepo = InMemoryAdminIssueRepository();
        final userRepo = InMemoryAdminUserRepository();
        final catRepo = InMemoryAdminCategoryRepository();
        final notifRepo = InMemoryAdminNotificationRepository();

        expect(authRepo.currentAdmin, isNull);
        expect(issueRepo.currentIssues, isEmpty);
        expect(issueRepo.currentActivities, isEmpty);
        expect(userRepo.currentUsers, isEmpty);
        expect(notifRepo.currentNotifications, isEmpty);
        expect(catRepo.currentCategories, hasLength(6));

        final emptySummary = const LocalAdminAnalyticsRepository()
            .computeSummary(
              issues: issueRepo.currentIssues,
              categories: catRepo.currentCategories,
            );
        expect(emptySummary.totalIssues, 0);
        expect(emptySummary.pendingCount, 0);
        expect(emptySummary.inProgressCount, 0);
        expect(emptySummary.resolvedCount, 0);
        expect(emptySummary.averageResolutionHours, 0);
        expect(emptySummary.hotspots, isEmpty);

        authRepo.dispose();
        issueRepo.dispose();
        userRepo.dispose();
        catRepo.dispose();
        notifRepo.dispose();
      },
    );
  });

  group('AdminFilterState & Analytics computations', () {
    test('filters cleanly by State code, City, multi-PIN tags, and query', () {
      final issues = _buildSampleIssues();

      final byStateCode = AdminFilterState(
        selectedStateCode: 'KA',
      ).apply(issues);
      expect(byStateCode.map((i) => i.id), <String>['ISS-BLR-2']);

      final byCity = AdminFilterState(selectedCityName: 'Baddi').apply(issues);
      expect(byCity.map((i) => i.id), <String>['ISS-HP-3']);

      final byMultiPin = AdminFilterState(
        selectedPinCodes: const <String>['110', '173205'],
      ).apply(issues);
      expect(byMultiPin.map((i) => i.id), <String>['ISS-DEL-1', 'ISS-HP-3']);

      final byQuery = AdminFilterState(searchQuery: 'crater').apply(issues);
      expect(byQuery.map((i) => i.id), <String>['ISS-DEL-1']);
    });

    test(
      'computes deterministic hotspots, distribution, and CSV/JSON exports',
      () {
        final issues = _buildSampleIssues();
        final rules = AdminCategoryRule.defaultRules;
        final summary = const LocalAdminAnalyticsRepository().computeSummary(
          issues: issues,
          categories: rules,
        );

        expect(summary.totalIssues, 3);
        expect(summary.pendingCount, 1);
        expect(summary.inProgressCount, 1);
        expect(summary.resolvedCount, 1);
        expect(summary.hotspots.first.pinCode, '110001');
        expect(summary.stateDistribution, hasLength(3));
        expect(summary.cityDistribution, hasLength(3));

        final csv = AdminReportBuilder.buildExport(
          template: AdminReportTemplate.executiveSummary,
          format: AdminExportFormat.csv,
          filter: AdminFilterState(),
          issues: issues,
          summary: summary,
          generatedAt: DateTime(2026, 11, 25, 12, 0),
        );
        expect(csv, contains('ISS-DEL-1'));
        expect(csv, contains('110001'));

        final jsonStr = AdminReportBuilder.buildExport(
          template: AdminReportTemplate.regionalHotspots,
          format: AdminExportFormat.json,
          filter: AdminFilterState(),
          issues: issues,
          summary: summary,
          generatedAt: DateTime(2026, 11, 25, 12, 0),
        );
        expect(jsonStr, contains('"totalIssues": 3'));
        expect(jsonStr, contains('"regional_hotspots"'));
      },
    );

    test('empty AdminAnalyticsSummary yields clean zeros and empty lists', () {
      final empty = AdminAnalyticsSummary.empty();
      expect(empty.totalIssues, 0);
      expect(empty.trendPoints, isEmpty);
      expect(empty.hotspots, isEmpty);
    });
  });

  group('Repository mutations & audit trail', () {
    test(
      'assignIssue, updateIssueStatus, addAdminNote update timeline & log',
      () async {
        final issues = _buildSampleIssues();
        final issueRepo = InMemoryAdminIssueRepository(initialIssues: issues);
        final userRepo = InMemoryAdminUserRepository(
          initialUsers: const <AdminUserRecord>[
            AdminUserRecord(
              uid: 'u_1',
              displayName: 'Citizen 1',
              role: AdminUserRole.citizen,
              city: 'New Delhi',
              state: 'Delhi',
              pinCode: '110001',
            ),
          ],
        );

        final assigned = await issueRepo.assignIssue(
          issueId: 'ISS-DEL-1',
          departmentId: 'Public Works & Roads',
          staffId: 'Crew North-1',
          targetSlaHours: 24,
          note: 'Dispatch priority unit',
          actorName: 'Ops Lead',
          actorRole: 'Admin',
        );
        expect(assigned.status, IssueStatus.triaged);
        expect(assigned.assignedDepartmentId, 'Public Works & Roads');
        expect(assigned.assignedStaffId, 'Crew North-1');
        expect(assigned.timeline, hasLength(1));
        expect(issueRepo.currentActivities, isNotEmpty);

        final updated = await issueRepo.updateIssueStatus(
          issueId: 'ISS-DEL-1',
          nextStatus: IssueStatus.resolved,
          note: 'Resurfaced lane',
          actorName: 'Ops Lead',
          actorRole: 'Admin',
        );
        expect(updated.status, IssueStatus.resolved);
        expect(updated.resolvedAt, isNotNull);
        expect(updated.timeline, hasLength(2));

        final noted = await issueRepo.addAdminNote(
          issueId: 'ISS-DEL-1',
          note: 'Post-repair inspection passed',
          actorName: 'Ops Lead',
          actorRole: 'Admin',
        );
        expect(noted.timeline, hasLength(3));

        final suspended = await userRepo.updateUserStatus(
          uid: 'u_1',
          status: AdminUserStatus.suspended,
        );
        expect(suspended.accountStatus, AdminUserStatus.suspended);

        issueRepo.dispose();
        userRepo.dispose();
      },
    );
  });
}
