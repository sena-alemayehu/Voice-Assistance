import 'package:flutter_test/flutter_test.dart';
import 'package:vocax/core/constants/supported_apps.dart';
import 'package:vocax/core/localization/response_texts.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/supported_app.dart';
import 'package:vocax/models/voice_command.dart';
import 'package:vocax/services/command_parser.dart';

void main() {
  const parser = CommandParser();

  VoiceCommand parse(String text) => parser.parse(text);

  group('open commands in English', () {
    final cases = <String, AppId>{
      'Open YouTube.': AppId.youtube,
      'open telegram': AppId.telegram,
      'Open WhatsApp': AppId.whatsapp,
      'Open Chrome!': AppId.chrome,
      'Open Settings': AppId.settings,
      'Open Google Maps': AppId.maps,
      'please open the youtube app': AppId.youtube,
      'Launch Chrome': AppId.chrome,
      'open you tube': AppId.youtube,
    };

    cases.forEach((text, expected) {
      test('"$text" opens $expected', () {
        final command = parse(text);
        expect(command.intent, CommandIntent.openApp);
        expect(command.app?.id, expected);
      });
    });
  });

  group('open commands in Amharic and Afaan Oromo', () {
    test('Amharic: YouTube', () {
      final command = parse('ዩቲዩብ ክፈት');
      expect(command.intent, CommandIntent.openApp);
      expect(command.app?.id, AppId.youtube);
    });

    test('Amharic: Telegram with a polite suffix', () {
      final command = parse('ቴሌግራምን ክፈትልኝ');
      expect(command.intent, CommandIntent.openApp);
      expect(command.app?.id, AppId.telegram);
    });

    test('Afaan Oromo: verb after the app name', () {
      final command = parse('YouTube bani');
      expect(command.intent, CommandIntent.openApp);
      expect(command.app?.id, AppId.youtube);
    });

    test('Afaan Oromo: Google Maps', () {
      final command = parse('Google Maps bani');
      expect(command.intent, CommandIntent.openApp);
      expect(command.app?.id, AppId.maps);
    });
  });

  group('clarification and safety', () {
    test('an app that is not supported is not opened', () {
      final command = parse('Open Instagram');
      expect(command.intent, CommandIntent.unsupportedApp);
      expect(command.spokenName, 'instagram');
      expect(command.app, isNull);
    });

    test('"open" alone asks which app', () {
      expect(parse('open').intent, CommandIntent.missingApp);
      expect(parse('Open the app please').intent, CommandIntent.missingApp);
    });

    test('two apps in one sentence asks which one', () {
      final command = parse('open youtube and telegram');
      expect(command.intent, CommandIntent.multipleApps);
      expect(command.candidates.length, 2);
    });

    test('an app name without an action asks for confirmation', () {
      final command = parse('YouTube');
      expect(command.intent, CommandIntent.appWithoutAction);
      expect(command.app?.id, AppId.youtube);
    });

    test('shell-like text is never treated as an app command', () {
      for (final text in [
        'rm -rf /',
        'sudo reboot now',
        'call mom',
        'send a message to john',
      ]) {
        final command = parse(text);
        expect(command.intent, CommandIntent.unknown, reason: text);
        expect(command.app, isNull, reason: text);
      }
    });

    test('empty text is unknown', () {
      expect(parse('').intent, CommandIntent.unknown);
      expect(parse('   ').intent, CommandIntent.unknown);
    });
  });

  group('greetings and help', () {
    test('greetings in all three languages', () {
      expect(parse('Hello').intent, CommandIntent.greeting);
      expect(parse('hello vocax').intent, CommandIntent.greeting);
      expect(parse('ሰላም').intent, CommandIntent.greeting);
      expect(parse('Akkam!').intent, CommandIntent.greeting);
    });

    test('help', () {
      expect(parse('help').intent, CommandIntent.help);
      expect(parse('what can you do').intent, CommandIntent.help);
    });

    test('unrelated sentences are unknown', () {
      expect(parse("what's the weather like").intent, CommandIntent.unknown);
    });
  });

  group('normalize', () {
    test('lower-cases and strips punctuation', () {
      expect(CommandParser.normalize('  Open,   YouTube!! '), 'open youtube');
    });

    test('keeps Ethiopic letters and drops the Ethiopic full stop', () {
      expect(CommandParser.normalize('ዩቲዩብ ክፈት።'), 'ዩቲዩብ ክፈት');
    });

    test('removes apostrophes inside words', () {
      expect(CommandParser.normalize("qindaa'ina"), 'qindaaina');
    });
  });

  group('app cards use the same parser as speech', () {
    for (final language in AppLanguage.values) {
      for (final app in kSupportedApps) {
        test('${language.englishName}: ${app.displayName}', () {
          final phrase = ResponseTexts(language).openPhrase(app);
          final command = parse(phrase);
          expect(command.intent, CommandIntent.openApp, reason: phrase);
          expect(command.app?.id, app.id, reason: phrase);
        });
      }
    }
  });
}
