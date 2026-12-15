/// The languages Vocax can listen to and reply in.
///
/// `speechLocales` / `ttsLocales` are the locale ids we *prefer*. Whether the
/// phone actually supports them is checked at runtime - Vocax never assumes.
enum AppLanguage {
  english(
    code: 'en',
    englishName: 'English',
    nativeName: 'English',
    shortLabel: 'EN',
    speechLocales: ['en_US', 'en_GB', 'en'],
    ttsLocales: ['en-US', 'en-GB', 'en'],
  ),
  afaanOromo(
    code: 'om',
    englishName: 'Afaan Oromo',
    nativeName: 'Afaan Oromoo',
    shortLabel: 'OM',
    speechLocales: ['om_ET', 'om'],
    ttsLocales: ['om-ET', 'om'],
  ),
  amharic(
    code: 'am',
    englishName: 'Amharic',
    nativeName: 'አማርኛ',
    shortLabel: 'AM',
    speechLocales: ['am_ET', 'am'],
    ttsLocales: ['am-ET', 'am'],
  );

  const AppLanguage({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.shortLabel,
    required this.speechLocales,
    required this.ttsLocales,
  });

  /// ISO 639-1 language code, also used when saving the preference.
  final String code;
  final String englishName;
  final String nativeName;
  final String shortLabel;
  final List<String> speechLocales;
  final List<String> ttsLocales;

  /// Returns the language for a saved [code], or English if unknown.
  static AppLanguage fromCode(String? code) {
    for (final language in AppLanguage.values) {
      if (language.code == code) return language;
    }
    return AppLanguage.english;
  }
}
