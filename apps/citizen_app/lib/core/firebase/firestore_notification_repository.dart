import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../repositories/notification_repository.dart';
import 'firestore_mappers.dart';

/// Live Cloud Firestore implementation of [NotificationRepository].
class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance {
    _bindToUid(_auth.currentUser?.uid);
    _authSub = _auth.authStateChanges().listen((user) {
      _bindToUid(user?.uid);
    });
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final StreamController<List<AppNotification>> _controller =
      StreamController<List<AppNotification>>.broadcast();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notifSub;
  String? _activeUid;
  List<AppNotification> _items = const <AppNotification>[];

  CollectionReference<Map<String, dynamic>> get _notificationsRef =>
      _firestore.collection('notifications');

  @override
  List<AppNotification> get currentNotifications =>
      List<AppNotification>.unmodifiable(_items);

  @override
  Stream<List<AppNotification>> watchNotifications() => _controller.stream;

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(List<AppNotification>.unmodifiable(_items));
    }
  }

  void _bindToUid(String? uid) {
    if (_activeUid == uid) return;
    _activeUid = uid;
    unawaited(_notifSub?.cancel());
    _notifSub = null;

    if (uid == null || uid.isEmpty) {
      _items = const <AppNotification>[];
      _emit();
      return;
    }

    _notifSub = _notificationsRef
        .where('recipientUid', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
          final loaded =
              snapshot.docs
                  .map(
                    (doc) =>
                        appNotificationFromMap(doc.data(), documentId: doc.id),
                  )
                  .toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          _items = loaded;
          _emit();
        }, onError: (Object _) {});
  }

  @override
  Future<AppNotification> addNotification(AppNotification notification) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return notification;

    final docRef = _notificationsRef.doc(notification.id);
    await docRef.set(<String, dynamic>{
      'notificationId': notification.id,
      'recipientUid': uid,
      'audience': 'citizen',
      'title': notification.title,
      'body': notification.body,
      'type': notification.type.key,
      if (notification.issueId != null) 'issueId': notification.issueId,
      'read': notification.isRead,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return notification;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _notificationsRef.doc(notificationId).update(<String, dynamic>{
      'read': true,
    });
  }

  @override
  Future<void> markAllAsRead() async {
    final unread = _items.where((item) => !item.isRead).toList();
    if (unread.isEmpty) return;

    final batch = _firestore.batch();
    for (final item in unread) {
      batch.update(_notificationsRef.doc(item.id), <String, dynamic>{
        'read': true,
      });
    }
    await batch.commit();
  }

  @override
  Future<void> clearNotifications() async {
    _items = const <AppNotification>[];
    _emit();
  }

  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_notifSub?.cancel());
    unawaited(_controller.close());
  }
}
