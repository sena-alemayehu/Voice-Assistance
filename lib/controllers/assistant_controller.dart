import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/localization/response_texts.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/device_capabilities.dart';
import 'package:vocax/models/launch_status.dart';
import 'package:vocax/models/mic_access.dart';
import 'package:vocax/models/supported_app.dart';
import 'package:vocax/models/voice_command.dart';
import 'package:vocax/models/voice_state.dart';
import 'package:vocax/services/app_launcher_service.dart';
import 'package:vocax/services/command_parser.dart';
import 'package:vocax/services/permission_service.dart';
import 'package:vocax/services/speech_recognition_service.dart';
import 'package:vocax/services/text_to_speech_service.dart';

/// The brain of the home screen.
///
/// Flow: tap mic -> listening -> processing (parse the command, run it) ->
/// speaking the reply -> idle. The UI only reads the values exposed here and
/// calls the public methods; all the logic lives in this class and the
/// services, so it can be tested without a phone.
class AssistantController extends ChangeNotifier {
  AssistantController({
    required SettingsController settings,
    required SpeechRecognitionService speech,
    required TextToSpeechService tts,
    required AppLauncherService launcher,
    required PermissionService permissions,
    CommandParser parser = const CommandParser(),
  })  : _settings = settings,
        _speech = speech,
        _tts = tts,
        _launcher = launcher,
        _permissions = permissions,
        _parser = parser,
        _lastLanguage = settings.language {
    _settings.addListener(_onSettingsChanged);
  }

  final SettingsController _settings;
  final SpeechRecognitionService _speech;
  final TextToSpeechService _tts;
  final AppLauncherService _launcher;
  final PermissionService _permissions;
  final CommandParser _parser;

  /// 0..1 microphone loudness while listening. Drives the waveform.
  final ValueNotifier<double> soundLevel = ValueNotifier<double>(0);

  VoiceState _state = VoiceState.idle;
  String _recognizedText = '';
  String _responseText = '';
  String? _errorMessage;
  String? _notice;
  bool _canSwitchToEnglish = false;
  bool _needsAppSettings = false;

  AppLanguage _lastLanguage;
  bool _sessionHandled = true;
  int _speakToken = 0;
  Timer? _stopTimer;
  bool _disposed = false;

  VoiceState get state => _state;

  /// What the user said (or the command from a tapped card).
  String get recognizedText => _recognizedText;

  /// What Vocax replied.
  String get responseText => _responseText;

  /// A problem message to show, or `null`.
  String? get errorMessage => _errorMessage;

  /// A gentle note (for example "no voice installed - showing text only").
  String? get notice => _notice;

  /// `true` when the error can be fixed by switching to English.
  bool get canSwitchToEnglish => _canSwitchToEnglish;

  /// `true` when the error can only be fixed in Android's app settings.
  bool get needsAppSettings => _needsAppSettings;

  AppLanguage get language => _settings.language;

  // ---------------------------------------------------------------------------
  // Public actions
  // ---------------------------------------------------------------------------

  Future<MicAccess> micAccess() => _permissions.microphoneAccess();

  Future<MicAccess> requestMicrophone() => _permissions.requestMicrophone();

  Future<void> openAppSettings() => _permissions.openSettings();

  /// Starts listening. Handles permission, availability and unsupported
  /// languages, and reports any problem through [errorMessage].
  Future<void> startListening() async {
    if (_state == VoiceState.listening || _state == VoiceState.processing) {
      return;
    }
    if (_state == VoiceState.speaking) await stopSpeaking();

    _clearMessages();
    _recognizedText = '';
    _responseText = '';

    var access = await _permissions.microphoneAccess();
    if (access != MicAccess.granted) {
      access = await _permissions.requestMicrophone();
    }
    if (access != MicAccess.granted) {
      _fail(
        access == MicAccess.permanentlyDenied
            ? 'Microphone access is blocked. Allow it in Android Settings '
                'to talk to Vocax.'
            : 'Vocax needs the microphone to hear you. Tap the mic again '
                'and choose Allow.',
        needsAppSettings: access == MicAccess.permanentlyDenied,
      );
      return;
    }

    final ready = await _initializeSpeech();
    if (!ready) {
      _fail(
        "Speech recognition isn't available on this phone. Make sure Google "
        'speech services (or another speech recognition service) is '
        'installed and enabled.',
      );
      return;
    }

    final selected = language;
    final localeId = _speech.resolveLocale(selected);
    if (localeId == null) {
      _fail(
        "Speech recognition for ${selected.englishName} isn't available on "
        'this phone. You can switch to English, or tap an app in the Apps '
        'tab to run commands without speaking.',
        canSwitchToEnglish: selected != AppLanguage.english,
      );
      return;
    }

    _sessionHandled = false;
    _state = VoiceState.listening;
    _notify();

    try {
      await _speech.startListening(
        localeId: localeId,
        onResult: _onSpeechResult,
        onSoundLevel: _setSoundLevel,
      );
    } catch (_) {
      _sessionHandled = true;
      _fail('Vocax could not start listening. Please try again.');
    }
  }

