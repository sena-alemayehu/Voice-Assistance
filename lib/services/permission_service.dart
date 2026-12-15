import 'package:permission_handler/permission_handler.dart';
import 'package:vocax/models/mic_access.dart';

/// Microphone permission. The interface lets tests use a fake.
abstract interface class PermissionService {
  /// Current status. Never shows a system dialog.
  Future<MicAccess> microphoneAccess();

  /// Shows the Android permission dialog (if Android allows it).
  Future<MicAccess> requestMicrophone();

  /// Opens Vocax's page in Android Settings.
  Future<void> openSettings();
}

class DevicePermissionService implements PermissionService {
  @override
  Future<MicAccess> microphoneAccess() async {
    return _map(await Permission.microphone.status);
  }

  @override
  Future<MicAccess> requestMicrophone() async {
    return _map(await Permission.microphone.request());
  }

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }

  MicAccess _map(PermissionStatus status) {
    if (status.isGranted) return MicAccess.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return MicAccess.permanentlyDenied;
    }
    return MicAccess.denied;
  }
}
