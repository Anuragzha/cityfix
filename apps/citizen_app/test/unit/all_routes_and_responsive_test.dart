import 'package:citizen_app/app.dart';
import 'package:citizen_app/core/models/citizen_models.dart';
import 'package:citizen_app/core/providers/app_providers.dart';
import 'package:citizen_app/routing/app_router.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  final all37Paths = <String>[
    AppRoutes.splash,
    AppRoutes.welcome,
    AppRoutes.onboarding,
    AppRoutes.signIn,
    AppRoutes.signUp,
    AppRoutes.forgotPassword,
    AppRoutes.otp,
    AppRoutes.setupProfile,
    AppRoutes.setupPincode,
    AppRoutes.setupLocationConfirm,
    AppRoutes.setupLocationPermission,
    AppRoutes.home,
    AppRoutes.search,
    AppRoutes.categories,
    AppRoutes.nearbyIssues,
    AppRoutes.map,
    AppRoutes.mapFullscreen,
    AppRoutes.mapFilters,
    '/issues/CF-TEST-1',
    AppRoutes.report,
    AppRoutes.reportMedia,
    AppRoutes.reportCategory,
    AppRoutes.reportLocation,
    AppRoutes.reportConfirmation,
    AppRoutes.reports,
    AppRoutes.reportsPending,
    AppRoutes.reportsInProgress,
    AppRoutes.reportsResolved,
    '/reports/CF-TEST-1/timeline',
    AppRoutes.notifications,
    '/community/issues/CF-TEST-1',
    '/community/issues/CF-TEST-1/upvote',
    AppRoutes.profile,
    AppRoutes.profileEdit,
    AppRoutes.settings,
    AppRoutes.settingsHelp,
    AppRoutes.settingsAbout,
  ];

  test('Route table defines exactly 37 distinct navigable paths', () {
    expect(all37Paths.toSet().length, 37);
  });

  testWidgets('All 37 routes render cleanly without exceptions', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = createCitizenRouter(initialLocation: AppRoutes.welcome);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [splashAutoAdvanceDelayProvider.overrideWithValue(null)],
        child: CitizenApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    for (final path in all37Paths) {
      router.go(path);
      if (path == AppRoutes.splash) {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
      } else {
        await tester.pumpAndSettle();
      }
      expect(
        tester.takeException(),
        isNull,
        reason: 'Route $path threw a rendering exception',
      );
    }
  });

  testWidgets(
    'Key screens pass multi-width (320-430px) and 1.3x text-scale checks',
    (tester) async {
      const widths = <double>[320, 360, 375, 390, 412, 430];
      const keyRoutes = <String>[
        AppRoutes.welcome,
        AppRoutes.signIn,
        AppRoutes.setupPincode,
        AppRoutes.home,
        AppRoutes.map,
        AppRoutes.mapFilters,
        AppRoutes.report,
        AppRoutes.reports,
        '/issues/CF-101',
        AppRoutes.profile,
        AppRoutes.settings,
      ];

      final container = ProviderContainer(
        overrides: [splashAutoAdvanceDelayProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      // Seed one real session report through the repository for populated view coverage.
      await container
          .read(userProfileProvider.notifier)
          .saveProfile(
            CitizenProfile(
              uid: 'test-citizen-1',
              displayName: 'Kavya Nair',
              city: 'Bengaluru',
              state: 'Karnataka',
              pinCode: '560001',
              createdAt: DateTime(2026, 11, 25),
            ),
          );
      container
          .read(userLocationCoordinatesProvider.notifier)
          .setCoordinates(const LatLng(12.9716, 77.5946));
      await container
          .read(issuesProvider.notifier)
          .submitReportFromDraft(
            const ReportDraft(
              title: 'Stormwater drain cover loose near MG Road crossing',
              description:
                  'Drainage grate requires bolt replacement to prevent vehicle hazard.',
              category: IssueCategory.drainage,
              severity: IssueSeverity.high,
              location: IssueLocation(
                coordinates: LatLng(12.9716, 77.5946),
                ward: 'Ward 110',
                city: 'Bengaluru',
                state: 'Karnataka',
                pinCode: '560001',
              ),
            ),
          );

      for (final width in widths) {
        await tester.binding.setSurfaceSize(Size(width, 844));
        final router = createCitizenRouter(initialLocation: AppRoutes.home);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: CitizenApp(router: router),
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (final route in keyRoutes) {
          router.go(route);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow or exception on $route at width=$width (1.3x)',
          );
        }

        router.dispose();
      }

      await tester.binding.setSurfaceSize(null);
    },
  );
}
