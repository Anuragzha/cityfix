import 'package:firebase_core/firebase_core.dart';

import '../../config/app_config.dart';
import '../../firebase_options.dart';

/// Initializes Firebase for the Citizen Mobile App using generated
/// `DefaultFirebaseOptions` or `--dart-define` [AppConfig] overrides.
Future<bool> initializeCitizenFirebase() async {
  if (Firebase.apps.isNotEmpty) {
    return true;
  }

  final envConfig = AppConfig.current.firebase;
  final options = envConfig.isConfigured
      ? FirebaseOptions(
          apiKey: envConfig.apiKey,
          appId: envConfig.appId,
          messagingSenderId: envConfig.messagingSenderId,
          projectId: envConfig.projectId,
          storageBucket: envConfig.storageBucket,
        )
      : DefaultFirebaseOptions.currentPlatform;

  await Firebase.initializeApp(options: options);
  return Firebase.apps.isNotEmpty;
}

/// Whether Firebase has been initialized in the active runtime.
bool get isCitizenFirebaseReady => Firebase.apps.isNotEmpty;
