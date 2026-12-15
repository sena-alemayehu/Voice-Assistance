import 'package:vocax/core/constants/supported_apps.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/supported_app.dart';

/// Everything Vocax *says* (and shows as its reply), in the selected language.
///
/// Screen labels and system/error notices are English only in version 1.
/// The Afaan Oromo and Amharic wording below should be reviewed by a native
/// speaker before release.
class ResponseTexts {
  const ResponseTexts(this.language);

  final AppLanguage language;

  String _pick({required String en, required String om, required String am}) {
    switch (language) {
      case AppLanguage.english:
        return en;
      case AppLanguage.afaanOromo:
        return om;
      case AppLanguage.amharic:
        return am;
    }
  }

  String get greeting => _pick(
        en: 'Hello! How can I help you?',
        om: "Akkam! Akkamitti si gargaaruu danda'a?",
        am: 'ሰላም! እንዴት ልረዳዎት እችላለሁ?',
      );

  /// Short hint shown on the home screen under the greeting.
  String get tryHint => _pick(
        en: 'Try: “Open YouTube”, “Open Telegram” or “Open Google Maps”.',
        om: 'Yaali: “YouTube bani”, “Telegram bani” yookaan “Google Maps bani”.',
        am: 'ይሞክሩ፦ “ዩቲዩብ ክፈት”፣ “ቴሌግራም ክፈት” ወይም “ጉግል ካርታ ክፈት”።',
      );

  String opening(SupportedApp app) => _pick(
        en: 'Opening ${app.displayName}.',
        om: '${app.displayName} banaa jira.',
        am: '${app.displayName}ን እከፍታለሁ።',
      );

  String notInstalled(SupportedApp app) => _pick(
        en: "${app.displayName} isn't installed on this phone.",
        om: '${app.displayName} bilbila kana irratti hin buufamne.',
        am: '${app.displayName} በዚህ ስልክ ላይ አልተጫነም።',
      );

  String openFailed(SupportedApp app) => _pick(
        en: "I couldn't open ${app.displayName}. Please try again.",
        om: "${app.displayName} banuu hin dandeenye. Maaloo irra deebi'ii yaali.",
        am: '${app.displayName}ን መክፈት አልቻልኩም። እባክዎ እንደገና ይሞክሩ።',
      );

  String get notUnderstood => _pick(
        en: "I couldn't understand that command.",
        om: 'Ajaja sana hin hubanne.',
        am: 'ያንን ትእዛዝ አልተረዳሁም።',
      );

  String get help => _pick(
        en: 'I can open ${_appNames()}. Try saying: Open YouTube.',
        om: "${_appNames()} banuu nan danda'a. Fakkeenyaaf: YouTube bani jedhi.",
        am: '${_appNames()}ን መክፈት እችላለሁ። ለምሳሌ፦ ዩቲዩብ ክፈት ይበሉ።',
      );

  String get askWhichApp => _pick(
        en: 'Which app would you like me to open?',
        om: 'Appii kam banuu?',
        am: 'የትኛውን መተግበሪያ ልክፈት?',
      );

  String unsupportedApp(String spokenName) => _pick(
        en: "I can't open $spokenName yet. I can open ${_appNames()}.",
        om: "$spokenName amma banuu hin danda'u. ${_appNames()} nan banuu danda'a.",
        am: '$spokenNameን ገና መክፈት አልችልም። ${_appNames()}ን መክፈት እችላለሁ።',
      );

  String multipleApps(List<SupportedApp> apps) {
    final names = apps.map((a) => a.displayName).join(', ');
    return _pick(
      en: 'I heard more than one app: $names. Which one should I open?',
      om: "Appii tokkoo ol dhaga'eera: $names. Isa kam banuu?",
      am: 'ከአንድ በላይ መተግበሪያ ሰምቻለሁ፦ $names። የትኛውን ልክፈት?',
    );
  }

  String didYouMean(SupportedApp app) => _pick(
        en: 'Did you mean “Open ${app.displayName}”? Say it that way and I will open it.',
        om: '“${app.displayName} bani” jechuu feetaniree? Akkas yoo jette nan bana.',
        am: '“${app.displayName} ክፈት” ማለትዎ ነው? እንዲህ ሲሉ እከፍተዋለሁ።',
      );

  /// The sentence shown as "You said" when an app card is tapped.
  /// It is parsed by the same command parser as real speech.
  String openPhrase(SupportedApp app) => _pick(
        en: 'Open ${app.displayName}',
        om: '${app.displayName} bani',
        am: '${app.displayName} ክፈት',
      );

  String _appNames() {
    final names = kSupportedApps.map((a) => a.displayName).toList();
    final last = names.removeLast();
    final joiner = _pick(en: ' and ', om: ' fi ', am: ' እና ');
    return '${names.join(', ')}$joiner$last';
  }
}
