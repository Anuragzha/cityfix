import 'package:admin_dashboard/app.dart';
import 'package:admin_dashboard/core/models/admin_user_record.dart';
import 'package:admin_dashboard/core/providers/admin_providers.dart';
import 'package:admin_dashboard/core/repositories/in_memory_admin_repositories.dart';
import 'package:admin_dashboard/routing/admin_router.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

List<CivicIssue> _buildTestFixtureIssues() {
  final now = DateTime(2026, 11, 25, 10, 0);
  return <CivicIssue>[
    CivicIssue(
      id: 'FIX-001',
      title: 'Collapsed drain cover at Sector 14',
      description: 'Unsafe open drain cover on pedestrian walkway.',
      category: IssueCategory.safety,
      status: IssueStatus.submitted,
      severity: IssueSeverity.critical,
      location: const IssueLocation(
        coordinates: LatLng(28.4595, 77.0266),
        addressLabel: 'Sector 14 Market Road',
        ward: 'Ward 14',
        city: 'Gurugram',
        state: 'Haryana',
        pinCode: '122001',
      ),
      reporterId: 'usr_101',
      reporterName: 'Test Citizen Alpha',
      upvoteCount: 31,
      createdAt: now.subtract(const Duration(hours: 6)),
      updatedAt: now.subtract(const Duration(hours: 6)),
    ),
    CivicIssue(
      id: 'FIX-002',
      title: 'Road pothole cluster near Indiranagar',
      description: 'Multiple deep potholes slowing commuter traffic.',
      category: IssueCategory.roads,
      status: IssueStatus.inProgress,
      severity: IssueSeverity.high,
      location: const IssueLocation(
        coordinates: LatLng(12.9784, 77.6408),
        addressLabel: '100 Feet Road',
        ward: 'Ward 82',
        city: 'Bengaluru',
        state: 'Karnataka',
        pinCode: '560038',
      ),
      reporterId: 'usr_101',
      reporterName: 'Test Citizen Alpha',
      assignedDepartmentId: 'Public Works & Roads',
      assignedStaffId: 'Bengaluru East Unit',
      upvoteCount: 18,
      createdAt: now.subtract(const Duration(days: 2)),
      updatedAt: now.subtract(const Duration(hours: 4)),
    ),
    CivicIssue(
      id: 'FIX-003',
      title: 'Waste bin overflow near market square',
      description: 'Daily garbage collection delayed by two shifts.',
      category: IssueCategory.sanitation,
      status: IssueStatus.resolved,
      severity: IssueSeverity.medium,
      location: const IssueLocation(
        coordinates: LatLng(19.0760, 72.8777),
        addressLabel: 'Fort Precinct',
        ward: 'Ward A',
        city: 'Mumbai',
        state: 'Maharashtra',
        pinCode: '400001',
      ),
      reporterId: 'usr_102',
      reporterName: 'Test Citizen Beta',
      assignedDepartmentId: 'Solid Waste Management',
      upvoteCount: 9,
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(days: 2)),
      resolvedAt: now.subtract(const Duration(days: 2)),
    ),
  ];
}

List<AdminUserRecord> _buildTestUsers() {
  return <AdminUserRecord>[
    AdminUserRecord(
      uid: 'usr_101',
      displayName: 'Test Citizen Alpha',
      role: AdminUserRole.citizen,
      email: 'alpha@example.org',
      city: 'Gurugram',
      state: 'Haryana',
      pinCode: '122001',
      points: 180,
      reportsCount: 2,
      resolvedReportsCount: 0,
      createdAt: DateTime(2026, 11, 1),
    ),
    AdminUserRecord(
      uid: 'usr_staff_1',
      displayName: 'Field Dispatcher One',
      role: AdminUserRole.dispatcher,
      email: 'dispatch@cityfix.example',
      city: 'Bengaluru',
      state: 'Karnataka',
      pinCode: '560001',
      departmentName: 'Public Works & Roads',
      createdAt: DateTime(2026, 10, 15),
    ),
  ];
}