  /// Stops listening and processes what was heard so far.
  Future<void> stopListening() async {
    if (_state != VoiceState.listening) return;
    try {
      await _speech.stop();
    } catch (_) {
      // The safety timer below still finishes the session.
    }
    _stopTimer?.cancel();
    _stopTimer = Timer(const Duration(seconds: 3), () {
      if (_state == VoiceState.listening) _finishListening();
    });
  }

  /// Stops speaking immediately.
  Future<void> stopSpeaking() async {
    _speakToken++;
    await _tts.stop();
    if (_state == VoiceState.speaking) {
      _state = VoiceState.idle;
      _notify();
    }
  }

  /// What the microphone button does while Vocax is busy.
  Future<void> interrupt() async {
    if (_state == VoiceState.listening) {
      await stopListening();
    } else if (_state == VoiceState.speaking) {
      await stopSpeaking();
    }
  }

  /// Runs a command without speech (quick-command chips and app cards).
  Future<void> submitText(String text) async {
    if (_state == VoiceState.processing) return;
    if (_state == VoiceState.listening) {
      _sessionHandled = true;
      _stopTimer?.cancel();
      await _speech.cancel();
    }
    if (_state == VoiceState.speaking) await stopSpeaking();

    _setSoundLevel(0);
    _clearMessages();
    _responseText = '';
    _recognizedText = text;
    _notify();
    await _process(text);
  }

  /// Plays a sample reply with the current language and speed (Settings).
  /// Returns `false` if the phone could not speak it.
  Future<bool> previewVoice() async {
    if (_state == VoiceState.listening || _state == VoiceState.processing) {
      return true;
    }
    if (_state == VoiceState.speaking) await stopSpeaking();
    return _speak(ResponseTexts(language).greeting);
  }

  /// Switches to English after a "language not supported" problem.
  Future<void> switchToEnglish() => _settings.setLanguage(AppLanguage.english);

  /// What this phone supports (for the Settings screen).
  Future<DeviceCapabilities> checkCapabilities() async {
    final mic = await _permissions.microphoneAccess();

    bool? speechAvailable;
    final speechLanguages = <AppLanguage, bool>{};
    if (mic == MicAccess.granted) {
      speechAvailable = await _initializeSpeech();
      if (speechAvailable) {
        for (final lang in AppLanguage.values) {
          speechLanguages[lang] = _speech.resolveLocale(lang) != null;
        }
      }
    }

    final voiceLanguages = <AppLanguage, bool>{};
    for (final lang in AppLanguage.values) {
      voiceLanguages[lang] = await _tts.isLanguageAvailable(lang);
    }

    return DeviceCapabilities(
      micAccess: mic,
      speechServiceAvailable: speechAvailable,
      speechLanguages: speechLanguages,
      voiceLanguages: voiceLanguages,
    );
  }

  // ---------------------------------------------------------------------------
  // Speech callbacks
  // ---------------------------------------------------------------------------

  Future<bool> _initializeSpeech() {
    return _speech.initialize(onStatus: _onSpeechStatus, onError: _onSpeechError);
  }

  void _onSpeechResult(String words, bool isFinal) {
    if (_state != VoiceState.listening || _sessionHandled) return;
    _recognizedText = words;
    _notify();
    if (isFinal) _finishListening();
  }

  void _onSpeechStatus(String status) {
    // 'done' arrives after the final result, so it is the safe moment to wrap up.
    if (status == 'done' && _state == VoiceState.listening) {
      _finishListening();
    }
  }

