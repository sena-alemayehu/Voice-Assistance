import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/localization/response_texts.dart';
import 'package:vocax/core/utils/locale_resolver.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/services/preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppLanguage', () {
    test('has exactly English, Afaan Oromo and Amharic', () {
      expect(
        AppLanguage.values.map((l) => l.code).toList(),
        ['en', 'om', 'am'],
      );
    });

    test('fromCode finds a language and falls back to English', () {
      expect(AppLanguage.fromCode('am'), AppLanguage.amharic);
      expect(AppLanguage.fromCode('om'), AppLanguage.afaanOromo);
      expect(AppLanguage.fromCode('xx'), AppLanguage.english);
      expect(AppLanguage.fromCode(null), AppLanguage.english);
    });
  });

  group('LocaleResolver', () {
    test('picks the preferred locale', () {
      expect(
        LocaleResolver.resolveSpeechLocale(
          AppLanguage.amharic,
          ['en_US', 'am_ET', 'fr_FR'],
        ),
        'am_ET',
      );
    });

    test('accepts dashes and different case', () {
      expect(
        LocaleResolver.resolveSpeechLocale(AppLanguage.english, ['en-GB']),
        'en-GB',
      );
    });

    test('falls back to any locale of the same language', () {
      expect(
        LocaleResolver.resolveSpeechLocale(AppLanguage.english, ['en_AU']),
        'en_AU',
      );
    });

    test('returns null when the phone does not support the language', () {
      expect(
        LocaleResolver.resolveSpeechLocale(
          AppLanguage.afaanOromo,
          ['en_US', 'am_ET', 'fr_FR'],
        ),
        isNull,
      );
    });

    test('does not confuse similar prefixes', () {
      expect(
        LocaleResolver.resolveSpeechLocale(AppLanguage.amharic, ['ams_XX']),
        isNull,
      );
    });
  });

  group('ResponseTexts', () {
    test('every reply exists in every language', () {
      for (final language in AppLanguage.values) {
        final texts = ResponseTexts(language);
        expect(texts.greeting, isNotEmpty);
        expect(texts.notUnderstood, isNotEmpty);
        expect(texts.help, isNotEmpty);
        expect(texts.askWhichApp, isNotEmpty);
        expect(texts.unsupportedApp('Instagram'), contains('Instagram'));
      }
    });

    test('replies differ between languages', () {
      final english = ResponseTexts(AppLanguage.english).greeting;
      final oromo = ResponseTexts(AppLanguage.afaanOromo).greeting;
      final amharic = ResponseTexts(AppLanguage.amharic).greeting;
      expect({english, oromo, amharic}.length, 3);
    });
  });

  group('Saved settings', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('defaults', () async {
      final settings = SettingsController(await PreferencesService.create());
      expect(settings.language, AppLanguage.english);
      expect(settings.voiceOutput, isTrue);
      expect(settings.speechRate, 0.5);
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.onboarded, isFalse);
    });

    test('language is saved and restored', () async {
      final first = SettingsController(await PreferencesService.create());
      await first.setLanguage(AppLanguage.amharic);

      final second = SettingsController(await PreferencesService.create());
      expect(second.language, AppLanguage.amharic);
    });

    test('voice, speed, theme and onboarding are saved and restored', () async {
      final first = SettingsController(await PreferencesService.create());
      await first.setVoiceOutput(false);
      await first.setSpeechRate(0.7);
      await first.setThemeMode(ThemeMode.dark);
      await first.markOnboarded();

      final second = SettingsController(await PreferencesService.create());
      expect(second.voiceOutput, isFalse);
      expect(second.speechRate, 0.7);
      expect(second.themeMode, ThemeMode.dark);
      expect(second.onboarded, isTrue);
    });

    test('listeners are told when the language changes', () async {
      final settings = SettingsController(await PreferencesService.create());
      var notified = 0;
      settings.addListener(() => notified++);
      await settings.setLanguage(AppLanguage.afaanOromo);
      await settings.setLanguage(AppLanguage.afaanOromo); // no change
      expect(notified, 1);
    });
  });
}
