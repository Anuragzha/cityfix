import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../firebase/firebase_auth_repository.dart';
import '../firebase/firebase_bootstrap.dart';
import '../firebase/firestore_issue_repository.dart';
import '../firebase/firestore_notification_repository.dart';
import '../firebase/firestore_user_repository.dart';
import '../firebase/push_notification_service.dart';
import '../firebase/web_browser_notifier.dart';
import '../models/citizen_models.dart';
import '../repositories/auth_repository.dart';
import '../repositories/issue_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/user_repository.dart';
import '../services/image_picker_service.dart';
import '../utils/distance_utils.dart';

/// Repository & service providers (live Firebase when initialized, in-memory in tests).
final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((ref) {
      if (isCitizenFirebaseReady) {
        final repo = FirebaseAuthRepository();
        ref.onDispose(repo.dispose);
        return repo;
      }
      final repo = InMemoryAuthRepository();
      ref.onDispose(repo.dispose);
      return repo;
    });

final Provider<UserRepository> userRepositoryProvider =
    Provider<UserRepository>((ref) {
      if (isCitizenFirebaseReady) {
        final repo = FirestoreUserRepository();
        ref.onDispose(repo.dispose);
        return repo;
      }
      final repo = InMemoryUserRepository();
      ref.onDispose(repo.dispose);
      return repo;
    });

final Provider<IssueRepository> issueRepositoryProvider =
    Provider<IssueRepository>((ref) {
      if (isCitizenFirebaseReady) {
        final repo = FirestoreIssueRepository();
        ref.onDispose(repo.dispose);
        return repo;
      }
      final repo = InMemoryIssueRepository();
      ref.onDispose(repo.dispose);
      return repo;
    });

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) {
      if (isCitizenFirebaseReady) {
        final repo = FirestoreNotificationRepository();
        ref.onDispose(repo.dispose);
        return repo;
      }
      final repo = InMemoryNotificationRepository();
      ref.onDispose(repo.dispose);
      return repo;
    });

final Provider<CitizenPushNotificationService> citizenPushServiceProvider =
    Provider<CitizenPushNotificationService>((ref) {
      final service = CitizenPushNotificationService();
      ref.onDispose(service.dispose);
      return service;
    });

final Provider<LocationLookupService> locationLookupServiceProvider =
    Provider<LocationLookupService>(
      (ref) => const OfflineIndiaPinLookupService(),
    );

final Provider<ImagePickerService> imagePickerServiceProvider =
    Provider<ImagePickerService>((ref) => DeviceImagePickerService());

/// Optional delay before the splash screen transitions onward (`null` disables auto-advance).
final Provider<Duration?> splashAutoAdvanceDelayProvider = Provider<Duration?>(
  (ref) => const Duration(milliseconds: 1400),
);