  void _onSpeechError(SpeechError error) {
    if (_state != VoiceState.listening || _sessionHandled) return;
    _sessionHandled = true;
    _stopTimer?.cancel();

    switch (error.code) {
      case 'error_no_match':
      case 'error_speech_timeout':
        _fail("I didn't hear anything. Tap the mic and try again.");
      case 'error_language_not_supported':
      case 'error_language_unavailable':
        _fail(
          "Speech recognition for ${language.englishName} isn't available on "
          'this phone right now.',
          canSwitchToEnglish: language != AppLanguage.english,
        );
      case 'error_permission':
      case 'error_insufficient_permissions':
        _fail(
          'Vocax needs microphone permission to hear you.',
          needsAppSettings: true,
        );
      case 'error_network':
      case 'error_network_timeout':
      case 'error_server':
        _fail(
          'Speech recognition needs an internet connection for this '
          'language. Check your connection and try again.',
        );
      default:
        _fail('Speech recognition problem (${error.code}). Please try again.');
    }
  }

  void _finishListening() {
    if (_sessionHandled) return;
    _sessionHandled = true;
    _stopTimer?.cancel();
    _setSoundLevel(0);

    final heard = _recognizedText.trim();
    if (heard.isEmpty) {
      _fail("I didn't hear anything. Tap the mic and try again.");
    } else {
      unawaited(_process(heard));
    }
  }

  // ---------------------------------------------------------------------------
  // Understanding and answering
  // ---------------------------------------------------------------------------

  Future<void> _process(String text) async {
    _state = VoiceState.processing;
    _notify();

    final command = _parser.parse(text);
    final reply = await _replyTo(command);
    await _respond(reply);
  }

  Future<String> _replyTo(VoiceCommand command) async {
    final texts = ResponseTexts(language);
    switch (command.intent) {
      case CommandIntent.openApp:
        return _openApp(command.app!, texts);
      case CommandIntent.greeting:
        return texts.greeting;
      case CommandIntent.help:
        return texts.help;
      case CommandIntent.missingApp:
        return texts.askWhichApp;
      case CommandIntent.unsupportedApp:
        return texts.unsupportedApp(command.spokenName ?? '');
      case CommandIntent.multipleApps:
        return texts.multipleApps(command.candidates);
      case CommandIntent.appWithoutAction:
        return texts.didYouMean(command.app!);
      case CommandIntent.unknown:
        return texts.notUnderstood;
    }
  }

  Future<String> _openApp(SupportedApp app, ResponseTexts texts) async {
    final result = await _launcher.launch(app);
    switch (result) {
      case LaunchStatus.launched:
        return texts.opening(app);
      case LaunchStatus.notInstalled:
        return texts.notInstalled(app);
      case LaunchStatus.failed:
        return texts.openFailed(app);
    }
  }

  Future<void> _respond(String reply) async {
    _responseText = reply;
    if (!_settings.voiceOutput) {
      _state = VoiceState.idle;
      _notify();
      return;
    }
    await _speak(reply);
  }

  /// Speaks [text]. Returns `false` if the phone could not speak it.
  Future<bool> _speak(String text) async {
    final token = ++_speakToken;
    _state = VoiceState.speaking;
    _notify();

    final spoke = await _tts.speak(
      text,
      language: language,
      rate: _settings.speechRate,
    );

    // The user stopped the speech (or started something new) meanwhile.
    if (token != _speakToken) return spoke;

    if (!spoke) {
      _notice = "This phone can't speak ${language.englishName} (no "
          'text-to-speech voice is installed), so the reply is shown as '
          'text only.';
    }
    _state = VoiceState.idle;
    _notify();
    return spoke;
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _fail(
    String message, {
    bool canSwitchToEnglish = false,
    bool needsAppSettings = false,
  }) {
    _setSoundLevel(0);
    _state = VoiceState.error;
    _errorMessage = message;
    _canSwitchToEnglish = canSwitchToEnglish;
    _needsAppSettings = needsAppSettings;
    _notify();
  }

  void _clearMessages() {
    _errorMessage = null;
    _notice = null;
    _canSwitchToEnglish = false;
    _needsAppSettings = false;
    if (_state == VoiceState.error) _state = VoiceState.idle;
  }

  void _onSettingsChanged() {
    if (_settings.language == _lastLanguage) return;
    _lastLanguage = _settings.language;
    if (_state == VoiceState.error) {
      _clearMessages();
      _notify();
    }
  }

  void _setSoundLevel(double level) {
    if (!_disposed) soundLevel.value = level;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTimer?.cancel();
    _settings.removeListener(_onSettingsChanged);
    unawaited(_speech.cancel());
    soundLevel.dispose();
    super.dispose();
  }
}
