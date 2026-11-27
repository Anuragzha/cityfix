import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../firebase/admin_push_notification_service.dart';
import '../firebase/firebase_admin_auth_repository.dart';
import '../firebase/firebase_bootstrap.dart';
import '../firebase/firestore_admin_repositories.dart';
import '../firebase/web_browser_notifier.dart';
import '../models/admin_analytics_summary.dart';
import '../models/admin_category_rule.dart';
import '../models/admin_filter_state.dart';
import '../models/admin_settings_state.dart';
import '../models/admin_user_record.dart';
import '../repositories/admin_analytics_repository.dart';
import '../repositories/admin_auth_repository.dart';
import '../repositories/admin_category_repository.dart';
import '../repositories/admin_issue_repository.dart';
import '../repositories/admin_notification_repository.dart';
import '../repositories/admin_user_repository.dart';
import '../repositories/in_memory_admin_repositories.dart';

// ---------------------------------------------------------------------------
// Repository & Service Providers (overridable in Firebase & test environments)
// ---------------------------------------------------------------------------

final locationLookupServiceProvider = Provider<LocationLookupService>((ref) {
  return const OfflineIndiaPinLookupService();
});

final adminAuthRepoProvider = Provider<AdminAuthRepository>((ref) {
  if (isAdminFirebaseReady) {
    final repo = FirebaseAdminAuthRepository();
    ref.onDispose(repo.dispose);
    return repo;
  }
  final repo = InMemoryAdminAuthRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final adminIssueRepoProvider = Provider<AdminIssueRepository>((ref) {
  if (isAdminFirebaseReady) {
    final repo = FirestoreAdminIssueRepository();
    ref.onDispose(repo.dispose);
    return repo;
  }
  final repo = InMemoryAdminIssueRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final adminUserRepoProvider = Provider<AdminUserRepository>((ref) {
  if (isAdminFirebaseReady) {
    final repo = FirestoreAdminUserRepository();
    ref.onDispose(repo.dispose);
    return repo;
  }
  final repo = InMemoryAdminUserRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final adminCategoryRepoProvider = Provider<AdminCategoryRepository>((ref) {
  if (isAdminFirebaseReady) {
    final repo = FirestoreAdminCategoryRepository();
    ref.onDispose(repo.dispose);
    return repo;
  }
  final repo = InMemoryAdminCategoryRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final adminAnalyticsRepoProvider = Provider<AdminAnalyticsRepository>((ref) {
  return const LocalAdminAnalyticsRepository();
});

final adminNotificationRepoProvider = Provider<AdminNotificationRepository>((
  ref,
) {
  if (isAdminFirebaseReady) {
    final repo = FirestoreAdminNotificationRepository();
    ref.onDispose(repo.dispose);
    return repo;
  }
  final repo = InMemoryAdminNotificationRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final adminPushServiceProvider = Provider<AdminPushNotificationService>((ref) {
  final service = AdminPushNotificationService();
  ref.onDispose(service.dispose);
  return service;
});

// ---------------------------------------------------------------------------
// Auth & Profile State
// ---------------------------------------------------------------------------

class AdminAuthNotifier extends Notifier<AdminProfile?> {
  @override
  AdminProfile? build() {
    final repo = ref.watch(adminAuthRepoProvider);
    final sub = repo.watchAuthState().listen((admin) {
      state = admin;
    });
    ref.onDispose(sub.cancel);
    return repo.currentAdmin;
  }

  Future<AdminProfile> signIn({
    required String email,
    required String password,
    String? displayName,
    String role = 'Admin',
    String? municipalityName,
    String? departmentName,
  }) async {
    final repo = ref.read(adminAuthRepoProvider);
    final profile = await repo.signIn(
      email: email,
      password: password,
      displayName: displayName,
      role: role,
      municipalityName: municipalityName,
      departmentName: departmentName,
    );
    state = profile;
    if (isAdminFirebaseReady) {
      unawaited(ref.read(adminPushServiceProvider).enableAndSync());
    }
    return profile;
  }

  Future<void> signOut() async {
    await ref.read(adminAuthRepoProvider).signOut();
    state = null;
  }

  Future<void> updateProfile(AdminProfile profile) async {
    final updated = await ref
        .read(adminAuthRepoProvider)
        .updateProfile(profile);
    state = updated;
  }
}

final adminAuthProvider = NotifierProvider<AdminAuthNotifier, AdminProfile?>(
  AdminAuthNotifier.new,
);

// ---------------------------------------------------------------------------
// Global Filter State (synchronized across Dashboard, Map, Intelligence, Issues)
// ---------------------------------------------------------------------------

class AdminFilterNotifier extends Notifier<AdminFilterState> {
  @override
  AdminFilterState build() => AdminFilterState();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setDateRange(DateRangeFilter range) {
    state = state.copyWith(dateRange: range);
  }

  void setStateFilter(String? stateCode) {
    final normalized = stateCode?.trim().toUpperCase();
    if (normalized == null || normalized.isEmpty) {
      state = state.copyWith(
        clearSelectedStateCode: true,
        clearSelectedCityName: true,
      );
      return;
    }
    state = state.copyWith(
      selectedStateCode: normalized,
      clearSelectedCityName: true,
    );
  }

  void setCityFilter(IndiaCity? city) {
    if (city == null) {
      state = state.copyWith(clearSelectedCityName: true);
      return;
    }
    state = state.copyWith(
      selectedStateCode: city.stateCode,
      selectedCityName: city.name,
    );
  }

  void setCityName(String? cityName, {String? stateCode}) {
    final trimmed = cityName?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      state = state.copyWith(clearSelectedCityName: true);
      return;
    }
    state = state.copyWith(
      selectedCityName: trimmed,
      selectedStateCode: stateCode ?? state.selectedStateCode,
    );
  }

  void addPinTag(String pinOrPrefix) {
    final normalized = pinOrPrefix.trim();
    if (normalized.isEmpty) return;
    if (state.selectedPinCodes.contains(normalized)) return;
    state = state.copyWith(
      selectedPinCodes: <String>[...state.selectedPinCodes, normalized],
    );
  }

  void removePinTag(String pinOrPrefix) {
    state = state.copyWith(
      selectedPinCodes: state.selectedPinCodes
          .where((tag) => tag != pinOrPrefix)
          .toList(),
    );
  }

  void setPinTags(List<String> tags) {
    state = state.copyWith(selectedPinCodes: tags);
  }

  void toggleCategory(IssueCategory category) {
    final next = Set<IssueCategory>.from(state.selectedCategories);
    if (!next.add(category)) {
      next.remove(category);
    }
    state = state.copyWith(selectedCategories: next);
  }

  void toggleStatus(IssueStatus status) {
    final next = Set<IssueStatus>.from(state.selectedStatuses);
    if (!next.add(status)) {
      next.remove(status);
    }
    state = state.copyWith(selectedStatuses: next);
  }

  void toggleSeverity(IssueSeverity severity) {
    final next = Set<IssueSeverity>.from(state.selectedSeverities);
    if (!next.add(severity)) {
      next.remove(severity);
    }
    state = state.copyWith(selectedSeverities: next);
  }

  void setSeverities(Set<IssueSeverity> severities) {
    state = state.copyWith(selectedSeverities: severities);
  }

  void setLayerFlags({
    bool? showHeatmap,
    bool? showMarkers,
    bool? showClusters,
  }) {
    state = state.copyWith(
      showHeatmap: showHeatmap,
      showMarkers: showMarkers,
      showClusters: showClusters,
    );
  }

  void resetAll() {
    state = state.clearAll();
  }
}

final adminFilterProvider =
    NotifierProvider<AdminFilterNotifier, AdminFilterState>(
      AdminFilterNotifier.new,
    );

// ---------------------------------------------------------------------------
// Issues & Recent Activities
// ---------------------------------------------------------------------------

class AdminIssuesNotifier extends Notifier<List<CivicIssue>> {
  @override
  List<CivicIssue> build() {
    final repo = ref.watch(adminIssueRepoProvider);
    final sub = repo.watchIssues().listen((items) {
      state = items;
    });
    ref.onDispose(sub.cancel);
    return repo.currentIssues;
  }

  Future<CivicIssue> createIssue(CivicIssue issue) async {
    final repo = ref.read(adminIssueRepoProvider);
    final created = await repo.createIssue(issue);
    state = repo.currentIssues;
    ref.read(adminActivitiesProvider.notifier).refreshFromRepo();
    return created;
  }

  Future<CivicIssue> assignIssue({
    required String issueId,
    required String departmentId,
    String? staffId,
    int? targetSlaHours,
    String? note,
  }) async {
    final admin = ref.read(adminAuthProvider);
    final actorName = admin?.displayName ?? 'Admin Operator';
    final actorRole = admin?.role ?? 'Admin';
    final repo = ref.read(adminIssueRepoProvider);
    final updated = await repo.assignIssue(
      issueId: issueId,
      departmentId: departmentId,
      staffId: staffId,
      targetSlaHours: targetSlaHours,
      note: note,
      actorName: actorName,
      actorRole: actorRole,
    );
    state = repo.currentIssues;
    ref.read(adminActivitiesProvider.notifier).refreshFromRepo();
    unawaited(
      ref
          .read(adminNotificationsProvider.notifier)
          .pushNotification(
            AppNotification(
              id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
              title: 'Issue assigned to $departmentId',
              body: '${updated.title} (${updated.location.shortLabel})',
              type: AppNotificationType.assigned,
              createdAt: DateTime.now(),
              issueId: updated.id,
            ),
          ),
    );
    return updated;
  }

  Future<CivicIssue> updateIssueStatus({
    required String issueId,
    required IssueStatus nextStatus,
    String? note,
  }) async {
    final admin = ref.read(adminAuthProvider);
    final actorName = admin?.displayName ?? 'Admin Operator';
    final actorRole = admin?.role ?? 'Admin';
    final repo = ref.read(adminIssueRepoProvider);
    final updated = await repo.updateIssueStatus(
      issueId: issueId,
      nextStatus: nextStatus,
      note: note,
      actorName: actorName,
      actorRole: actorRole,
    );
    state = repo.currentIssues;
    ref.read(adminActivitiesProvider.notifier).refreshFromRepo();
    unawaited(
      ref
          .read(adminNotificationsProvider.notifier)
          .pushNotification(
            AppNotification(
              id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
              title: 'Status updated to ${nextStatus.label}',
              body: '${updated.title} (${updated.location.shortLabel})',
              type: AppNotificationType.statusChanged,
              createdAt: DateTime.now(),
              issueId: updated.id,
            ),
          ),
    );
    return updated;
  }

  Future<CivicIssue> addNote({
    required String issueId,
    required String note,
  }) async {
    final admin = ref.read(adminAuthProvider);
    final actorName = admin?.displayName ?? 'Admin Operator';
    final actorRole = admin?.role ?? 'Admin';
    final repo = ref.read(adminIssueRepoProvider);
    final updated = await repo.addAdminNote(
      issueId: issueId,
      note: note,
      actorName: actorName,
      actorRole: actorRole,
    );
    state = repo.currentIssues;
    ref.read(adminActivitiesProvider.notifier).refreshFromRepo();
    return updated;
  }
}

final adminIssuesProvider =
    NotifierProvider<AdminIssuesNotifier, List<CivicIssue>>(
      AdminIssuesNotifier.new,
    );

final filteredIssuesProvider = Provider<List<CivicIssue>>((ref) {
  final issues = ref.watch(adminIssuesProvider);
  final filter = ref.watch(adminFilterProvider);
  return filter.apply(issues);
});

final issueByIdProvider = Provider.family<CivicIssue?, String>((ref, issueId) {
  final issues = ref.watch(adminIssuesProvider);
  for (final issue in issues) {
    if (issue.id == issueId) return issue;
  }
  return null;
});

class AdminActivitiesNotifier extends Notifier<List<ActivityLogItem>> {
  @override
  List<ActivityLogItem> build() {
    final repo = ref.watch(adminIssueRepoProvider);
    final sub = repo.watchActivities().listen((items) {
      state = items;
    });
    ref.onDispose(sub.cancel);
    return repo.currentActivities;
  }

  void refreshFromRepo() {
    state = ref.read(adminIssueRepoProvider).currentActivities;
  }
}

final adminActivitiesProvider =
    NotifierProvider<AdminActivitiesNotifier, List<ActivityLogItem>>(
      AdminActivitiesNotifier.new,
    );

// ---------------------------------------------------------------------------
// Users & Categories
// ---------------------------------------------------------------------------

class AdminUsersNotifier extends Notifier<List<AdminUserRecord>> {
  @override
  List<AdminUserRecord> build() {
    final repo = ref.watch(adminUserRepoProvider);
    final sub = repo.watchUsers().listen((users) {
      state = users;
    });
    ref.onDispose(sub.cancel);
    return repo.currentUsers;
  }

  Future<void> updateUserStatus(String uid, AdminUserStatus status) async {
    final repo = ref.read(adminUserRepoProvider);
    await repo.updateUserStatus(uid: uid, status: status);
    state = repo.currentUsers;
  }

  Future<void> upsertUser(AdminUserRecord user) async {
    final repo = ref.read(adminUserRepoProvider);
    await repo.upsertUser(user);
    state = repo.currentUsers;
  }
}

final adminUsersProvider =
    NotifierProvider<AdminUsersNotifier, List<AdminUserRecord>>(
      AdminUsersNotifier.new,
    );

final userByIdProvider = Provider.family<AdminUserRecord?, String>((ref, uid) {
  final users = ref.watch(adminUsersProvider);
  for (final user in users) {
    if (user.uid == uid) return user;
  }
  return null;
});

final issuesForUserProvider = Provider.family<List<CivicIssue>, String>((
  ref,
  uid,
) {
  final issues = ref.watch(adminIssuesProvider);
  return issues.where((issue) => issue.reporterId == uid).toList();
});

class AdminCategoriesNotifier extends Notifier<List<AdminCategoryRule>> {
  @override
  List<AdminCategoryRule> build() {
    final repo = ref.watch(adminCategoryRepoProvider);
    final sub = repo.watchCategories().listen((rules) {
      state = rules;
    });
    ref.onDispose(sub.cancel);
    return repo.currentCategories;
  }

  Future<void> saveCategory(AdminCategoryRule rule) async {
    final repo = ref.read(adminCategoryRepoProvider);
    await repo.saveCategory(rule);
    state = repo.currentCategories;
  }

  Future<void> toggleActive(String categoryId, bool isActive) async {
    final repo = ref.read(adminCategoryRepoProvider);
    await repo.toggleCategoryActive(categoryId: categoryId, isActive: isActive);
    state = repo.currentCategories;
  }
}

final adminCategoriesProvider =
    NotifierProvider<AdminCategoriesNotifier, List<AdminCategoryRule>>(
      AdminCategoriesNotifier.new,
    );

// ---------------------------------------------------------------------------
// Notifications & Analytics
// ---------------------------------------------------------------------------

class AdminNotificationsNotifier extends Notifier<List<AppNotification>> {
  final Set<String> _seenIds = <String>{};
  bool _seeded = false;

  @override
  List<AppNotification> build() {
    final repo = ref.watch(adminNotificationRepoProvider);
    final initial = repo.currentNotifications;
    _seenIds
      ..clear()
      ..addAll(initial.map((n) => n.id));
    _seeded = true;

    final sub = repo.watchNotifications().listen((items) {
      if (_seeded) {
        for (final item in items) {
          if (!_seenIds.contains(item.id) && !item.isRead) {
            showWebBrowserNotification(title: item.title, body: item.body);
          }
        }
      }
      _seenIds.addAll(items.map((n) => n.id));
      state = items;
    });
    ref.onDispose(sub.cancel);
    return initial;
  }

  Future<void> pushNotification(AppNotification notification) async {
    final repo = ref.read(adminNotificationRepoProvider);
    await repo.pushNotification(notification);
    state = repo.currentNotifications;
  }

  Future<void> markAsRead(String id) async {
    final repo = ref.read(adminNotificationRepoProvider);
    await repo.markAsRead(id);
    state = repo.currentNotifications;
  }

  Future<void> markAllAsRead() async {
    final repo = ref.read(adminNotificationRepoProvider);
    await repo.markAllAsRead();
    state = repo.currentNotifications;
  }
}

final adminNotificationsProvider =
    NotifierProvider<AdminNotificationsNotifier, List<AppNotification>>(
      AdminNotificationsNotifier.new,
    );

final unreadNotificationCountProvider = Provider<int>((ref) {
  final items = ref.watch(adminNotificationsProvider);
  return items.where((item) => !item.isRead).length;
});

final analyticsSummaryProvider = Provider<AdminAnalyticsSummary>((ref) {
  final issues = ref.watch(filteredIssuesProvider);
  final categories = ref.watch(adminCategoriesProvider);
  final analyticsRepo = ref.watch(adminAnalyticsRepoProvider);
  return analyticsRepo.computeSummary(issues: issues, categories: categories);
});

// ---------------------------------------------------------------------------
// Shell, Settings & Heatmap Studio Controls
// ---------------------------------------------------------------------------

class AdminSettingsNotifier extends Notifier<AdminSettingsState> {
  @override
  AdminSettingsState build() => const AdminSettingsState();

  void update(AdminSettingsState next) {
    state = next;
  }

  void setCollapseSidebarByDefault(bool value) {
    state = state.copyWith(collapseSidebarByDefault: value);
    ref.read(sidebarCollapsedProvider.notifier).setCollapsed(value);
  }

  void setAutoFocusMapOnFilter(bool value) {
    state = state.copyWith(autoFocusMapOnFilter: value);
  }

  void setShowCityLabels(bool value) {
    state = state.copyWith(showCityLabels: value);
  }

  void setShowStateBoundaries(bool value) {
    state = state.copyWith(showStateBoundaries: value);
  }

  void setDefaultMapStyle(MapSurfaceStyle style) {
    state = state.copyWith(defaultMapStyle: style);
  }

  void setDefaultStateCode(String? stateCode) {
    if (stateCode == null || stateCode.isEmpty) {
      state = state.copyWith(clearDefaultStateCode: true);
      return;
    }
    state = state.copyWith(defaultStateCode: stateCode);
  }

  void setHeatmapDefaults({
    double? radius,
    double? intensity,
    HeatmapWeightMode? weightMode,
  }) {
    state = state.copyWith(
      defaultHeatmapRadius: radius,
      defaultHeatmapIntensity: intensity,
      defaultHeatmapWeightMode: weightMode,
    );
  }

  void setSlaDefaults({int? triageHours, int? escalationHours}) {
    state = state.copyWith(
      defaultTriageSlaHours: triageHours,
      escalationThresholdHours: escalationHours,
    );
  }
}

final adminSettingsProvider =
    NotifierProvider<AdminSettingsNotifier, AdminSettingsState>(
      AdminSettingsNotifier.new,
    );

class SidebarCollapsedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setCollapsed(bool value) => state = value;
}

final sidebarCollapsedProvider =
    NotifierProvider<SidebarCollapsedNotifier, bool>(
      SidebarCollapsedNotifier.new,
    );

class SelectedMapIssueIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? issueId) => state = issueId;
}

final selectedMapIssueIdProvider =
    NotifierProvider<SelectedMapIssueIdNotifier, String?>(
      SelectedMapIssueIdNotifier.new,
    );

/// Configuration state for the dedicated Interactive Heatmap Studio screen.
@immutable
class HeatmapStudioConfig {
  const HeatmapStudioConfig({
    this.radius = 46.0,
    this.intensity = 0.85,
    this.weightMode = HeatmapWeightMode.severity,
    this.showMarkers = true,
    this.showStateBoundaries = true,
  });

  final double radius;
  final double intensity;
  final HeatmapWeightMode weightMode;
  final bool showMarkers;
  final bool showStateBoundaries;

  HeatmapStudioConfig copyWith({
    double? radius,
    double? intensity,
    HeatmapWeightMode? weightMode,
    bool? showMarkers,
    bool? showStateBoundaries,
  }) {
    return HeatmapStudioConfig(
      radius: radius ?? this.radius,
      intensity: intensity ?? this.intensity,
      weightMode: weightMode ?? this.weightMode,
      showMarkers: showMarkers ?? this.showMarkers,
      showStateBoundaries: showStateBoundaries ?? this.showStateBoundaries,
    );
  }
}

class HeatmapStudioConfigNotifier extends Notifier<HeatmapStudioConfig> {
  @override
  HeatmapStudioConfig build() {
    final settings = ref.read(adminSettingsProvider);
    return HeatmapStudioConfig(
      radius: settings.defaultHeatmapRadius,
      intensity: settings.defaultHeatmapIntensity,
      weightMode: settings.defaultHeatmapWeightMode,
      showStateBoundaries: settings.showStateBoundaries,
    );
  }

  void setRadius(double value) => state = state.copyWith(radius: value);
  void setIntensity(double value) => state = state.copyWith(intensity: value);
  void setWeightMode(HeatmapWeightMode mode) =>
      state = state.copyWith(weightMode: mode);
  void setShowMarkers(bool value) => state = state.copyWith(showMarkers: value);
  void setShowStateBoundaries(bool value) =>
      state = state.copyWith(showStateBoundaries: value);
  void resetToDefaults() {
    final settings = ref.read(adminSettingsProvider);
    state = HeatmapStudioConfig(
      radius: settings.defaultHeatmapRadius,
      intensity: settings.defaultHeatmapIntensity,
      weightMode: settings.defaultHeatmapWeightMode,
      showStateBoundaries: settings.showStateBoundaries,
    );
  }
}

final heatmapStudioConfigProvider =
    NotifierProvider<HeatmapStudioConfigNotifier, HeatmapStudioConfig>(
      HeatmapStudioConfigNotifier.new,
    );

// ---------------------------------------------------------------------------
// Region Camera Target Helper
// ---------------------------------------------------------------------------

/// Computes the target India [LatLng] and zoom level for active region filters.
({LatLng center, double zoom}) resolveCameraTargetForFilter(
  AdminFilterState filter, {
  List<CivicIssue> filteredIssues = const <CivicIssue>[],
}) {
  if (filter.selectedPinCodes.isNotEmpty) {
    final firstPin = filter.selectedPinCodes.first;
    final resolved = const OfflineIndiaPinLookupService().resolvePinSync(
      firstPin,
    );
    if (resolved != null) {
      return (center: resolved.coordinates, zoom: 7.5);
    }
  }
  if (filter.selectedCityName != null &&
      filter.selectedCityName!.trim().isNotEmpty) {
    final matches = const OfflineIndiaPinLookupService().searchCitiesSync(
      filter.selectedCityName!,
      stateCode: filter.selectedStateCode,
    );
    if (matches.isNotEmpty) {
      return (center: matches.first.coordinates, zoom: 7.0);
    }
  }
  if (filter.selectedStateCode != null &&
      filter.selectedStateCode!.trim().isNotEmpty) {
    final state = OfflineIndiaPinLookupService.stateByCode(
      filter.selectedStateCode!,
    );
    if (state != null) {
      return (center: state.center, zoom: 4.5);
    }
  }
  if (filteredIssues.length == 1) {
    return (center: filteredIssues.first.location.coordinates, zoom: 7.0);
  }
  return (center: IndiaBounds.defaultCenter, zoom: 1.0);
}
