/// Microphone permission, simplified for the UI.
enum MicAccess {
  granted,

  /// Not allowed yet (or denied once) - we can still ask.
  denied,

  /// Blocked - only the Android settings screen can allow it now.
  permanentlyDenied,
}
