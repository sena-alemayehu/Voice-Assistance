/// Identifiers for the apps Vocax is allowed to open.
enum AppId { youtube, telegram, whatsapp, chrome, settings, maps }

/// One entry in the controlled list of apps Vocax can open.
///
/// Vocax only ever launches the Android packages listed here - it never
/// launches anything else, and never runs commands taken from speech.
class SupportedApp {
  const SupportedApp({
    required this.id,
    required this.displayName,
    required this.packages,
    required this.aliases,
  });

  final AppId id;

  /// Name shown on screen and spoken in replies.
  final String displayName;

  /// Android package names, tried in order. Empty for the system Settings
  /// screen, which is opened with a dedicated Android action instead.
  final List<String> packages;

  /// Words that identify this app in a spoken command. They must already be
  /// lower-case with no punctuation (the parser normalises speech the same way).
  final List<String> aliases;
}
