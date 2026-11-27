import 'package:firebase_core/firebase_core.dart';

/// Runtime environment flavors supported by the Admin Dashboard.
enum CityFixEnvironment { development, staging, production }

const String _envName = String.fromEnvironment(
  'CITYFIX_ENV',
  defaultValue: 'development',
);
const String _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const String _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const String _firebaseAuthDomain = String.fromEnvironment(
  'FIREBASE_AUTH_DOMAIN',
);
const String _firebaseMessagingSenderId = String.fromEnvironment(
  'FIREBASE_MESSAGING_SENDER_ID',
);
const String _firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const String _firebaseStorageBucket = String.fromEnvironment(
  'FIREBASE_STORAGE_BUCKET',
);

/// Typed boundary for Firebase Web configuration values injected at build time.
///
/// All values default to empty strings when `--dart-define` flags are omitted.
/// Never commit hard-coded project IDs, API keys, or credentials to source.
class FirebaseConfigBoundary {
  const FirebaseConfigBoundary({
    required this.apiKey,
    required this.appId,
    required this.authDomain,
    required this.messagingSenderId,
    required this.projectId,
    required this.storageBucket,
  });

  /// Constructs the boundary from `--dart-define` environment variables.
  const FirebaseConfigBoundary.fromEnvironment()
    : apiKey = _firebaseApiKey,
      appId = _firebaseAppId,
      authDomain = _firebaseAuthDomain,
      messagingSenderId = _firebaseMessagingSenderId,
      projectId = _firebaseProjectId,
      storageBucket = _firebaseStorageBucket;

  final String apiKey;
  final String appId;
  final String authDomain;
  final String messagingSenderId;
  final String projectId;
  final String storageBucket;

  /// Whether all required Firebase Web configuration fields have been provided.
  bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      authDomain.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty &&
      storageBucket.isNotEmpty;
}

/// Immutable application configuration for CityFix Admin Dashboard.
class AppConfig {
  const AppConfig({
    required this.appName,
    required this.environment,
    required this.firebase,
  });

  /// Default compile-time configuration resolved from `--dart-define` values.
  const AppConfig.fromEnvironment()
    : appName = 'CityFix Admin',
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
      _firebaseAuthDomain != '' &&
      _firebaseMessagingSenderId != '' &&
      _firebaseProjectId != '' &&
      _firebaseStorageBucket != '';

  /// Runtime check returning `true` when Firebase Web SDK is initialized or configured.
  static bool get isFirebaseRuntimeConnected =>
      isFirebaseConfigured || Firebase.apps.isNotEmpty;

  final String appName;
  final CityFixEnvironment environment;
  final FirebaseConfigBoundary firebase;
}
