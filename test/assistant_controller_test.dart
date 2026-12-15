import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/constants/supported_apps.dart';
import 'package:vocax/core/localization/response_texts.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/launch_status.dart';
import 'package:vocax/models/mic_access.dart';
import 'package:vocax/models/supported_app.dart';
import 'package:vocax/models/voice_state.dart';
import 'package:vocax/services/preferences_service.dart';
import 'package:vocax/services/speech_recognition_service.dart';

import 'helpers/fakes.dart';

/// Everything a test needs, wired together with fakes.
class Rig {
  Rig._(this.settings, this.speech, this.tts, this.launcher, this.controller);

  final SettingsController settings;
  final FakeSpeech speech;
  final FakeTts tts;
  final FakeLauncher launcher;
  final AssistantController controller;

  static Future<Rig> create({
    Set<AppLanguage> speechLanguages = const {AppLanguage.english},
    bool speechAvailable = true,
    bool canSpeak = true,
    LaunchStatus launchResult = LaunchStatus.launched,
    MicAccess mic = MicAccess.granted,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(await PreferencesService.create());
    final speech = FakeSpeech(
      available: speechAvailable,
      locales: speechLanguages,
    );
    final tts = FakeTts(canSpeak: canSpeak);
    final launcher = FakeLauncher(launchResult);
    final controller = AssistantController(
      settings: settings,
      speech: speech,
      tts: tts,
      launcher: launcher,
      permissions: FakePermissions(mic),
    );
    return Rig._(settings, speech, tts, launcher, controller);
  }
}

SupportedApp appById(AppId id) => kSupportedApps.firstWhere((a) => a.id == id);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('speaking "Open YouTube" opens it and replies aloud', () async {
    final rig = await Rig.create();

    await rig.controller.startListening();
    expect(rig.controller.state, VoiceState.listening);
    expect(rig.speech.listenedLocale, 'en_US');

    rig.speech.say('Open YouTube');
    await pumpEventQueue();

    expect(rig.controller.recognizedText, 'Open YouTube');
    expect(rig.launcher.launched, [AppId.youtube]);
    expect(rig.controller.responseText, 'Opening YouTube.');
    expect(rig.tts.spoken, ['Opening YouTube.']);
    expect(rig.controller.state, VoiceState.idle);
    expect(rig.controller.errorMessage, isNull);
  });

  test('reports an app that is not installed', () async {
    final rig = await Rig.create(launchResult: LaunchStatus.notInstalled);

    await rig.controller.submitText('Open Telegram');

    expect(rig.launcher.launched, [AppId.telegram]);
    expect(rig.controller.responseText, "Telegram isn't installed on this phone.");
  });

  test('reports an app that fails to open', () async {
    final rig = await Rig.create(launchResult: LaunchStatus.failed);

    await rig.controller.submitText('Open Chrome');

    expect(
      rig.controller.responseText,
      ResponseTexts(AppLanguage.english).openFailed(appById(AppId.chrome)),
    );
  });

  test('an unsupported app is not opened', () async {
    final rig = await Rig.create();

    await rig.controller.submitText('Open Instagram');

    expect(rig.launcher.launched, isEmpty);
    expect(rig.controller.responseText, contains("can't open instagram"));
  });

  test('an unclear command opens nothing and says so', () async {
    final rig = await Rig.create();

    await rig.controller.submitText('blah blah');

    expect(rig.launcher.launched, isEmpty);
    expect(rig.controller.responseText, "I couldn't understand that command.");
  });

  test('replies in the selected language', () async {
    final rig = await Rig.create();
    await rig.settings.setLanguage(AppLanguage.amharic);

    await rig.controller.submitText('ዩቲዩብ ክፈት');

    expect(
      rig.controller.responseText,
      ResponseTexts(AppLanguage.amharic).opening(appById(AppId.youtube)),
    );
    expect(rig.launcher.launched, [AppId.youtube]);
  });

  test('a language the phone cannot recognise gives a clear fallback', () async {
    final rig = await Rig.create(); // phone only knows English
    await rig.settings.setLanguage(AppLanguage.afaanOromo);

    await rig.controller.startListening();

    expect(rig.controller.state, VoiceState.error);
    expect(rig.controller.errorMessage, contains('Afaan Oromo'));
    expect(rig.controller.canSwitchToEnglish, isTrue);
    expect(rig.speech.listenedLocale, isNull);

    await rig.controller.switchToEnglish();
    expect(rig.controller.state, VoiceState.idle);
    expect(rig.controller.errorMessage, isNull);
  });

  test('works when speech recognition is missing from the phone', () async {
    final rig = await Rig.create(speechAvailable: false);

    await rig.controller.startListening();

    expect(rig.controller.state, VoiceState.error);
    expect(rig.controller.errorMessage, contains("isn't available"));
  });

  test('denied microphone does not crash and explains what to do', () async {
    final rig = await Rig.create(mic: MicAccess.denied);

    await rig.controller.startListening();

    expect(rig.controller.state, VoiceState.error);
    expect(rig.controller.needsAppSettings, isFalse);
    expect(rig.speech.listenedLocale, isNull);
  });

  test('blocked microphone offers the Android settings shortcut', () async {
    final rig = await Rig.create(mic: MicAccess.permanentlyDenied);

    await rig.controller.startListening();

    expect(rig.controller.state, VoiceState.error);
    expect(rig.controller.needsAppSettings, isTrue);
  });

  test('silence ends in a friendly message', () async {
    final rig = await Rig.create();

    await rig.controller.startListening();
    rig.speech.onStatus?.call('done');
    await pumpEventQueue();

    expect(rig.controller.state, VoiceState.error);
    expect(rig.controller.errorMessage, contains("didn't hear"));
  });

  test('network and language errors from the engine are explained', () async {
    final rig = await Rig.create();

    await rig.controller.startListening();
    rig.speech.onError?.call(const SpeechError('error_network'));
    await pumpEventQueue();

    expect(rig.controller.state, VoiceState.error);
    expect(rig.controller.errorMessage, contains('internet'));
  });

  test('voice output off shows the reply without speaking', () async {
    final rig = await Rig.create();
    await rig.settings.setVoiceOutput(false);

    await rig.controller.submitText('Hello');

    expect(rig.controller.responseText, 'Hello! How can I help you?');
    expect(rig.tts.spoken, isEmpty);
    expect(rig.controller.state, VoiceState.idle);
  });

  test('no text-to-speech voice means text only, with a note', () async {
    final rig = await Rig.create(canSpeak: false);

    await rig.controller.submitText('Hello');

    expect(rig.controller.responseText, 'Hello! How can I help you?');
    expect(rig.controller.notice, isNotNull);
    expect(rig.controller.state, VoiceState.idle);
  });

  test('capabilities report what the phone supports', () async {
    final rig = await Rig.create(
      speechLanguages: {AppLanguage.english, AppLanguage.amharic},
      canSpeak: false,
    );

    final caps = await rig.controller.checkCapabilities();

    expect(caps.micAccess, MicAccess.granted);
    expect(caps.speechServiceAvailable, isTrue);
    expect(caps.speechLanguages[AppLanguage.amharic], isTrue);
    expect(caps.speechLanguages[AppLanguage.afaanOromo], isFalse);
    expect(caps.voiceLanguages[AppLanguage.english], isFalse);
  });

  test('capabilities stay unknown until the microphone is allowed', () async {
    final rig = await Rig.create(mic: MicAccess.denied);

    final caps = await rig.controller.checkCapabilities();

    expect(caps.speechServiceAvailable, isNull);
    expect(caps.speechLanguages, isEmpty);
  });
}
