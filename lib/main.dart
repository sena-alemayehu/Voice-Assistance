import 'package:flutter/material.dart';
import 'package:vocax/app.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PreferencesService.create();
  runApp(VocaxApp(settings: SettingsController(prefs)));
}
