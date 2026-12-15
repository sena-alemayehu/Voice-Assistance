import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vocax/models/app_language.dart';

/// Saves the few simple settings Vocax needs on the phone. No database.
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const String _languageKey = 'language';
  static const String _voiceOutputKey = 'voice_output';
  static const String _speechRateKey = 'speech_rate';
  static const String _themeModeKey = 'theme_mode';
  static const String _onboardedKey = 'onboarded';

  static Future<PreferencesService> create() async {
    return PreferencesService(await SharedPreferences.getInstance());
  }

  AppLanguage get language =>
      AppLanguage.fromCode(_prefs.getString(_languageKey));

  bool get voiceOutput => _prefs.getBool(_voiceOutputKey) ?? true;

  /// Android TTS speech rate, 0.0 - 1.0. 0.5 is normal speed.
  double get speechRate => _prefs.getDouble(_speechRateKey) ?? 0.5;

  ThemeMode get themeMode {
    final saved = _prefs.getString(_themeModeKey);
    for (final mode in ThemeMode.values) {
      if (mode.name == saved) return mode;
    }
    return ThemeMode.system;
  }

  bool get onboarded => _prefs.getBool(_onboardedKey) ?? false;

  Future<void> setLanguage(AppLanguage value) async {
    await _prefs.setString(_languageKey, value.code);
  }

  Future<void> setVoiceOutput(bool value) async {
    await _prefs.setBool(_voiceOutputKey, value);
  }

  Future<void> setSpeechRate(double value) async {
    await _prefs.setDouble(_speechRateKey, value);
  }

  Future<void> setThemeMode(ThemeMode value) async {
    await _prefs.setString(_themeModeKey, value.name);
  }

  Future<void> setOnboarded(bool value) async {
    await _prefs.setBool(_onboardedKey, value);
  }
}