/// Controls authentication & onboarding flags cleanly.
class AuthController extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    final repo = ref.watch(authRepositoryProvider);
    final sub = repo.watchSession().listen((session) {
      state = session;
    });
    ref.onDispose(sub.cancel);
    return repo.currentSession;
  }

  Future<AuthSessionState> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final session = await repo.signInWithEmail(
      email: email,
      password: password,
    );
    state = session;

    // Fetch existing Firestore profile first if backed by Firestore.
    final userRepo = ref.read(userRepositoryProvider);
    if (userRepo is FirestoreUserRepository && session.uid != null) {
      final fetched = await userRepo.fetchProfile(session.uid!);
      if (fetched != null) {
        ref.read(userProfileProvider.notifier).syncLoadedProfile(fetched);
      }
    }

    // Initialize an honest minimal profile if none exists yet.
    if (userRepo.currentProfile == null && session.uid != null) {
      final localPart = email.trim().split('@').first;
      final derivedName = localPart.isNotEmpty
          ? localPart[0].toUpperCase() + localPart.substring(1)
          : 'Citizen';
      await ref
          .read(userProfileProvider.notifier)
          .saveProfile(
            CitizenProfile(
              uid: session.uid!,
              displayName: session.pendingDisplayName ?? derivedName,
              email: email.trim(),
              createdAt: DateTime.now(),
            ),
          );
    }
    if (session.isAuthenticated &&
        isCitizenFirebaseReady &&
        ref.read(settingsProvider).notificationsEnabled) {
      unawaited(ref.read(citizenPushServiceProvider).enableAndSync());
    }
    return session;
  }

  Future<AuthSessionState> requestPhoneOtp({
    required String phoneNumber,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final session = await repo.requestPhoneOtp(phoneNumber: phoneNumber);
    state = session;
    return session;
  }

  Future<AuthSessionState> signUp({
    required String displayName,
    String? email,
    String? phoneNumber,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final session = await repo.signUp(
      displayName: displayName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );
    state = session;

    await ref
        .read(userProfileProvider.notifier)
        .saveProfile(
          CitizenProfile(
            uid: session.uid ?? 'citizen_session',
            displayName: displayName.trim(),
            email: session.email,
            phoneNumber: session.phoneNumber,
            createdAt: DateTime.now(),
          ),
        );
    if (session.isAuthenticated &&
        isCitizenFirebaseReady &&
        ref.read(settingsProvider).notificationsEnabled) {
      unawaited(ref.read(citizenPushServiceProvider).enableAndSync());
    }
    return session;
  }

  Future<AuthSessionState> verifyOtp({required String code}) async {
    final repo = ref.read(authRepositoryProvider);
    final session = await repo.verifyOtp(code: code);
    state = session;

    final userRepo = ref.read(userRepositoryProvider);
    if (userRepo.currentProfile == null && session.uid != null) {
      final fallbackName =
          (session.pendingDisplayName?.trim().isNotEmpty ?? false)
          ? session.pendingDisplayName!.trim()
          : 'Citizen';
      await ref
          .read(userProfileProvider.notifier)
          .saveProfile(
            CitizenProfile(
              uid: session.uid!,
              displayName: fallbackName,
              email: session.email,
              phoneNumber: session.phoneNumber,
              createdAt: DateTime.now(),
            ),
          );
    }
    if (session.isAuthenticated &&
        isCitizenFirebaseReady &&
        ref.read(settingsProvider).notificationsEnabled) {
      unawaited(ref.read(citizenPushServiceProvider).enableAndSync());
    }
    return session;
  }

  Future<void> sendPasswordReset({required String email}) async {
    await ref.read(authRepositoryProvider).sendPasswordReset(email: email);
  }

  Future<void> setLocationPermission({required bool granted}) async {
    await ref
        .read(authRepositoryProvider)
        .updateLocationPermission(granted: granted);
    state = ref.read(authRepositoryProvider).currentSession;
    ref
        .read(settingsProvider.notifier)
        .setLocationServicesEnabled(enabled: granted);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    await ref.read(userProfileProvider.notifier).clearProfile();
    ref.read(pendingPinResolutionProvider.notifier).clear();
    ref.read(userLocationCoordinatesProvider.notifier).setCoordinates(null);
    state = const AuthSessionState();
  }
}

final NotifierProvider<AuthController, AuthSessionState>
authControllerProvider = NotifierProvider<AuthController, AuthSessionState>(
  AuthController.new,
);

/// Manages the active citizen profile (`null` initially until onboarding/sign-up).
class UserProfileNotifier extends Notifier<CitizenProfile?> {
  @override
  CitizenProfile? build() {
    final repo = ref.watch(userRepositoryProvider);
    final sub = repo.watchProfile().listen(syncLoadedProfile);
    ref.onDispose(sub.cancel);
    final initial = repo.currentProfile;
    if (initial != null) {
      Future<void>.microtask(() => _syncCoordinatesFromPin(initial.pinCode));
    }
    return initial;
  }

  void syncLoadedProfile(CitizenProfile? profile) {
    state = profile;
    _syncCoordinatesFromPin(profile?.pinCode);
  }

  Future<void> _syncCoordinatesFromPin(String? pinCode) async {
    if (pinCode == null || pinCode.trim().isEmpty) return;
    if (ref.read(userLocationCoordinatesProvider) != null) return;
    final resolved = await ref
        .read(locationLookupServiceProvider)
        .lookupPinCode(pinCode);
    if (resolved != null) {
      ref
          .read(userLocationCoordinatesProvider.notifier)
          .setCoordinates(resolved.coordinates);
    }
  }

  Future<CitizenProfile> saveProfile(CitizenProfile profile) async {
    final saved = await ref.read(userRepositoryProvider).saveProfile(profile);
    state = saved;
    return saved;
  }

  Future<CitizenProfile> upsertBasicDetails({
    required String displayName,
    String? email,
    String? phoneNumber,
  }) async {
    final session = ref.read(authControllerProvider);
    final existing = state;
    final uid =
        existing?.uid ??
        session.uid ??
        'citizen_${DateTime.now().microsecondsSinceEpoch}';

    final next = CitizenProfile(
      uid: uid,
      displayName: displayName.trim(),
      email: (email != null && email.trim().isNotEmpty)
          ? email.trim()
          : existing?.email,
      phoneNumber: (phoneNumber != null && phoneNumber.trim().isNotEmpty)
          ? phoneNumber.trim()
          : existing?.phoneNumber,
      avatarUrl: existing?.avatarUrl,
      city: existing?.city,
      state: existing?.state,
      pinCode: existing?.pinCode,
      points: existing?.points ?? 0,
      reportsCount: existing?.reportsCount ?? 0,
      resolvedReportsCount: existing?.resolvedReportsCount ?? 0,
      badgeTitle: existing?.badgeTitle,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
    return saveProfile(next);
  }

  Future<CitizenProfile?> applyPinResolution(
    PinCodeResolution resolution,
  ) async {
    final existing = state;
    final session = ref.read(authControllerProvider);
    final profile =
        existing ??
        CitizenProfile(
          uid:
              session.uid ?? 'citizen_${DateTime.now().microsecondsSinceEpoch}',
          displayName: session.pendingDisplayName?.trim().isNotEmpty == true
              ? session.pendingDisplayName!.trim()
              : 'Citizen',
          email: session.email,
          phoneNumber: session.phoneNumber,
          createdAt: DateTime.now(),
        );

    final updated = profile.copyWith(
      city: resolution.city,
      state: resolution.state.name,
      pinCode: resolution.pinCode,
    );
    await saveProfile(updated);
    ref
        .read(userLocationCoordinatesProvider.notifier)
        .setCoordinates(resolution.coordinates);
    return updated;
  }

  Future<void> recordReportSubmitted() async {
    final updated = await ref
        .read(userRepositoryProvider)
        .incrementReportCount(pointsEarned: 10);
    if (updated != null) {
      state = updated;
    }
  }

  Future<void> clearProfile() async {
    await ref.read(userRepositoryProvider).clearProfile();
    state = null;
  }
}

final NotifierProvider<UserProfileNotifier, CitizenProfile?>
userProfileProvider = NotifierProvider<UserProfileNotifier, CitizenProfile?>(
  UserProfileNotifier.new,
);

/// Holds confirmed India coordinates for centering maps and calculating distances.
class UserLocationCoordinatesNotifier extends Notifier<LatLng?> {
  @override
  LatLng? build() => null;

  void setCoordinates(LatLng? coords) {
    state = coords != null ? IndiaBounds.clamp(coords) : null;
  }
}

final NotifierProvider<UserLocationCoordinatesNotifier, LatLng?>
userLocationCoordinatesProvider =
    NotifierProvider<UserLocationCoordinatesNotifier, LatLng?>(
      UserLocationCoordinatesNotifier.new,
    );

/// Holds the pending PIN resolution between `/setup/pincode` and `/setup/location-confirm`.
class PendingPinResolutionNotifier extends Notifier<PinCodeResolution?> {
  @override
  PinCodeResolution? build() => null;

  void setResolution(PinCodeResolution? resolution) {
    state = resolution;
  }

  void clear() {
    state = null;
  }
}

final NotifierProvider<PendingPinResolutionNotifier, PinCodeResolution?>
pendingPinResolutionProvider =
    NotifierProvider<PendingPinResolutionNotifier, PinCodeResolution?>(
      PendingPinResolutionNotifier.new,
    );

/// Session issue list (`[]` initially — zero fake complaints).
class IssuesNotifier extends Notifier<List<CivicIssue>> {
  @override
  List<CivicIssue> build() {
    final repo = ref.watch(issueRepositoryProvider);
    final sub = repo.watchIssues().listen((items) {
      state = items;
    });
    ref.onDispose(sub.cancel);
    return repo.currentIssues;
  }

  Future<CivicIssue> submitReportFromDraft(ReportDraft draft) async {
    final profile = ref.read(userProfileProvider);
    final auth = ref.read(authControllerProvider);
    final reporterId = profile?.uid ?? auth.uid ?? 'citizen_guest';
    final reporterName = profile?.displayName ?? auth.pendingDisplayName;
    final category = draft.category ?? IssueCategory.others;

    final resolvedLocation =
        draft.location ??
        IssueLocation(
          coordinates:
              ref.read(userLocationCoordinatesProvider) ??
              IndiaBounds.defaultCenter,
          city: profile?.city,
          state: profile?.state,
          pinCode: profile?.pinCode,
        );

    final repo = ref.read(issueRepositoryProvider);
    late final CivicIssue issue;
    if (repo is FirestoreIssueRepository) {
      final generatedId = repo.generateIssueId();
      final attachmentUrls = draft.mediaItems.isEmpty
          ? const <String>[]
          : await repo.uploadMediaAttachments(
              issueId: generatedId,
              mediaItems: draft.mediaItems,
            );
      issue = await repo.createIssue(
        title: draft.title,
        description: draft.description,
        category: category,
        severity: draft.severity,
        location: resolvedLocation,
        reporterId: reporterId,
        reporterName: reporterName,
        attachmentUrls: attachmentUrls,
        preGeneratedIssueId: generatedId,
      );
    } else {
      final mediaIds = draft.mediaItems.map((m) => m.id).toList();
      issue = await repo.createIssue(
        title: draft.title,
        description: draft.description,
        category: category,
        severity: draft.severity,
        location: resolvedLocation,
        reporterId: reporterId,
        reporterName: reporterName,
        attachmentUrls: mediaIds,
      );
    }
    state = repo.currentIssues;

    await ref.read(userProfileProvider.notifier).recordReportSubmitted();
    await ref
        .read(notificationsProvider.notifier)
        .recordIssueSubmitted(issue: issue);
    if (isCitizenFirebaseReady) {
      unawaited(_dispatchAdminNewIssueAlert(issue: issue));
    }
    ref.read(reportDraftProvider.notifier).reset();
    return issue;
  }

  Future<void> _dispatchAdminNewIssueAlert({required CivicIssue issue}) async {
    try {
      final id = 'notif_adm_${DateTime.now().microsecondsSinceEpoch}';
      await FirebaseFirestore.instance.collection('notifications').doc(id).set(<
        String,
        dynamic
      >{
        'notificationId': id,
        'recipientUid': 'admin_broadcast',
        'audience': 'admin',
        'title': 'New Issue (${issue.id}): ${issue.title}',
        'body':
            '${issue.category.label} • ${issue.location.shortLabel} (${issue.severity.label})',
        'type': AppNotificationType.system.key,
        'issueId': issue.id,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Future<CivicIssue?> toggleUpvote(String issueId) async {
    final profile = ref.read(userProfileProvider);
    final auth = ref.read(authControllerProvider);
    final userId = profile?.uid ?? auth.uid ?? 'citizen_guest';

    final updated = await ref
        .read(issueRepositoryProvider)
        .toggleUpvote(issueId: issueId, userId: userId);
    state = ref.read(issueRepositoryProvider).currentIssues;
    return updated;
  }

  Future<void> clearAll() async {
    await ref.read(issueRepositoryProvider).clearSessionIssues();
    state = const <CivicIssue>[];
  }
}

final NotifierProvider<IssuesNotifier, List<CivicIssue>> issuesProvider =
    NotifierProvider<IssuesNotifier, List<CivicIssue>>(IssuesNotifier.new);

/// Manages citizen comments per issue in local session or Firestore stream state.
class IssueCommentsNotifier extends Notifier<Map<String, List<IssueComment>>> {
  final Map<String, StreamSubscription<List<IssueComment>>> _subs =
      <String, StreamSubscription<List<IssueComment>>>{};

  @override
  Map<String, List<IssueComment>> build() {
    ref.onDispose(() {
      for (final sub in _subs.values) {
        unawaited(sub.cancel());
      }
      _subs.clear();
    });
    return const <String, List<IssueComment>>{};
  }

  /// Subscribes to live Firestore comments for [issueId] when Firebase is active.
  void watchIssueComments(String issueId) {
    if (_subs.containsKey(issueId)) return;
    final repo = ref.read(issueRepositoryProvider);
    if (repo is FirestoreIssueRepository) {
      _subs[issueId] = repo.watchComments(issueId).listen((comments) {
        state = <String, List<IssueComment>>{...state, issueId: comments};
      });
    }
  }

  Future<void> addComment({
    required String issueId,
    required String message,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    final profile = ref.read(userProfileProvider);
    final auth = ref.read(authControllerProvider);
    final authorId = profile?.uid ?? auth.uid ?? 'citizen_guest';
    final authorName = profile?.displayName ?? 'Citizen';

    await ref
        .read(issueRepositoryProvider)
        .addComment(
          issueId: issueId,
          authorId: authorId,
          authorName: authorName,
          message: trimmed,
        );
    final updatedList = ref.read(issueRepositoryProvider).getComments(issueId);
    state = <String, List<IssueComment>>{...state, issueId: updatedList};
  }

  void clearAll() {
    for (final sub in _subs.values) {
      unawaited(sub.cancel());
    }
    _subs.clear();
    state = const <String, List<IssueComment>>{};
  }
}

final NotifierProvider<IssueCommentsNotifier, Map<String, List<IssueComment>>>
issueCommentsProvider =
    NotifierProvider<IssueCommentsNotifier, Map<String, List<IssueComment>>>(
      IssueCommentsNotifier.new,
    );

/// Global messenger key used to surface foreground issue update banners
/// anywhere in the Citizen App.
final GlobalKey<ScaffoldMessengerState> citizenScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Global navigator/router navigation callback wired by [CitizenApp].
void Function(String route)? citizenNotificationNavigator;

/// Session notifications (`[]` initially — zero fake alerts).
class NotificationsNotifier extends Notifier<List<AppNotification>> {
  final Set<String> _seenIds = <String>{};
  bool _receivedInitialStream = false;

  @override
  List<AppNotification> build() {
    final repo = ref.watch(notificationRepositoryProvider);
    final initial = repo.currentNotifications;
    _seenIds
      ..clear()
      ..addAll(initial.map((n) => n.id));
    _receivedInitialStream = false;

    final sub = repo.watchNotifications().listen((items) {
      final now = DateTime.now();
      final isFirstLoad = !_receivedInitialStream;
      _receivedInitialStream = true;

      if (ref.read(settingsProvider).notificationsEnabled) {
        for (final item in items) {
          final isNew = !_seenIds.contains(item.id);
          final isRecent = now.difference(item.createdAt).inMinutes.abs() <= 15;
          if (isNew && !item.isRead && (!isFirstLoad || isRecent)) {
            _dispatchAlert(item);
          }
        }
      }
      _seenIds.addAll(items.map((n) => n.id));
      state = items;
    });
    ref.onDispose(sub.cancel);
    return initial;
  }

  void _dispatchAlert(AppNotification item) {
    showWebBrowserNotification(
      title: item.title,
      body: item.body,
      tag: item.id,
      issueId: item.issueId,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final messenger = citizenScaffoldMessengerKey.currentState;
      if (messenger == null) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.titleSmall.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.bodySmall.copyWith(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
            ],
          ),
          action: item.issueId != null && citizenNotificationNavigator != null
              ? SnackBarAction(
                  label: 'View',
                  textColor: const Color(0xFFFBBF24),
                  onPressed: () {
                    citizenNotificationNavigator?.call(
                      '/issues/${item.issueId}',
                    );
                  },
                )
              : null,
        ),
      );
    });
  }

  Future<void> recordIssueSubmitted({required CivicIssue issue}) async {
    if (!ref.read(settingsProvider).notificationsEnabled) {
      return;
    }
    final notification = AppNotification(
      id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
      title: 'Report Submitted (${issue.id})',
      body:
          '${issue.title} has been logged for ${issue.assignedDepartmentId ?? issue.category.departmentHint}.',
      type: AppNotificationType.statusChanged,
      createdAt: DateTime.now(),
      issueId: issue.id,
      isRead: false,
    );
    // Avoid popping a duplicate in-app snackbar for the citizen's own immediate submission.
    _seenIds.add(notification.id);
    await ref
        .read(notificationRepositoryProvider)
        .addNotification(notification);
    state = ref.read(notificationRepositoryProvider).currentNotifications;
  }

  Future<void> markAsRead(String notificationId) async {
    await ref.read(notificationRepositoryProvider).markAsRead(notificationId);
    state = ref.read(notificationRepositoryProvider).currentNotifications;
  }

  Future<void> markAllAsRead() async {
    await ref.read(notificationRepositoryProvider).markAllAsRead();
    state = ref.read(notificationRepositoryProvider).currentNotifications;
  }

  Future<void> clearAll() async {
    await ref.read(notificationRepositoryProvider).clearNotifications();
    state = const <AppNotification>[];
  }
}

final NotifierProvider<NotificationsNotifier, List<AppNotification>>
notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

/// Active filter criteria for the City Map and Full-Screen Map screens.
class MapFilterNotifier extends Notifier<MapFilterState> {
  @override
  MapFilterState build() => MapFilterState();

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

  void setSingleStatusFilter(IssueStatus? status) {
    if (status == null) {
      state = state.copyWith(selectedStatuses: const <IssueStatus>{});
    } else {
      state = state.copyWith(selectedStatuses: <IssueStatus>{status});
    }
  }

  void toggleSeverity(IssueSeverity severity) {
    final next = Set<IssueSeverity>.from(state.selectedSeverities);
    if (!next.add(severity)) {
      next.remove(severity);
    }
    state = state.copyWith(selectedSeverities: next);
  }

  void setStateCode(String? stateNameOrCode) {
    if (stateNameOrCode == null || stateNameOrCode.trim().isEmpty) {
      state = state.copyWith(clearSelectedStateCode: true);
    } else {
      state = state.copyWith(selectedStateCode: stateNameOrCode.trim());
    }
  }

  void setPinCode(String? pinCode) {
    if (pinCode == null || pinCode.trim().isEmpty) {
      state = state.copyWith(clearSelectedPinCode: true);
    } else {
      state = state.copyWith(selectedPinCode: pinCode.trim());
    }
  }

  void setDateRange(DateRangeFilter? filter) {
    if (filter == null) {
      state = state.copyWith(clearDateRange: true);
    } else {
      state = state.copyWith(dateRange: filter);
    }
  }

  void setLayers({bool? showHeatmap, bool? showMarkers, bool? showClusters}) {
    state = state.copyWith(
      showHeatmap: showHeatmap ?? state.showHeatmap,
      showMarkers: showMarkers ?? state.showMarkers,
      showClusters: showClusters ?? state.showClusters,
    );
  }

  void resetAll() {
    state = state.clear();
  }
}

final NotifierProvider<MapFilterNotifier, MapFilterState> mapFilterProvider =
    NotifierProvider<MapFilterNotifier, MapFilterState>(MapFilterNotifier.new);

/// Citizen app settings state.
class SettingsNotifier extends Notifier<CitizenSettings> {
  @override
  CitizenSettings build() => const CitizenSettings();

  void setLocationServicesEnabled({required bool enabled}) {
    state = state.copyWith(locationServicesEnabled: enabled);
  }

  Future<bool> setNotificationsEnabled({required bool enabled}) async {
    state = state.copyWith(notificationsEnabled: enabled);
    if (enabled && isCitizenFirebaseReady) {
      return ref.read(citizenPushServiceProvider).enableAndSync();
    }
    return enabled;
  }

  void setPreferredMapStyle(MapSurfaceStyle style) {
    state = state.copyWith(preferredMapStyle: style);
  }

  void setDefaultRadiusKm(int radiusKm) {
    state = state.copyWith(defaultRadiusKm: radiusKm);
  }
}

final NotifierProvider<SettingsNotifier, CitizenSettings> settingsProvider =
    NotifierProvider<SettingsNotifier, CitizenSettings>(SettingsNotifier.new);

/// Active in-progress issue report draft.
class ReportDraftNotifier extends Notifier<ReportDraft> {
  @override
  ReportDraft build() => const ReportDraft();

  void setTitle(String title) {
    state = state.copyWith(title: title);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description);
  }

  void setCategory(IssueCategory category) {
    state = state.copyWith(category: category);
  }

  void setSeverity(IssueSeverity severity) {
    state = state.copyWith(severity: severity);
  }

  void setLocation(IssueLocation location) {
    state = state.copyWith(location: location);
  }

  void addMedia(PickedIssueMedia media) {
    ref.read(mediaStoreProvider.notifier).put(media);
    state = state.copyWith(
      mediaItems: <PickedIssueMedia>[...state.mediaItems, media],
    );
  }

  void removeMedia(String mediaId) {
    state = state.copyWith(
      mediaItems: state.mediaItems.where((m) => m.id != mediaId).toList(),
    );
  }

  void reset() {
    state = const ReportDraft();
  }
}

final NotifierProvider<ReportDraftNotifier, ReportDraft> reportDraftProvider =
    NotifierProvider<ReportDraftNotifier, ReportDraft>(ReportDraftNotifier.new);

/// Stores picked media payloads in session memory so issue cards/details render them cleanly.
class MediaStoreNotifier extends Notifier<Map<String, PickedIssueMedia>> {
  @override
  Map<String, PickedIssueMedia> build() => const <String, PickedIssueMedia>{};

  void put(PickedIssueMedia media) {
    state = <String, PickedIssueMedia>{...state, media.id: media};
  }

  Future<PickedIssueMedia?> pickAndStore({required ImageSource source}) async {
    final service = ref.read(imagePickerServiceProvider);
    final media = await service.pickImage(source: source);
    if (media != null) {
      put(media);
    }
    return media;
  }

  void clear() {
    state = const <String, PickedIssueMedia>{};
  }
}

final NotifierProvider<MediaStoreNotifier, Map<String, PickedIssueMedia>>
mediaStoreProvider =
    NotifierProvider<MediaStoreNotifier, Map<String, PickedIssueMedia>>(
      MediaStoreNotifier.new,
    );

/// Issues filtered by active [mapFilterProvider].
final Provider<List<CivicIssue>> filteredMapIssuesProvider =
    Provider<List<CivicIssue>>((ref) {
      final issues = ref.watch(issuesProvider);
      final filter = ref.watch(mapFilterProvider);
      return filter.apply(issues);
    });

/// Issues submitted by the current session user (or matching current session ID).
final Provider<List<CivicIssue>> myIssuesProvider = Provider<List<CivicIssue>>((
  ref,
) {
  final issues = ref.watch(issuesProvider);
  final profile = ref.watch(userProfileProvider);
  final auth = ref.watch(authControllerProvider);
  final activeId = profile?.uid ?? auth.uid;
  if (activeId == null) {
    return issues
        .where((issue) => issue.reporterId == 'citizen_guest')
        .toList();
  }
  return issues
      .where(
        (issue) =>
            issue.reporterId == activeId || issue.reporterId == 'citizen_guest',
      )
      .toList();
});

/// Unread alert counter (`0` initially).
final Provider<int> unreadNotificationsCountProvider = Provider<int>((ref) {
  final items = ref.watch(notificationsProvider);
  return items.where((item) => !item.isRead).length;
});

/// Real-time Home dashboard KPI counts derived from session issues.
final Provider<DashboardStats> dashboardStatsProvider =
    Provider<DashboardStats>((ref) {
      final issues = ref.watch(issuesProvider);
      var open = 0;
      var inProgress = 0;
      var resolved = 0;
      for (final issue in issues) {
        if (issue.status.isOpen) {
          open++;
        } else if (issue.status == IssueStatus.inProgress) {
          inProgress++;
        } else if (issue.status.isCompleted) {
          resolved++;
        }
      }
      return DashboardStats(
        openCount: open,
        inProgressCount: inProgress,
        resolvedCount: resolved,
        totalCount: issues.length,
      );
    });

/// Issues sorted nearest to the user's confirmed Indian location.
final Provider<List<CivicIssue>> nearbyIssuesProvider =
    Provider<List<CivicIssue>>((ref) {
      final issues = ref.watch(issuesProvider);
      final userCoords = ref.watch(userLocationCoordinatesProvider);
      if (issues.isEmpty || userCoords == null) {
        return issues;
      }
      final sorted = List<CivicIssue>.from(issues);
      sorted.sort((a, b) {
        final distA = DistanceUtils.metersBetween(
          userCoords,
          a.location.coordinates,
        );
        final distB = DistanceUtils.metersBetween(
          userCoords,
          b.location.coordinates,
        );
        return distA.compareTo(distB);
      });
      return sorted;
    });
