import 'package:flutter/services.dart';
import 'package:vocax/core/constants/app_constants.dart';
import 'package:vocax/models/launch_status.dart';
import 'package:vocax/models/supported_app.dart';

/// Opens other apps. The interface lets tests use a fake.
abstract interface class AppLauncherService {
  Future<LaunchStatus> launch(SupportedApp app);
}

/// Opens apps through Vocax's own small Android (Kotlin) code.
///
/// The native side checks that the app is installed, only accepts package
/// names from the built-in allow-list, and starts the app's normal launcher
/// screen. Nothing from speech is ever executed.
class MethodChannelAppLauncherService implements AppLauncherService {
  static const MethodChannel _channel = MethodChannel(
    AppConstants.launcherChannel,
  );

  @override
  Future<LaunchStatus> launch(SupportedApp app) async {
    try {
      final String? result;
      if (app.id == AppId.settings) {
        result = await _channel.invokeMethod<String>('openSystemSettings');
      } else {
        result = await _channel.invokeMethod<String>('launchApp', {
          'packages': app.packages,
        });
      }
      switch (result) {
        case 'launched':
          return LaunchStatus.launched;
        case 'not_installed':
          return LaunchStatus.notInstalled;
        default:
          return LaunchStatus.failed;
      }
    } on PlatformException {
      return LaunchStatus.failed;
    } on MissingPluginException {
      return LaunchStatus.failed;
    }
  }
}
