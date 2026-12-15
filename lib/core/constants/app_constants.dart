/// App-wide constants. Change branding text here and it updates everywhere.
class AppConstants {
  AppConstants._();

  static const String appName = 'Vocax';
  static const String tagline = 'Your Voice. Your World.';
  static const String description =
      'A multilingual AI voice assistant for everyday life.';
  static const String copyright =
      '© 2026 Sena Alemayehu. All rights reserved.';

  /// Keep in sync with `version:` in pubspec.yaml.
  static const String version = '1.0.0';

  /// Name of the native Android channel used to open other apps.
  static const String launcherChannel = 'vocax/launcher';
}
