import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<bool> requestWebNotificationPermission() async {
  try {
    final permission = await web.Notification.requestPermission().toDart;
    return permission.toDart == 'granted';
  } catch (_) {
    return false;
  }
}

bool get isWebNotificationGranted {
  try {
    return web.Notification.permission == 'granted';
  } catch (_) {
    return false;
  }
}

void showWebBrowserNotification({required String title, required String body}) {
  try {
    if (web.Notification.permission == 'granted') {
      web.Notification(
        title,
        web.NotificationOptions(body: body, icon: '/icons/Icon-192.png'),
      );
    }
  } catch (_) {}
}
