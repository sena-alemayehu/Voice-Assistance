import 'package:vocax/models/app_language.dart';

/// Picks the speech-recognition locale to use from what the phone offers.
///
/// This is what stops Vocax from "pretending" a language works: if the phone
/// has no matching locale, this returns `null` and the UI explains it.
class LocaleResolver {
  LocaleResolver._();

  /// Returns one of [available] (exactly as the phone spelled it) that matches
  /// [language], or `null` if the phone has none.
  ///
  /// Preference order: our preferred ids (e.g. `am_ET`), then any locale whose
  /// language part matches (e.g. `am_XX`).
  static String? resolveSpeechLocale(
    AppLanguage language,
    Iterable<String> available,
  ) {
    final ids = available.toList();

    for (final preferred in language.speechLocales) {
      for (final id in ids) {
        if (_normalize(id) == _normalize(preferred)) return id;
      }
    }

    for (final id in ids) {
      final languagePart = _normalize(id).split('_').first;
      if (languagePart == language.code) return id;
    }

    return null;
  }

  static String _normalize(String id) => id.replaceAll('-', '_').toLowerCase();
}
