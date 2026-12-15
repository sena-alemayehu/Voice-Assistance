import 'package:flutter_tts/flutter_tts.dart';
import 'package:vocax/models/app_language.dart';

/// Text-to-speech. The interface lets tests use a fake.
abstract interface class TextToSpeechService {
  /// Is a voice for [language] installed on this phone?
  Future<bool> isLanguageAvailable(AppLanguage language);

  /// Speaks [text] and completes when finished (or interrupted by [stop]).
  /// Returns `false` if it could not speak (no voice for [language], or an
  /// error) - the caller then shows the text only.
  Future<bool> speak(
    String text, {
    required AppLanguage language,
    required double rate,
  });

  Future<void> stop();
}

/// Uses Android's built-in text-to-speech engine through `flutter_tts`.
class DeviceTextToSpeechService implements TextToSpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) return;
    try {
      // Make `speak` complete only when the speech has finished.
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {
      // Not fatal: speech still works, just without completion tracking.
    }
    _configured = true;
  }

  /// The first TTS locale of [language] that the phone supports, or `null`.
  Future<String?> _availableLocale(AppLanguage language) async {
    for (final locale in language.ttsLocales) {
      try {
        final result = await _tts.isLanguageAvailable(locale);
        if (result == true || result == 1) return locale;
      } catch (_) {
        // Try the next locale.
      }
    }
    return null;
  }

  @override
  Future<bool> isLanguageAvailable(AppLanguage language) async {
    return (await _availableLocale(language)) != null;
  }

  @override
  Future<bool> speak(
    String text, {
    required AppLanguage language,
    required double rate,
  }) async {
    await _configure();
    final locale = await _availableLocale(language);
    if (locale == null) return false;

    try {
      await _tts.setLanguage(locale);
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(1.0);
      await _tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Nothing to stop.
    }
  }
}
