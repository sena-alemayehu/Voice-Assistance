import 'package:flutter/material.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/constants/app_constants.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/features/splash/screens/splash_screen.dart';
import 'package:vocax/services/app_launcher_service.dart';
import 'package:vocax/services/permission_service.dart';
import 'package:vocax/services/speech_recognition_service.dart';
import 'package:vocax/services/text_to_speech_service.dart';

/// The root widget: themes, and the first screen.
class VocaxApp extends StatefulWidget {
  const VocaxApp({super.key, required this.settings, this.assistant});

  final SettingsController settings;

  /// Pass a ready-made controller in tests. In the real app this is `null`
  /// and Vocax builds one that uses the phone's real services.
  final AssistantController? assistant;

  @override
  State<VocaxApp> createState() => _VocaxAppState();
}

class _VocaxAppState extends State<VocaxApp> {
  late final AssistantController _assistant = widget.assistant ??
      AssistantController(
        settings: widget.settings,
        speech: DeviceSpeechRecognitionService(),
        tts: DeviceTextToSpeechService(),
        launcher: MethodChannelAppLauncherService(),
        permissions: DevicePermissionService(),
      );

  @override
  void dispose() {
    if (widget.assistant == null) _assistant.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.settings.themeMode,
          home: SplashScreen(
            settings: widget.settings,
            assistant: _assistant,
          ),
        );
      },
    );
  }
}
