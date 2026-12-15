import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/launch_status.dart';
import 'package:vocax/models/mic_access.dart';
import 'package:vocax/models/supported_app.dart';
import 'package:vocax/services/app_launcher_service.dart';
import 'package:vocax/services/permission_service.dart';
import 'package:vocax/services/speech_recognition_service.dart';
import 'package:vocax/services/text_to_speech_service.dart';

/// Test doubles so the assistant logic can run without a phone.

class FakeSpeech implements SpeechRecognitionService {
  FakeSpeech({this.available = true, this.locales = const {}});

  bool available;

  /// Languages this fake "phone" can recognise.
  Set<AppLanguage> locales;

  void Function(String status)? onStatus;
  void Function(SpeechError error)? onError;
  void Function(String words, bool isFinal)? onResult;
  String? listenedLocale;
  bool cancelled = false;

  @override
  Future<bool> initialize({
    required void Function(String status) onStatus,
    required void Function(SpeechError error) onError,
  }) async {
    this.onStatus = onStatus;
    this.onError = onError;
    return available;
  }

  @override
  String? resolveLocale(AppLanguage language) {
    return locales.contains(language) ? language.speechLocales.first : null;
  }

  @override
  Future<void> startListening({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(double level) onSoundLevel,
  }) async {
    listenedLocale = localeId;
    this.onResult = onResult;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {
    cancelled = true;
  }

  /// Simulates the user speaking [words] and the engine finishing.
  void say(String words) {
    onResult?.call(words, true);
  }
}

class FakeTts implements TextToSpeechService {
  FakeTts({this.canSpeak = true});

  bool canSpeak;
  final List<String> spoken = [];

  @override
  Future<bool> isLanguageAvailable(AppLanguage language) async => canSpeak;

  @override
  Future<bool> speak(
    String text, {
    required AppLanguage language,
    required double rate,
  }) async {
    if (!canSpeak) return false;
    spoken.add(text);
    return true;
  }

  @override
  Future<void> stop() async {}
}

class FakeLauncher implements AppLauncherService {
  FakeLauncher(this.result);

  LaunchStatus result;
  final List<AppId> launched = [];

  @override
  Future<LaunchStatus> launch(SupportedApp app) async {
    launched.add(app.id);
    return result;
  }
}

class FakePermissions implements PermissionService {
  FakePermissions(this.access);

  MicAccess access;

  @override
  Future<MicAccess> microphoneAccess() async => access;

  @override
  Future<MicAccess> requestMicrophone() async => access;

  @override
  Future<void> openSettings() async {}
}
