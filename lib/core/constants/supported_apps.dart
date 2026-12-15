import 'package:vocax/models/supported_app.dart';

/// The complete, controlled list of apps Vocax may open.
///
/// IMPORTANT: `tool/setup_android.py` reads the package names (the quoted
/// strings that contain dots) from this file to build the Android `<queries>`
/// block and the native allow-list. Add new apps here and they flow through.
///
/// Aliases are lower-case with no punctuation. Latin aliases match whole
/// words; Amharic (Ethiopic script) aliases match anywhere in the sentence
/// because suffixes attach to words.
const List<SupportedApp> kSupportedApps = [
  SupportedApp(
    id: AppId.youtube,
    displayName: 'YouTube',
    packages: ['com.google.android.youtube'],
    aliases: ['youtube', 'you tube', 'ዩቲዩብ', 'ዩትዩብ'],
  ),
  SupportedApp(
    id: AppId.telegram,
    displayName: 'Telegram',
    packages: ['org.telegram.messenger', 'org.telegram.messenger.web'],
    aliases: ['telegram', 'tele gram', 'ቴሌግራም', 'ተሌግራም'],
  ),
  SupportedApp(
    id: AppId.whatsapp,
    displayName: 'WhatsApp',
    packages: ['com.whatsapp'],
    aliases: ['whatsapp', 'whats app', 'ዋትስአፕ', 'ዋትስ አፕ', 'ዋትሳፕ'],
  ),
  SupportedApp(
    id: AppId.chrome,
    displayName: 'Chrome',
    packages: ['com.android.chrome'],
    aliases: ['chrome', 'google chrome', 'ክሮም', 'ጉግል ክሮም'],
  ),
  SupportedApp(
    id: AppId.maps,
    displayName: 'Google Maps',
    packages: ['com.google.android.apps.maps'],
    aliases: [
      'google maps',
      'maps',
      'map',
      'ጉግል ካርታ',
      'ጎግል ካርታ',
      'ካርታ',
      'kaartaa',
    ],
  ),
  SupportedApp(
    id: AppId.settings,
    displayName: 'Settings',
    packages: [],
    aliases: ['settings', 'setting', 'ቅንብሮች', 'ቅንብር', 'qindaaina'],
  ),
];
