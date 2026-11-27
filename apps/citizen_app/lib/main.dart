import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/firebase/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ready = await initializeCitizenFirebase();
  if (ready) {
    FirebaseMessaging.onBackgroundMessage(
      citizenFirebaseMessagingBackgroundHandler,
    );
  }
  runApp(const ProviderScope(child: CitizenApp()));
}
