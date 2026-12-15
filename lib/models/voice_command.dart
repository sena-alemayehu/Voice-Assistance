import 'package:vocax/models/supported_app.dart';

/// What Vocax understood from a sentence.
enum CommandIntent {
  /// "Open YouTube" - exactly one supported app was named.
  openApp,

  /// "Hello" and similar.
  greeting,

  /// "Help", "What can you do".
  help,

  /// "Open" with no app name - we must ask which app.
  missingApp,

  /// "Open Instagram" - an app we do not support.
  unsupportedApp,

  /// "Open YouTube and Telegram" - more than one app named.
  multipleApps,

  /// Just "YouTube" with no action word - we ask for clarification.
  appWithoutAction,

  /// Anything else.
  unknown,
}

class VoiceCommand {
  const VoiceCommand({
    required this.intent,
    required this.rawText,
    this.app,
    this.spokenName,
    this.candidates = const [],
  });

  final CommandIntent intent;

  /// Exactly what was heard.
  final String rawText;

  /// The matched app (for [CommandIntent.openApp] and
  /// [CommandIntent.appWithoutAction]).
  final SupportedApp? app;

  /// The unsupported app name the user said (for
  /// [CommandIntent.unsupportedApp]).
  final String? spokenName;

  /// All matched apps (for [CommandIntent.multipleApps]).
  final List<SupportedApp> candidates;
}
