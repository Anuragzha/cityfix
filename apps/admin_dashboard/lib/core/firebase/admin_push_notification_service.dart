import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'firebase_bootstrap.dart';
import 'web_browser_notifier.dart';

const String _webVapidKey = String.fromEnvironment('FIREBASE_VAPID_KEY');

/// Manages FCM & Browser push notification permissions and real-time alert
/// delivery for the Admin Web Dashboard.
class AdminPushNotificationService {
  AdminPushNotificationService();

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<String>? _tokenRefreshSub;
  bool _initialized = false;

  Future<bool> enableAndSync({
    void Function(String title, String body, String? issueId)?
    onForegroundMessage,
  }) async {
    if (!isAdminFirebaseReady) return false;

    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      var granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      if (kIsWeb && !granted) {
        granted = await requestWebNotificationPermission();
      }
      if (!granted) return false;

      if (!_initialized) {
        _initialized = true;
        _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
          final title = message.notification?.title ?? 'CityFix Admin Alert';
          final body =
              message.notification?.body ?? 'New municipal activity recorded.';
          final issueId = message.data['issueId'] as String?;
          if (kIsWeb) {
            showWebBrowserNotification(title: title, body: body);
          }
          onForegroundMessage?.call(title, body, issueId);
        });
        _tokenRefreshSub = messaging.onRegistered.listen((token) {
          unawaited(_persistToken(token));
        });
      }

      await _syncDeviceToken(messaging);
      return true;
    } catch (_) {
      if (kIsWeb) {
        return requestWebNotificationPermission();
      }
      return false;
    }
  }

  Future<void> _syncDeviceToken(FirebaseMessaging messaging) async {
    try {
      await messaging.register(
        vapidKey: kIsWeb && _webVapidKey.isNotEmpty ? _webVapidKey : null,
      );
    } catch (_) {}
  }

  Future<void> _persistToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;

    final docId = token.length > 48 ? token.substring(0, 48) : token;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('devices')
        .doc(docId)
        .set(<String, dynamic>{
          'token': token,
          'platform': 'web_admin',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  void dispose() {
    unawaited(_onMessageSub?.cancel());
    unawaited(_tokenRefreshSub?.cancel());
  }
}
