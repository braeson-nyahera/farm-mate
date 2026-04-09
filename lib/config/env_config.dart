import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  // Firebase Web Configuration
  static String get firebaseWebAPIKey =>
      dotenv.env['FIREBASE_WEB_API_KEY'] ?? '';
  static String get firebaseWebAppId => dotenv.env['FIREBASE_WEB_APP_ID'] ?? '';
  static String get firebaseWebMeasurementId =>
      dotenv.env['FIREBASE_WEB_MEASUREMENT_ID'] ?? '';

  // Firebase Android Configuration
  static String get firebaseAndroidAPIKey =>
      dotenv.env['FIREBASE_ANDROID_API_KEY'] ?? '';
  static String get firebaseAndroidAppId =>
      dotenv.env['FIREBASE_ANDROID_APP_ID'] ?? '';

  // Firebase iOS Configuration
  static String get firebaseIosAPIKey =>
      dotenv.env['FIREBASE_IOS_API_KEY'] ?? '';
  static String get firebaseIosAppId => dotenv.env['FIREBASE_IOS_APP_ID'] ?? '';
  static String get firebaseIosBundleId =>
      dotenv.env['FIREBASE_IOS_BUNDLE_ID'] ?? '';

  // Firebase macOS Configuration
  static String get firebaseMacosAPIKey =>
      dotenv.env['FIREBASE_MACOS_API_KEY'] ?? '';
  static String get firebaseMacosAppId =>
      dotenv.env['FIREBASE_MACOS_APP_ID'] ?? '';
  static String get firebaseMacosBundleId =>
      dotenv.env['FIREBASE_MACOS_BUNDLE_ID'] ?? '';

  // Common Firebase Configuration
  static String get firebaseMessagingSenderId =>
      dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '';
  static String get firebaseProjectId =>
      dotenv.env['FIREBASE_PROJECT_ID'] ?? '';
  static String get firebaseStorageBucket =>
      dotenv.env['FIREBASE_STORAGE_BUCKET'] ?? '';
  static String get firebaseAuthDomain =>
      dotenv.env['FIREBASE_AUTH_DOMAIN'] ?? '';

  // App Configuration
  static String get appName => dotenv.env['APP_NAME'] ?? 'Farm Mate';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
  static String get appDescription =>
      dotenv.env['APP_DESCRIPTION'] ?? 'Livestock Breeding Management System';
  static String get env => dotenv.env['ENV'] ?? 'development';

  // Utility Methods
  static bool get isDevelopment => env == 'development';
  static bool get isProduction => env == 'production';

  /// Check if all required environment variables are set
  static bool validateRequiredVariables() {
    final required = [
      'FIREBASE_PROJECT_ID',
      'FIREBASE_MESSAGING_SENDER_ID',
      'FIREBASE_STORAGE_BUCKET',
      'FIREBASE_AUTH_DOMAIN',
    ];

    for (final key in required) {
      if ((dotenv.env[key] ?? '').isEmpty) {
        print('⚠️  Missing required environment variable: $key');
        return false;
      }
    }
    return true;
  }

  /// Print environment configuration for debugging
  static void printConfig() {
    print('═══════════════════════════════════════');
    print('📋 Environment Configuration');
    print('═══════════════════════════════════════');
    print('App Name: $appName');
    print('App Version: $appVersion');
    print('Environment: $env');
    print('Firebase Project: $firebaseProjectId');
    print('Firebase Storage: $firebaseStorageBucket');
    print('═══════════════════════════════════════');
  }
}
