import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const MethodChannel _androidNotifChannel = MethodChannel(
  'com.cityfix.citizen_app/notifications',
);

Future<bool> requestWebNotificationPermission() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return false;
  }
  try {
    final granted = await _androidNotifChannel.invokeMethod<bool>(
      'requestPermission',
    );
    return granted ?? false;
  } catch (_) {
    return false;
  }
}

bool get isWebNotificationGranted => false;

void showWebBrowserNotification({
  required String title,
  required String body,
  String? tag,
  String? issueId,
}) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return;
  }
  unawaited(
    _androidNotifChannel
        .invokeMethod<void>('showNotification', <String, dynamic>{
          'title': title,
          'body': body,
          'tag': tag ?? 'cityfix-civic-update',
          'issueId': issueId,
        })
        .catchError((Object _) {}),
  );
}
