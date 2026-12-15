import 'package:flutter/material.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/services/preferences_service.dart';

/// Holds the user's settings in memory, saves them on the phone and tells the
/// UI when something changes.
class SettingsController extends ChangeNotifier {
  SettingsController(PreferencesService prefs)
      : _prefs = prefs,
        _language = prefs.language,
        _voiceOutput = prefs.voiceOutput,
        _speechRate = prefs.speechRate,
        _themeMode = prefs.themeMode,
        _onboarded = prefs.onboarded;

  final PreferencesService _prefs;

  AppLanguage _language;
  bool _voiceOutput;
  double _speechRate;
  ThemeMode _themeMode;
  bool _onboarded;

  AppLanguage get language => _language;
  bool get voiceOutput => _voiceOutput;
  double get speechRate => _speechRate;
  ThemeMode get themeMode => _themeMode;
  bool get onboarded => _onboarded;

  Future<void> setLanguage(AppLanguage value) async {
    if (value == _language) return;
    _language = value;
    notifyListeners();
    await _prefs.setLanguage(value);
  }

  Future<void> setVoiceOutput(bool value) async {
    if (value == _voiceOutput) return;
    _voiceOutput = value;
    notifyListeners();
    await _prefs.setVoiceOutput(value);
  }

  Future<void> setSpeechRate(double value) async {
    final rate = value.clamp(0.1, 1.0).toDouble();
    if (rate == _speechRate) return;
    _speechRate = rate;
    notifyListeners();
    await _prefs.setSpeechRate(rate);
  }

  Future<void> setThemeMode(ThemeMode value) async {
    if (value == _themeMode) return;
    _themeMode = value;
    notifyListeners();
    await _prefs.setThemeMode(value);
  }

  Future<void> markOnboarded() async {
    if (_onboarded) return;
    _onboarded = true;
    notifyListeners();
    await _prefs.setOnboarded(true);
  }
}
