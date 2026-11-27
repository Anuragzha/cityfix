import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/presentation/forgot_password_screen.dart';
import '../features/authentication/presentation/otp_verification_screen.dart';
import '../features/authentication/presentation/sign_in_screen.dart';
import '../features/authentication/presentation/sign_up_screen.dart';
import '../features/home/presentation/global_search_screen.dart';
import '../features/home/presentation/home_dashboard_screen.dart';
import '../features/home/presentation/issue_categories_screen.dart';
import '../features/issues/presentation/community_issue_details_screen.dart';
import '../features/issues/presentation/issue_details_screen.dart';
import '../features/issues/presentation/my_reports_screen.dart';
import '../features/issues/presentation/nearby_issues_screen.dart';
import '../features/issues/presentation/report_timeline_screen.dart';
import '../features/issues/presentation/upvote_issue_screen.dart';
import '../features/maps/presentation/city_map_screen.dart';
import '../features/maps/presentation/fullscreen_map_screen.dart';
import '../features/maps/presentation/map_filters_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/onboarding/presentation/location_confirm_screen.dart';
import '../features/onboarding/presentation/location_permission_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/pincode_entry_screen.dart';
import '../features/onboarding/presentation/profile_setup_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/reporting/presentation/category_selection_screen.dart';
import '../features/reporting/presentation/location_confirmation_screen.dart';
import '../features/reporting/presentation/media_selection_screen.dart';
import '../features/reporting/presentation/report_issue_screen.dart';
import '../features/reporting/presentation/submission_confirmation_screen.dart';
import '../features/settings/presentation/about_cityfix_screen.dart';
import '../features/settings/presentation/help_support_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../shared/widgets/citizen_shell.dart';

/// Canonical route paths covering all 37 Citizen App screens.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String onboarding = '/onboarding';
  static const String signIn = '/auth/sign-in';
  static const String signUp = '/auth/sign-up';
  static const String forgotPassword = '/auth/forgot-password';
  static const String otp = '/auth/otp';
  static const String setupProfile = '/setup/profile';
  static const String setupPincode = '/setup/pincode';
  static const String setupLocationConfirm = '/setup/location-confirm';
  static const String setupLocationPermission = '/setup/location-permission';

  static const String home = '/home';
  static const String search = '/search';
  static const String categories = '/categories';
  static const String nearbyIssues = '/issues/nearby';
  static const String map = '/map';
  static const String mapFullscreen = '/map/fullscreen';
  static const String mapFilters = '/map/filters';
  static const String issueDetails = '/issues/:id';
  static const String report = '/report';
  static const String reportMedia = '/report/media';
  static const String reportCategory = '/report/category';
  static const String reportLocation = '/report/location';
  static const String reportConfirmation = '/report/confirmation';

  static const String reports = '/reports';
  static const String reportsPending = '/reports/pending';
  static const String reportsInProgress = '/reports/in-progress';
  static const String reportsResolved = '/reports/resolved';
  static const String reportTimeline = '/reports/:id/timeline';
  static const String notifications = '/notifications';
  static const String communityIssueDetails = '/community/issues/:id';
  static const String communityIssueUpvote = '/community/issues/:id/upvote';
  static const String profile = '/profile';
  static const String profileEdit = '/profile/edit';
  static const String settings = '/settings';
  static const String settingsHelp = '/settings/help';
  static const String settingsAbout = '/settings/about';
}

/// Builds a [GoRouter] configured with all 37 routes for production or testing.
GoRouter createCitizenRouter({String initialLocation = AppRoutes.splash}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.lg),
          child: CityFixEmptyState(
            title: 'Page Not Found',
            message: 'No screen matches route "${state.uri.path}".',
            icon: CityFixIcons.error,
            actionLabel: 'Go to Home',
            onActionTap: () => context.go(AppRoutes.home),
          ),
        ),
      ),
    ),
    routes: <RouteBase>[
      // A. Onboarding & Authentication (Screens 1-11)
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) => const OtpVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.setupProfile,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.setupPincode,
        builder: (context, state) => const PinCodeEntryScreen(),
      ),
      GoRoute(
        path: AppRoutes.setupLocationConfirm,
        builder: (context, state) => const LocationConfirmScreen(),
      ),
      GoRoute(
        path: AppRoutes.setupLocationPermission,
        builder: (context, state) => const LocationPermissionScreen(),
      ),

      // Main 5-Slot Persistent Bottom Navigation Shell
      ShellRoute(
        builder: (context, state, child) =>
            CitizenMainShell(locationPath: state.uri.path, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.map,
            builder: (context, state) => const CityMapScreen(),
          ),
          GoRoute(
            path: AppRoutes.reports,
            builder: (context, state) =>
                const MyReportsScreen(initialTab: ReportFilterTab.all),
          ),
          GoRoute(
            path: AppRoutes.reportsPending,
            builder: (context, state) =>
                const MyReportsScreen(initialTab: ReportFilterTab.pending),
          ),
          GoRoute(
            path: AppRoutes.reportsInProgress,
            builder: (context, state) =>
                const MyReportsScreen(initialTab: ReportFilterTab.inProgress),
          ),
          GoRoute(
            path: AppRoutes.reportsResolved,
            builder: (context, state) =>
                const MyReportsScreen(initialTab: ReportFilterTab.resolved),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // B. Main Application Detail & Secondary Routes (static routes precede parameterized routes)
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => GlobalSearchScreen(
          initialCategoryId: state.uri.queryParameters['category'],
        ),
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (context, state) => const IssueCategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.nearbyIssues,
        builder: (context, state) => NearbyIssuesScreen(
          initialCategoryId: state.uri.queryParameters['category'],
        ),
      ),
      GoRoute(
        path: AppRoutes.mapFullscreen,
        builder: (context, state) => const FullScreenMapScreen(),
      ),
      GoRoute(
        path: AppRoutes.mapFilters,
        builder: (context, state) => const MapFiltersScreen(),
      ),
      GoRoute(
        path: AppRoutes.issueDetails,
        builder: (context, state) =>
            IssueDetailsScreen(issueId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.report,
        builder: (context, state) => ReportIssueScreen(
          initialCategoryId: state.uri.queryParameters['category'],
        ),
      ),
      GoRoute(
        path: AppRoutes.reportMedia,
        builder: (context, state) => const MediaSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportCategory,
        builder: (context, state) => const CategorySelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportLocation,
        builder: (context, state) => const LocationConfirmationScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportConfirmation,
        builder: (context, state) => SubmissionConfirmationScreen(
          issueId: state.uri.queryParameters['id'],
        ),
      ),

      // C. User Activity & Settings Detail Routes
      GoRoute(
        path: AppRoutes.reportTimeline,
        builder: (context, state) =>
            ReportTimelineScreen(issueId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.communityIssueDetails,
        builder: (context, state) => CommunityIssueDetailsScreen(
          issueId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.communityIssueUpvote,
        builder: (context, state) =>
            UpvoteIssueScreen(issueId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsHelp,
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsAbout,
        builder: (context, state) => const AboutCityFixScreen(),
      ),
    ],
  );
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final router = createCitizenRouter();
  ref.onDispose(router.dispose);
  return router;
});
