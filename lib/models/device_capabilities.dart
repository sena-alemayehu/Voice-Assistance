import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/mic_access.dart';

/// What this particular phone can actually do. Shown in Settings so users
/// know which languages will work before they try.
class DeviceCapabilities {
  const DeviceCapabilities({
    required this.micAccess,
    required this.speechServiceAvailable,
    required this.speechLanguages,
    required this.voiceLanguages,
  });

  final MicAccess micAccess;

  /// `null` means "unknown" - checking needs the microphone permission.
  final bool? speechServiceAvailable;

  /// Per language: can the phone recognise it? (empty when unknown)
  final Map<AppLanguage, bool> speechLanguages;

  /// Per language: is a text-to-speech voice installed?
  final Map<AppLanguage, bool> voiceLanguages;
}
