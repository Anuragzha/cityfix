import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/admin_category_rule.dart';
import '../models/admin_user_record.dart';
import '../repositories/admin_category_repository.dart';
import '../repositories/admin_issue_repository.dart';
import '../repositories/admin_notification_repository.dart';
import '../repositories/admin_user_repository.dart';
import 'firestore_admin_mappers.dart';

/// Live Cloud Firestore implementation of [AdminIssueRepository].
class FirestoreAdminIssueRepository implements AdminIssueRepository {
  FirestoreAdminIssueRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance {
    _bindStreams(_auth.currentUser);
    _authSub = _auth.authStateChanges().listen(_bindStreams);
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final StreamController<List<CivicIssue>> _issuesController =
      StreamController<List<CivicIssue>>.broadcast();
  final StreamController<List<ActivityLogItem>> _activitiesController =
      StreamController<List<ActivityLogItem>>.broadcast();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _issuesSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _activitiesSub;

  List<CivicIssue> _issues = const <CivicIssue>[];
  List<ActivityLogItem> _activities = const <ActivityLogItem>[];

  CollectionReference<Map<String, dynamic>> get _issuesRef =>
      _firestore.collection('issues');
  CollectionReference<Map<String, dynamic>> get _activitiesRef =>
      _firestore.collection('activities');

  @override
  List<CivicIssue> get currentIssues => List<CivicIssue>.unmodifiable(_issues);

  @override
  List<ActivityLogItem> get currentActivities =>
      List<ActivityLogItem>.unmodifiable(_activities);

  @override
  Stream<List<CivicIssue>> watchIssues() => _issuesController.stream;

  @override
  Stream<List<ActivityLogItem>> watchActivities() =>
      _activitiesController.stream;

  void _bindStreams(User? user) {
    unawaited(_issuesSub?.cancel());
    unawaited(_activitiesSub?.cancel());
    _issuesSub = null;
    _activitiesSub = null;

    if (user == null) {
      _issues = const <CivicIssue>[];
      _activities = const <ActivityLogItem>[];
      _emitAll();
      return;
    }

    _issuesSub = _issuesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
          _issues = snap.docs
              .map(
                (doc) =>
                    civicIssueFromFirestore(doc.data(), documentId: doc.id),
              )
              .toList();
          if (!_issuesController.isClosed) {
            _issuesController.add(currentIssues);
          }
        }, onError: (Object _) {});

