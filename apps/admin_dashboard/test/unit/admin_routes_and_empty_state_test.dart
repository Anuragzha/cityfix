import 'package:admin_dashboard/app.dart';
import 'package:admin_dashboard/core/providers/admin_providers.dart';
import 'package:admin_dashboard/core/repositories/in_memory_admin_repositories.dart';
import 'package:admin_dashboard/features/settings/settings_screen.dart';
import 'package:admin_dashboard/routing/admin_router.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Unauthenticated redirect sends /dashboard to /login and authenticates cleanly',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminInitialRouteProvider.overrideWithValue('/dashboard'),
          ],
          child: const CityFixAdminApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Administrator Sign In'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey<String>('admin_login_email')),
          matching: find.byType(TextFormField),
        ),
        'ops@cityfix.example',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey<String>('admin_login_password')),
          matching: find.byType(TextFormField),
        ),
        'securePass123',
      );

      await tester.ensureVisible(find.text('Sign In to Command Center'));
      await tester.tap(find.text('Sign In to Command Center'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Overview of civic issues and resolutions'),
        findsOneWidget,
      );
      expect(find.text('0'), findsNWidgets(5)); // 4 KPIs + Donut 0
      expect(find.text('No recent activity'), findsOneWidget);
    },
  );

  testWidgets(
    'All 19 routes render cleanly in empty state with zero fabricated data',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final authRepo = InMemoryAdminAuthRepository(
        initialAdmin: const AdminProfile(
          uid: 'test_admin',
          displayName: 'Test Operator',
          role: 'Admin',
          email: 'operator@cityfix.example',
          municipalityName: 'All India Command',
        ),
      );
      addTearDown(authRepo.dispose);

      late WidgetRef capturedRef;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminAuthRepoProvider.overrideWithValue(authRepo),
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

      final router = capturedRef.read(adminRouterProvider);

      const routesToCheck = <(String route, String expectedText)>[
        ('/dashboard', 'Overview of civic issues and resolutions'),
        ('/map', 'India-Wide Map Overview'),
        ('/intelligence', 'City Priority Intelligence'),
        ('/heatmap', 'Interactive Issue Heatmap'),
        ('/issues', 'No civic issues reported yet'),
        ('/issues/missing-id', 'Issue Not Found'),
        ('/issues/missing-id/assign', 'Issue Not Found'),
        ('/issues/missing-id/status', 'Issue Not Found'),
        ('/categories', 'Category Management'),
        ('/filters/region', 'State & City Filters'),
        ('/filters/pincode', 'PIN Code Filters'),
        ('/users', 'No citizen or staff accounts yet'),
        ('/users/missing-user', 'User Not Found'),
        ('/analytics', 'No trend data recorded yet'),
        ('/reports', 'Reports & Insights'),
        ('/notifications', 'No notifications yet'),
        ('/profile', 'Admin Profile'),
        ('/settings', SettingsScreen.firebaseNotConnectedLabel),
      ];

      for (final item in routesToCheck) {
        router.go(item.$1);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Unexpected layout/runtime error on route ${item.$1}',
        );
        expect(
          find.textContaining(item.$2),
          findsAtLeastNWidgets(1),
          reason: 'Expected "${item.$2}" on route ${item.$1}',
        );
      }

      // Sign out verifies return to Screen 1 (/login)
      await authRepo.signOut();
      await tester.pumpAndSettle();
      expect(find.text('Administrator Sign In'), findsOneWidget);
    },
  );
}
