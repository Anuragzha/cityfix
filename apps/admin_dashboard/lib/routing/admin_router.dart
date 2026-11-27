import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/admin_providers.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/analytics/reports_insights_screen.dart';
import '../features/authentication/admin_login_screen.dart';
import '../features/dashboard/dashboard_overview_screen.dart';
import '../features/intelligence/city_priority_intelligence_screen.dart';
import '../features/issues/category_management_screen.dart';
import '../features/issues/issue_assignment_screen.dart';
import '../features/issues/issue_details_screen.dart';
import '../features/issues/issue_management_screen.dart';
import '../features/issues/issue_status_screen.dart';
import '../features/maps/india_map_overview_screen.dart';
import '../features/maps/interactive_heatmap_screen.dart';
import '../features/maps/pincode_filters_screen.dart';
import '../features/maps/region_filters_screen.dart';
import '../features/settings/admin_profile_screen.dart';
import '../features/settings/notifications_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/users/user_details_screen.dart';
import '../features/users/user_management_screen.dart';
import '../shared/widgets/admin_shell.dart';

/// Optional initial location override for tests and deep-link startup checks.
final adminInitialRouteProvider = Provider<String>((ref) => '/dashboard');

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'adminRootNavigator',
);
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'adminShellNavigator',
);

class _AuthRefreshListenable extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// Declarative GoRouter covering all 19 Admin Dashboard screens and auth guards.
final adminRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _AuthRefreshListenable();
  ref.listen<AdminProfile?>(adminAuthProvider, (previous, next) {
    if ((previous == null) != (next == null)) {
      refreshListenable.notify();
    }
  });
  ref.onDispose(refreshListenable.dispose);

  final initialLocation = ref.watch(adminInitialRouteProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final admin = ref.read(adminAuthProvider);
      final path = state.uri.path;
      final isLoginRoute = path == '/login';

      if (admin == null) {
        if (isLoginRoute) return null;
        if (path == '/' || path.isEmpty) return '/login';
        final encodedFrom = Uri.encodeComponent(state.uri.toString());
        return '/login?from=$encodedFrom';
      }

      if (path == '/' || path.isEmpty) {
        return '/dashboard';
      }

      if (isLoginRoute) {
        final target = state.uri.queryParameters['from'];
        if (target != null &&
            target.isNotEmpty &&
            target.startsWith('/') &&
            target != '/login') {
          return target;
        }
        return '/dashboard';
      }

      return null;
    },
    errorBuilder: (context, state) {
      return Scaffold(
        backgroundColor: CityFixColors.primaryBg,
        body: Center(
          child: Padding(
            padding: CityFixSpacing.pagePaddingDesktop,
            child: CityFixEmptyState(
              icon: Icons.explore_off_rounded,
              title: 'Route Not Found',
              message:
                  'The path "${state.uri.path}" does not exist in CityFix Admin.',
              actionLabel: 'Return to Dashboard',
              onActionTap: () => context.go('/dashboard'),
            ),
          ),
        ),
      );
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) =>
            AdminLoginScreen(redirectTo: state.uri.queryParameters['from']),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AdminShell(child: child),
        routes: <RouteBase>[
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardOverviewScreen(),
          ),
          GoRoute(
            path: '/map',
            name: 'map',
            builder: (context, state) => const IndiaMapOverviewScreen(),
          ),
          GoRoute(
            path: '/intelligence',
            name: 'intelligence',
            builder: (context, state) => const CityPriorityIntelligenceScreen(),
          ),
          GoRoute(
            path: '/heatmap',
            name: 'heatmap',
            builder: (context, state) => const InteractiveHeatmapScreen(),
          ),
          GoRoute(
            path: '/issues',
            name: 'issues',
            builder: (context, state) => const IssueManagementScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: ':id',
                name: 'issueDetails',
                builder: (context, state) =>
                    IssueDetailsScreen(issueId: state.pathParameters['id']!),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'assign',
                    name: 'issueAssign',
                    builder: (context, state) => IssueAssignmentScreen(
                      issueId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'status',
                    name: 'issueStatus',
                    builder: (context, state) =>
                        IssueStatusScreen(issueId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/categories',
            name: 'categories',
            builder: (context, state) => const CategoryManagementScreen(),
          ),
          GoRoute(
            path: '/filters/region',
            name: 'regionFilters',
            builder: (context, state) => const RegionFiltersScreen(),
          ),
          GoRoute(
            path: '/filters/pincode',
            name: 'pincodeFilters',
            builder: (context, state) => const PinCodeFiltersScreen(),
          ),
          GoRoute(
            path: '/users',
            name: 'users',
            builder: (context, state) => const UserManagementScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: ':id',
                name: 'userDetails',
                builder: (context, state) =>
                    UserDetailsScreen(userId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: '/analytics',
            name: 'analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const ReportsInsightsScreen(),
          ),
          GoRoute(
            path: '/notifications',
            name: 'notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const AdminProfileScreen(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