void main() {
  testWidgets(
    'Populated workflows: Dashboard KPIs, Intelligence >=58% map, Issue assign/status, Reports export',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final authRepo = InMemoryAdminAuthRepository(
        initialAdmin: const AdminProfile(
          uid: 'admin_1',
          displayName: 'Command Lead',
          role: 'Admin',
          email: 'lead@cityfix.example',
          municipalityName: 'All India Command',
        ),
      );
      final issueRepo = InMemoryAdminIssueRepository(
        initialIssues: _buildTestFixtureIssues(),
      );
      final userRepo = InMemoryAdminUserRepository(
        initialUsers: _buildTestUsers(),
      );
      final notifRepo = InMemoryAdminNotificationRepository();
      addTearDown(() {
        authRepo.dispose();
        issueRepo.dispose();
        userRepo.dispose();
        notifRepo.dispose();
      });

      late WidgetRef capturedRef;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminAuthRepoProvider.overrideWithValue(authRepo),
            adminIssueRepoProvider.overrideWithValue(issueRepo),
            adminUserRepoProvider.overrideWithValue(userRepo),
            adminNotificationRepoProvider.overrideWithValue(notifRepo),
            adminInitialRouteProvider.overrideWithValue('/dashboard'),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              capturedRef = ref;
              return const CityFixAdminApp();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Dashboard shows populated counts: 3 total, 1 pending, 1 in progress, 1 resolved
      expect(find.text('3'), findsAtLeastNWidgets(2));
      expect(find.text('1'), findsAtLeastNWidgets(3));

      final router = capturedRef.read(adminRouterProvider);

      // Verify Signature Screen: City Priority Intelligence map takes >= 55-60% width
      router.go('/intelligence');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final mapPaneBox = tester.renderObject<RenderBox>(
        find.byKey(const ValueKey<String>('intelligence_priority_map_pane')),
      );
      const rowContentWidth = 1440.0 - 244.0 - 48.0; // 1148px
      expect(
        mapPaneBox.size.width / rowContentWidth,
        greaterThanOrEqualTo(0.58),
      );
      expect(find.textContaining('Gurugram (122001)'), findsOneWidget);

      // Filter synchronization via State/PIN
      capturedRef.read(adminFilterProvider.notifier).setStateFilter('HR');
      await tester.pumpAndSettle();
      expect(capturedRef.read(filteredIssuesProvider), hasLength(1));

      capturedRef.read(adminFilterProvider.notifier).resetAll();
      await tester.pumpAndSettle();
      expect(capturedRef.read(filteredIssuesProvider), hasLength(3));

      // Issue assignment & status lifecycle through screen routes
      router.go('/issues/FIX-001');
      await tester.pumpAndSettle();
      expect(find.text('Collapsed drain cover at Sector 14'), findsOneWidget);

      router.go('/issues/FIX-001/assign');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Confirm Assignment'));
      await tester.tap(find.text('Confirm Assignment'));
      await tester.pumpAndSettle();
      expect(
        capturedRef.read(issueByIdProvider('FIX-001'))?.status,
        IssueStatus.triaged,
      );

      router.go('/issues/FIX-001/status');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resolved').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save Status'));
      await tester.tap(find.text('Save Status'));
      await tester.pumpAndSettle();
      expect(
        capturedRef.read(issueByIdProvider('FIX-001'))?.status,
        IssueStatus.resolved,
      );

      // User Details suspend flow
      router.go('/users/usr_101');
      await tester.pumpAndSettle();
      expect(find.text('Test Citizen Alpha'), findsAtLeastNWidgets(1));
      await tester.tap(find.text('Suspend Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Suspend'));
      await tester.pumpAndSettle();
      expect(
        capturedRef.read(userByIdProvider('usr_101'))?.accountStatus,
        AdminUserStatus.suspended,
      );

      // Reports CSV/JSON preview dialog
      router.go('/reports');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview CSV'));
      await tester.pumpAndSettle();
      expect(find.textContaining('issue_id,title,category'), findsOneWidget);
      expect(
        find.textContaining('Collapsed drain cover at Sector 14'),
        findsOneWidget,
      );
      await tester.tap(find.text('JSON'));
      await tester.pumpAndSettle();
      expect(find.textContaining('"totalIssues": 3'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Zero overflow across 1920x1080, 1440x900, 1366x768, 1280x720, and 1024x768 fallback',
    (WidgetTester tester) async {
      final authRepo = InMemoryAdminAuthRepository(
        initialAdmin: const AdminProfile(
          uid: 'admin_resp',
          displayName: 'Responsive Ops',
          role: 'Admin',
          email: 'ops@cityfix.example',
        ),
      );
      final issueRepo = InMemoryAdminIssueRepository(
        initialIssues: _buildTestFixtureIssues(),
      );
      addTearDown(() {
        authRepo.dispose();
        issueRepo.dispose();
      });

      const viewports = <Size>[
        Size(1920, 1080),
        Size(1440, 900),
        Size(1366, 768),
        Size(1280, 720),
        Size(1024, 768),
      ];

      const keyRoutes = <String>[
        '/dashboard',
        '/intelligence',
        '/map',
        '/heatmap',
        '/issues',
        '/analytics',
        '/settings',
      ];

      late WidgetRef capturedRef;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminAuthRepoProvider.overrideWithValue(authRepo),
            adminIssueRepoProvider.overrideWithValue(issueRepo),
            adminInitialRouteProvider.overrideWithValue('/dashboard'),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              capturedRef = ref;
              return const CityFixAdminApp();
            },
          ),
        ),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final router = capturedRef.read(adminRouterProvider);

      for (final size in viewports) {
        await tester.binding.setSurfaceSize(size);
        for (final route in keyRoutes) {
          final capturedErrors = <FlutterErrorDetails>[];
          final originalOnError = FlutterError.onError;
          FlutterError.onError = (details) {
            capturedErrors.add(details);
          };
          try {
            router.go(route);
            await tester.pumpAndSettle();
          } finally {
            FlutterError.onError = originalOnError;
          }
          expect(
            capturedErrors,
            isEmpty,
            reason:
                'Overflow/layout error at $size on $route: ${capturedErrors.map((e) => e.toString()).join('\n')}',
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'Exception at $size on $route',
          );
        }
      }
    },
  );
}