    _activitiesSub = _activitiesRef
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .listen((snap) {
          _activities = snap.docs
              .map((doc) => activityLogFromMap(doc.data(), documentId: doc.id))
              .toList();
          if (!_activitiesController.isClosed) {
            _activitiesController.add(currentActivities);
          }
        }, onError: (Object _) {});
  }

  @override
  Future<CivicIssue?> getIssueById(String issueId) async {
    for (final issue in _issues) {
      if (issue.id == issueId) return issue;
    }
    final snap = await _issuesRef.doc(issueId).get();
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return civicIssueFromFirestore(data, documentId: snap.id);
  }

  @override
  Future<CivicIssue> createIssue(CivicIssue issue) async {
    await _issuesRef.doc(issue.id).set(<String, dynamic>{
      'issueId': issue.id,
      'reporterUid': issue.reporterId,
      if (issue.reporterName != null) 'reporterName': issue.reporterName,
      'category': issue.category.id,
      'title': issue.title,
      'description': issue.description,
      'severity': issue.severity.databaseKey,
      'status': issue.status.databaseKey,
      'location': <String, dynamic>{
        'lat': issue.location.coordinates.latitude,
        'lng': issue.location.coordinates.longitude,
        if (issue.location.addressLabel != null)
          'addressLabel': issue.location.addressLabel,
        if (issue.location.ward != null) 'ward': issue.location.ward,
        if (issue.location.city != null) 'city': issue.location.city,
        if (issue.location.state != null) 'state': issue.location.state,
        if (issue.location.pinCode != null) 'pinCode': issue.location.pinCode,
      },
      'attachmentUrls': issue.attachmentUrls,
      'assignedDepartmentId': issue.assignedDepartmentId,
      'assignedStaffUid': issue.assignedStaffId,
      'upvoteCount': issue.upvoteCount,
      'upvotedBy': const <String>[],
      'timeline': issue.timeline.map(timelineStepToMap).toList(),
      'createdAt': Timestamp.fromDate(issue.createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
      'resolvedAt': issue.resolvedAt != null
          ? Timestamp.fromDate(issue.resolvedAt!)
          : null,
    });

    await _recordActivity(
      title: 'Issue reported: ${issue.title}',
      subtitle: issue.location.shortLabel,
      status: issue.status,
      severity: issue.severity,
      issueId: issue.id,
    );
    return issue;
  }

  @override
  Future<CivicIssue> assignIssue({
    required String issueId,
    required String departmentId,
    String? staffId,
    int? targetSlaHours,
    String? note,
    required String actorName,
    required String actorRole,
  }) async {
    final existing = await getIssueById(issueId);
    if (existing == null) {
      throw StateError('Issue $issueId was not found.');
    }

    final now = DateTime.now();
    final nextStatus = existing.status == IssueStatus.submitted
        ? IssueStatus.triaged
        : existing.status;

    final slaLabel = targetSlaHours != null ? ' • SLA ${targetSlaHours}h' : '';
    final staffLabel = staffId != null && staffId.trim().isNotEmpty
        ? ' -> ${staffId.trim()}'
        : '';
    final combinedNote = <String>[
      'Assigned to $departmentId$staffLabel$slaLabel',
      if (note != null && note.trim().isNotEmpty) note.trim(),
    ].join('\n');

    final eventId = 'evt_${now.microsecondsSinceEpoch}';
    final nextStep = IssueTimelineStep(
      id: eventId,
      status: nextStatus,
      title: 'Assigned to $departmentId',
      note: combinedNote,
      timestamp: now,
      isCompleted: false,
      isCurrent: true,
      actorName: actorName,
      actorRole: actorRole,
    );
    final updatedTimeline = _appendTimelineStep(existing.timeline, nextStep);
    final cleanStaff = staffId?.trim().isNotEmpty == true
        ? staffId!.trim()
        : existing.assignedStaffId;

    await _issuesRef.doc(issueId).update(<String, dynamic>{
      'assignedDepartmentId': departmentId,
      'assignedStaffUid': ?cleanStaff,
      'status': nextStatus.databaseKey,
      'timeline': updatedTimeline.map(timelineStepToMap).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _issuesRef
        .doc(issueId)
        .collection('timeline')
        .doc(eventId)
        .set(<String, dynamic>{
          'eventId': eventId,
          'actorUid': _auth.currentUser?.uid ?? actorName,
          'actorRole': actorRole.toLowerCase(),
          'fromStatus': existing.status.databaseKey,
          'toStatus': nextStatus.databaseKey,
          'note': combinedNote,
          'createdAt': FieldValue.serverTimestamp(),
        });

    final updated = existing.copyWith(
      assignedDepartmentId: departmentId,
      assignedStaffId: cleanStaff,
      status: nextStatus,
      updatedAt: now,
      timeline: updatedTimeline,
    );

    await _recordActivity(
      title: 'Assigned ${updated.id} to $departmentId',
      subtitle: updated.location.shortLabel,
      status: updated.status,
      severity: updated.severity,
      issueId: updated.id,
    );
    final assignBody = note?.trim().isNotEmpty == true
        ? '${updated.title} assigned to $departmentId. Note: ${note!.trim()}'
        : '${updated.title} has been routed to $departmentId.';
    await _notifyCitizen(
      recipientUid: existing.reporterId,
      issueId: updated.id,
      title: 'Issue Assigned (${updated.id})',
      body: assignBody,
      type: AppNotificationType.assigned,
    );
    return updated;
  }

  @override
  Future<CivicIssue> updateIssueStatus({
    required String issueId,
    required IssueStatus nextStatus,
    String? note,
    required String actorName,
    required String actorRole,
  }) async {
    final existing = await getIssueById(issueId);
    if (existing == null) {
      throw StateError('Issue $issueId was not found.');
    }

    final now = DateTime.now();
    final isDone =
        nextStatus == IssueStatus.resolved || nextStatus == IssueStatus.closed;
    final wasDone = existing.status.isCompleted;
    final eventId = 'evt_${now.microsecondsSinceEpoch}';

    final nextStep = IssueTimelineStep(
      id: eventId,
      status: nextStatus,
      title: nextStatus.timelineLabel,
      note: note?.trim().isNotEmpty == true ? note!.trim() : null,
      timestamp: now,
      isCompleted: isDone,
      isCurrent: !isDone,
      actorName: actorName,
      actorRole: actorRole,
    );
    final updatedTimeline = _appendTimelineStep(existing.timeline, nextStep);
    final resolvedAt = isDone
        ? (existing.resolvedAt ?? now)
        : existing.resolvedAt;

    await _issuesRef.doc(issueId).update(<String, dynamic>{
      'status': nextStatus.databaseKey,
      'timeline': updatedTimeline.map(timelineStepToMap).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (isDone && existing.resolvedAt == null)
        'resolvedAt': FieldValue.serverTimestamp(),
    });

    await _issuesRef
        .doc(issueId)
        .collection('timeline')
        .doc(eventId)
        .set(<String, dynamic>{
          'eventId': eventId,
          'actorUid': _auth.currentUser?.uid ?? actorName,
          'actorRole': actorRole.toLowerCase(),
          'fromStatus': existing.status.databaseKey,
          'toStatus': nextStatus.databaseKey,
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });

    if (isDone && !wasDone && existing.reporterId.isNotEmpty) {
      try {
        await _firestore
            .collection('users')
            .doc(existing.reporterId)
            .set(<String, dynamic>{
              'resolvedReportsCount': FieldValue.increment(1),
              'points': FieldValue.increment(25),
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
      } catch (_) {}
    }

    final updated = existing.copyWith(
      status: nextStatus,
      updatedAt: now,
      resolvedAt: resolvedAt,
      timeline: updatedTimeline,
    );

    await _recordActivity(
      title: '${updated.id} marked ${nextStatus.label}',
      subtitle: updated.location.shortLabel,
      status: nextStatus,
      severity: updated.severity,
      issueId: updated.id,
    );
    final cleanNote = note?.trim();
    final statusBody = cleanNote != null && cleanNote.isNotEmpty
        ? '${updated.title} (${updated.id}) is now ${nextStatus.label}. Note: $cleanNote'
        : '${updated.title} (${updated.id}) is now ${nextStatus.label}.';
    await _notifyCitizen(
      recipientUid: existing.reporterId,
      issueId: updated.id,
      title: 'Status Updated: ${nextStatus.label}',
      body: statusBody,
      type: AppNotificationType.statusChanged,
    );
    return updated;
  }

  @override
  Future<CivicIssue> addAdminNote({
    required String issueId,
    required String note,
    required String actorName,
    required String actorRole,
  }) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Operational note cannot be empty.');
    }
    final existing = await getIssueById(issueId);
    if (existing == null) {
      throw StateError('Issue $issueId was not found.');
    }

    final now = DateTime.now();
    final eventId = 'evt_${now.microsecondsSinceEpoch}';
    final nextStep = IssueTimelineStep(
      id: eventId,
      status: existing.status,
      title: 'Admin Note',
      note: trimmed,
      timestamp: now,
      isCompleted: existing.status.isCompleted,
      isCurrent: !existing.status.isCompleted,
      actorName: actorName,
      actorRole: actorRole,
    );
    final updatedTimeline = _appendTimelineStep(existing.timeline, nextStep);

    await _issuesRef.doc(issueId).update(<String, dynamic>{
      'timeline': updatedTimeline.map(timelineStepToMap).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _issuesRef
        .doc(issueId)
        .collection('timeline')
        .doc(eventId)
        .set(<String, dynamic>{
          'eventId': eventId,
          'actorUid': _auth.currentUser?.uid ?? actorName,
          'actorRole': actorRole.toLowerCase(),
          'fromStatus': existing.status.databaseKey,
          'toStatus': existing.status.databaseKey,
          'note': trimmed,
          'createdAt': FieldValue.serverTimestamp(),
        });

    final updated = existing.copyWith(
      updatedAt: now,
      timeline: updatedTimeline,
    );
    await _recordActivity(
      title: 'Note added on ${updated.id}',
      subtitle: updated.location.shortLabel,
      status: updated.status,
      severity: updated.severity,
      issueId: updated.id,
    );
    await _notifyCitizen(
      recipientUid: existing.reporterId,
      issueId: updated.id,
      title: 'Official Update (${updated.id})',
      body: trimmed,
      type: AppNotificationType.commentAdded,
    );
    return updated;
  }

  List<IssueTimelineStep> _appendTimelineStep(
    List<IssueTimelineStep> current,
    IssueTimelineStep nextStep,
  ) {
    final normalized = current
        .map((step) => step.copyWith(isCompleted: true, isCurrent: false))
        .toList();
    normalized.add(nextStep);
    return normalized;
  }

  Future<void> _recordActivity({
    required String title,
    required String subtitle,
    required IssueStatus status,
    required IssueSeverity severity,
    required String issueId,
  }) async {
    final id = 'act_${DateTime.now().microsecondsSinceEpoch}';
    await _activitiesRef.doc(id).set(<String, dynamic>{
      'activityId': id,
      'title': title,
      'subtitle': subtitle,
      'status': status.databaseKey,
      'severity': severity.databaseKey,
      'issueId': issueId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _notifyCitizen({
    required String recipientUid,
    required String issueId,
    required String title,
    required String body,
    required AppNotificationType type,
  }) async {
    if (recipientUid.trim().isEmpty) return;
    final id = 'notif_${DateTime.now().microsecondsSinceEpoch}';
    try {
      await _firestore
          .collection('notifications')
          .doc(id)
          .set(<String, dynamic>{
            'notificationId': id,
            'recipientUid': recipientUid,
            'audience': 'citizen',
            'title': title,
            'body': body,
            'type': type.key,
            'issueId': issueId,
            'read': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
    } catch (_) {}
  }

  void _emitAll() {
    if (!_issuesController.isClosed) {
      _issuesController.add(currentIssues);
    }
    if (!_activitiesController.isClosed) {
      _activitiesController.add(currentActivities);
    }
  }

  @override
  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_issuesSub?.cancel());
    unawaited(_activitiesSub?.cancel());
    unawaited(_issuesController.close());
    unawaited(_activitiesController.close());
  }
}

/// Live Cloud Firestore directory repository for [AdminUserRepository].
class FirestoreAdminUserRepository implements AdminUserRepository {
  FirestoreAdminUserRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance {
    _bindStream(_auth.currentUser);
    _authSub = _auth.authStateChanges().listen(_bindStream);
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final StreamController<List<AdminUserRecord>> _controller =
      StreamController<List<AdminUserRecord>>.broadcast();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _usersSub;
  List<AdminUserRecord> _users = const <AdminUserRecord>[];

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  @override
  List<AdminUserRecord> get currentUsers =>
      List<AdminUserRecord>.unmodifiable(_users);

  @override
  Stream<List<AdminUserRecord>> watchUsers() => _controller.stream;

  void _bindStream(User? user) {
    unawaited(_usersSub?.cancel());
    _usersSub = null;
    if (user == null) {
      _users = const <AdminUserRecord>[];
      if (!_controller.isClosed) _controller.add(currentUsers);
      return;
    }

    _usersSub = _usersRef.snapshots().listen((snap) {
      final loaded =
          snap.docs
              .map(
                (doc) => adminUserRecordFromMap(doc.data(), documentId: doc.id),
              )
              .toList()
            ..sort((a, b) {
              final ta = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
              final tb = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
              return tb.compareTo(ta);
            });
      _users = loaded;
      if (!_controller.isClosed) {
        _controller.add(currentUsers);
      }
    }, onError: (Object _) {});
  }

  @override
  Future<AdminUserRecord?> getUserById(String uid) async {
    for (final user in _users) {
      if (user.uid == uid) return user;
    }
    final snap = await _usersRef.doc(uid).get();
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return adminUserRecordFromMap(data, documentId: snap.id);
  }

  @override
  Future<AdminUserRecord> upsertUser(AdminUserRecord user) async {
    final docRef = _usersRef.doc(user.uid);
    final existing = await docRef.get();
    await docRef.set(
      adminUserRecordToMap(user, includeCreatedAt: !existing.exists),
      SetOptions(merge: true),
    );
    return user;
  }

  @override
  Future<AdminUserRecord> updateUserStatus({
    required String uid,
    required AdminUserStatus status,
  }) async {
    await _usersRef.doc(uid).update(<String, dynamic>{
      'accountStatus': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final updated = await getUserById(uid);
    if (updated == null) {
      throw StateError('User $uid was not found.');
    }
    return updated;
  }

  @override
  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_usersSub?.cancel());
    unawaited(_controller.close());
  }
}

/// Live Cloud Firestore repository for [AdminCategoryRepository].
class FirestoreAdminCategoryRepository implements AdminCategoryRepository {
  FirestoreAdminCategoryRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance {
    _bindStream(_auth.currentUser);
    _authSub = _auth.authStateChanges().listen(_bindStream);
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final StreamController<List<AdminCategoryRule>> _controller =
      StreamController<List<AdminCategoryRule>>.broadcast();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _catsSub;
  List<AdminCategoryRule> _categories = AdminCategoryRule.defaultRules;

  CollectionReference<Map<String, dynamic>> get _categoriesRef =>
      _firestore.collection('categories');

  @override
  List<AdminCategoryRule> get currentCategories =>
      List<AdminCategoryRule>.unmodifiable(_categories);

  @override
  Stream<List<AdminCategoryRule>> watchCategories() => _controller.stream;

  void _bindStream(User? user) {
    unawaited(_catsSub?.cancel());
    _catsSub = null;
    if (user == null) {
      _categories = AdminCategoryRule.defaultRules;
      if (!_controller.isClosed) _controller.add(currentCategories);
      return;
    }

    _catsSub = _categoriesRef.snapshots().listen((snap) {
      if (snap.docs.isEmpty) {
        _categories = AdminCategoryRule.defaultRules;
      } else {
        final byId = <String, AdminCategoryRule>{
          for (final rule in AdminCategoryRule.defaultRules) rule.id: rule,
        };
        for (final doc in snap.docs) {
          final parsed = adminCategoryRuleFromMap(
            doc.data(),
            documentId: doc.id,
          );
          byId[parsed.id] = parsed;
        }
        _categories = byId.values.toList();
      }
      if (!_controller.isClosed) {
        _controller.add(currentCategories);
      }
    }, onError: (Object _) {});
  }

  @override
  Future<AdminCategoryRule> saveCategory(AdminCategoryRule rule) async {
    await _categoriesRef
        .doc(rule.id)
        .set(adminCategoryRuleToMap(rule), SetOptions(merge: true));
    return rule;
  }

  @override
  Future<AdminCategoryRule> toggleCategoryActive({
    required String categoryId,
    required bool isActive,
  }) async {
    final existing = _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => throw StateError('Category $categoryId was not found.'),
    );
    final updated = existing.copyWith(isActive: isActive);
    await saveCategory(updated);
    return updated;
  }

  @override
  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_catsSub?.cancel());
    unawaited(_controller.close());
  }
}

/// Live Cloud Firestore notification inbox for [AdminNotificationRepository].
class FirestoreAdminNotificationRepository
    implements AdminNotificationRepository {
  FirestoreAdminNotificationRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance {
    _bindStream(_auth.currentUser);
    _authSub = _auth.authStateChanges().listen(_bindStream);
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final StreamController<List<AppNotification>> _controller =
      StreamController<List<AppNotification>>.broadcast();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notifSub;
  List<AppNotification> _notifications = const <AppNotification>[];

  CollectionReference<Map<String, dynamic>> get _notifRef =>
      _firestore.collection('notifications');

  @override
  List<AppNotification> get currentNotifications =>
      List<AppNotification>.unmodifiable(_notifications);

  @override
  Stream<List<AppNotification>> watchNotifications() => _controller.stream;

  void _bindStream(User? user) {
    unawaited(_notifSub?.cancel());
    _notifSub = null;
    if (user == null) {
      _notifications = const <AppNotification>[];
      if (!_controller.isClosed) _controller.add(currentNotifications);
      return;
    }

    _notifSub = _notifRef
        .where('audience', isEqualTo: 'admin')
        .snapshots()
        .listen((snap) {
          final loaded =
              snap.docs
                  .map(
                    (doc) =>
                        appNotificationFromMap(doc.data(), documentId: doc.id),
                  )
                  .toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          _notifications = loaded;
          if (!_controller.isClosed) {
            _controller.add(currentNotifications);
          }
        }, onError: (Object _) {});
  }

  @override
  Future<void> pushNotification(AppNotification notification) async {
    await _notifRef.doc(notification.id).set(<String, dynamic>{
      'notificationId': notification.id,
      'recipientUid': _auth.currentUser?.uid ?? 'admin_broadcast',
      'audience': 'admin',
      'title': notification.title,
      'body': notification.body,
      'type': notification.type.key,
      if (notification.issueId != null) 'issueId': notification.issueId,
      'read': notification.isRead,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _notifRef.doc(notificationId).update(<String, dynamic>{'read': true});
  }

  @override
  Future<void> markAllAsRead() async {
    final unread = _notifications.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;
    final batch = _firestore.batch();
    for (final item in unread) {
      batch.update(_notifRef.doc(item.id), <String, dynamic>{'read': true});
    }
    await batch.commit();
  }

  @override
  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_notifSub?.cancel());
    unawaited(_controller.close());
  }
}
