import 'package:firebase_core/firebase_core.dart';

/// Runtime environment flavors supported by the Citizen application.
enum CityFixEnvironment { development, staging, production }

const String _envName = String.fromEnvironment(
  'CITYFIX_ENV',
  defaultValue: 'development',
);
const String _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const String _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const String _firebaseMessagingSenderId = String.fromEnvironment(
  'FIREBASE_MESSAGING_SENDER_ID',
);
const String _firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const String _firebaseStorageBucket = String.fromEnvironment(
  'FIREBASE_STORAGE_BUCKET',
);

/// Typed boundary for Firebase configuration values injected at build/run time.
///
/// All values default to empty strings when `--dart-define` flags are omitted.
/// Never commit hard-coded project IDs, API keys, or credentials to source.
class FirebaseConfigBoundary {
  const FirebaseConfigBoundary({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    required this.storageBucket,
  });

  /// Constructs the boundary from `--dart-define` environment variables.
  const FirebaseConfigBoundary.fromEnvironment()
    : apiKey = _firebaseApiKey,
      appId = _firebaseAppId,
      messagingSenderId = _firebaseMessagingSenderId,
      projectId = _firebaseProjectId,
      storageBucket = _firebaseStorageBucket;

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String storageBucket;

  /// Whether all required Firebase configuration fields have been provided.
  bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty &&
      storageBucket.isNotEmpty;
}

/// Immutable application configuration for CityFix Citizen App.
class AppConfig {
  const AppConfig({
    required this.appName,
    required this.environment,
    required this.firebase,
  });

  /// Default compile-time configuration resolved from `--dart-define` values.
  const AppConfig.fromEnvironment()
    : appName = 'CityFix',
      environment = _envName == 'production'
          ? CityFixEnvironment.production
          : _envName == 'staging'
          ? CityFixEnvironment.staging
          : CityFixEnvironment.development,
      firebase = const FirebaseConfigBoundary.fromEnvironment();

  /// Active compile-time application configuration instance.
  static const AppConfig current = AppConfig.fromEnvironment();

  /// Compile-time flag indicating whether all Firebase defines were supplied.
  ///
  /// Evaluates to `false` by default because no credentials are committed.
  static const bool isFirebaseConfigured =
      _firebaseApiKey != '' &&
      _firebaseAppId != '' &&
      _firebaseMessagingSenderId != '' &&
      _firebaseProjectId != '' &&
      _firebaseStorageBucket != '';

  /// Runtime check returning `true` when Firebase SDK is initialized or configured via defines.
  static bool get isFirebaseRuntimeConnected =>
      isFirebaseConfigured || Firebase.apps.isNotEmpty;

  final String appName;
  final CityFixEnvironment environment;
  final FirebaseConfigBoundary firebase;
}
