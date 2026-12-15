import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:vocax/core/utils/locale_resolver.dart';
import 'package:vocax/models/app_language.dart';

/// A speech-recognition problem, independent of the plugin.
class SpeechError {
  const SpeechError(this.code, {this.permanent = false});

  /// Android's error code, e.g. `error_no_match`, `error_network`.
  final String code;
  final bool permanent;
}

/// Speech-to-text. The interface lets tests use a fake.
abstract interface class SpeechRecognitionService {
  /// Prepares the recogniser. Returns `false` if the phone has no usable
  /// speech service. May trigger the microphone permission dialog.
  Future<bool> initialize({
    required void Function(String status) onStatus,
    required void Function(SpeechError error) onError,
  });

  /// The locale id to listen with for [language], or `null` if this phone
  /// cannot recognise it. Call after a successful [initialize].
  String? resolveLocale(AppLanguage language);

  Future<void> startListening({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(double level) onSoundLevel,
  });

  /// Stops listening and lets the engine deliver what it heard so far.
  Future<void> stop();

  /// Stops listening and throws away the result.
  Future<void> cancel();
}

/// Uses Android's built-in speech recogniser through `speech_to_text`.
/// Audio is not recorded or saved by Vocax.
class DeviceSpeechRecognitionService implements SpeechRecognitionService {
  final SpeechToText _speech = SpeechToText();

  bool _initialized = false;
  List<String> _localeIds = const [];
  void Function(String status)? _onStatus;
  void Function(SpeechError error)? _onError;

  @override
  Future<bool> initialize({
    required void Function(String status) onStatus,
    required void Function(SpeechError error) onError,
  }) async {
    _onStatus = onStatus;
    _onError = onError;
    if (_initialized) return true;

    try {
      _initialized = await _speech.initialize(
        onStatus: (status) => _onStatus?.call(status),
        onError: (SpeechRecognitionError error) =>
            _onError?.call(SpeechError(error.errorMsg, permanent: error.permanent)),
      );
      if (_initialized) {
        final locales = await _speech.locales();
        _localeIds = locales.map((locale) => locale.localeId).toList();
      }
    } catch (_) {
      _initialized = false;
    }
    return _initialized;
  }

  @override
  String? resolveLocale(AppLanguage language) {
    return LocaleResolver.resolveSpeechLocale(language, _localeIds);
  }

  @override
  Future<void> startListening({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(double level) onSoundLevel,
  }) async {
    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      onSoundLevelChange: (double level) {
        // Android reports roughly -2 (silence) to 10 (loud). Map to 0..1.
        onSoundLevel(((level + 2) / 12).clamp(0.0, 1.0).toDouble());
      },
      localeId: localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      ),
    );
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();
}
