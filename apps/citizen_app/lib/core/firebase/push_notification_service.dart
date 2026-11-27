import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'firebase_bootstrap.dart';
import 'web_browser_notifier.dart';

const String _webVapidKey = String.fromEnvironment('FIREBASE_VAPID_KEY');

/// Top-level background handler for FCM push messages on Android.
@pragma('vm:entry-point')
Future<void> citizenFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await initializeCitizenFirebase();
}

/// Manages FCM / Browser push notification permissions, device token sync,
/// and foreground message surfacing for the Citizen App.
class CitizenPushNotificationService {
  CitizenPushNotificationService();

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  StreamSubscription<String>? _tokenRefreshSub;
  bool _initialized = false;

  /// Requests OS/browser permission, syncs FCM token to Firestore, and attaches listeners.
  Future<bool> enableAndSync({
    void Function(String title, String body, String? issueId)?
    onForegroundMessage,
    void Function(String? issueId)? onNotificationTap,
  }) async {
    if (!isCitizenFirebaseReady) return false;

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

      if (!granted) {
        return false;
      }

      await _attachListenersIfNeeded(
        onForegroundMessage: onForegroundMessage,
        onNotificationTap: onNotificationTap,
      );

      await _syncDeviceToken(messaging);
      return true;
    } catch (_) {
      if (kIsWeb) {
        return requestWebNotificationPermission();
      }
      return false;
    }
  }

  Future<void> _attachListenersIfNeeded({
    void Function(String title, String body, String? issueId)?
    onForegroundMessage,
    void Function(String? issueId)? onNotificationTap,
  }) async {
    if (_initialized) return;
    _initialized = true;

    _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title ?? 'CityFix Update';
      final body =
          message.notification?.body ?? 'You have a new update on your report.';
      final issueId = message.data['issueId'] as String?;

      showWebBrowserNotification(
        title: title,
        body: body,
        tag: message.messageId ?? issueId,
        issueId: issueId,
      );
      onForegroundMessage?.call(title, body, issueId);
    });

    _onOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onNotificationTap?.call(message.data['issueId'] as String?);
    });

    _tokenRefreshSub = FirebaseMessaging.instance.onRegistered.listen((token) {
      unawaited(_persistToken(token));
    });
  }

  Future<void> _syncDeviceToken(FirebaseMessaging messaging) async {
    try {
      await messaging.register(
        vapidKey: kIsWeb && _webVapidKey.isNotEmpty ? _webVapidKey : null,
      );
    } catch (_) {
      // Browser Push token requires a VAPID key in Firebase Console -> Cloud Messaging.
      // Real-time Firestore + Browser Notification API remains active without VAPID.
    }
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
          'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  void dispose() {
    unawaited(_onMessageSub?.cancel());
    unawaited(_onOpenedSub?.cancel());
    unawaited(_tokenRefreshSub?.cancel());
  }
}
