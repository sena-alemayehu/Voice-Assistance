import 'package:vocax/core/constants/supported_apps.dart';
import 'package:vocax/models/supported_app.dart';
import 'package:vocax/models/voice_command.dart';

/// Turns recognised speech into a [VoiceCommand].
///
/// SAFETY: this is a plain keyword matcher over a fixed list of apps. Speech
/// is never executed, never passed to a shell and never used to build an
/// Android intent. The worst a wrong guess can do is ask a question.
///
/// The parser understands English, Afaan Oromo and Amharic at the same time,
/// whichever language is selected, because speech engines often return
/// English app names.
class CommandParser {
  const CommandParser({this.apps = kSupportedApps});

  final List<SupportedApp> apps;

  // "open" / "launch" in English, Amharic and Afaan Oromo.
  static const List<String> _openVerbs = [
    'open',
    'launch',
    'ክፈት',
    'አስጀምር',
    'bani',
    'banuu',
  ];

  // Words ignored when working out which app name was said.
  static const Set<String> _fillerWords = {
    'please',
    'the',
    'app',
    'application',
    'for',
    'me',
    'my',
    'to',
    'naaf',
    'እባክህ',
    'እባክሽ',
    'እባክዎ',
  };

  static const List<String> _helpPhrases = [
    'help',
    'what can you do',
    'እርዳታ',
    'ርዳኝ',
    'gargaar',
    'gargaarsa',
  ];

  static const List<String> _greetingPhrases = [
    'hello',
    'hi',
    'hey',
    'good morning',
    'good afternoon',
    'good evening',
    'vocax',
    'ሰላም',
    'ሀሎ',
    'ጤና ይስጥልኝ',
    'akkam',
    'akkam jirta',
    'akkam bulte',
    'nagaa',
  ];

  static final RegExp _ethiopic = RegExp(r'[ሀ-፿]');

  /// Lower-cases, removes punctuation and collapses spaces.
  /// Letters of every script (including Ethiopic) are kept.
  static String normalize(String input) {
    final lower = input.toLowerCase();
    final withoutApostrophes = lower.replaceAll(RegExp(r"['’‘`]"), '');
    final lettersOnly = withoutApostrophes.replaceAll(
      RegExp(r'[^\p{L}\p{N}\s]', unicode: true),
      ' ',
    );
    return lettersOnly.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  VoiceCommand parse(String rawText) {
    final text = normalize(rawText);
    if (text.isEmpty) {
      return VoiceCommand(intent: CommandIntent.unknown, rawText: rawText);
    }

    final tokens = text.split(' ');
    final hasOpenVerb = tokens.any(_isOpenVerb);
    final matches = _matchApps(text);

    if (hasOpenVerb) {
      if (matches.length == 1) {
        return VoiceCommand(
          intent: CommandIntent.openApp,
          rawText: rawText,
          app: matches.first,
        );
      }
      if (matches.length > 1) {
        return VoiceCommand(
          intent: CommandIntent.multipleApps,
          rawText: rawText,
          candidates: matches,
        );
      }
      final remainder = tokens
          .where((t) => !_isOpenVerb(t) && !_fillerWords.contains(t))
          .join(' ');
      if (remainder.isEmpty) {
        return VoiceCommand(
          intent: CommandIntent.missingApp,
          rawText: rawText,
        );
      }
      return VoiceCommand(
        intent: CommandIntent.unsupportedApp,
        rawText: rawText,
        spokenName: remainder,
      );
    }

    if (_matchesAnyPhrase(text, _helpPhrases)) {
      return VoiceCommand(intent: CommandIntent.help, rawText: rawText);
    }

    if (_matchesAnyPhrase(text, _greetingPhrases)) {
      return VoiceCommand(intent: CommandIntent.greeting, rawText: rawText);
    }

    if (matches.length == 1) {
      return VoiceCommand(
        intent: CommandIntent.appWithoutAction,
        rawText: rawText,
        app: matches.first,
      );
    }

    return VoiceCommand(intent: CommandIntent.unknown, rawText: rawText);
  }

  bool _isOpenVerb(String token) {
    for (final verb in _openVerbs) {
      if (_ethiopic.hasMatch(verb)) {
        if (token.startsWith(verb)) return true;
      } else if (token == verb) {
        return true;
      }
    }
    return false;
  }

  List<SupportedApp> _matchApps(String text) {
    return [
      for (final app in apps)
        if (app.aliases.any((alias) => _containsPhrase(text, alias))) app,
    ];
  }

  static bool _matchesAnyPhrase(String text, List<String> phrases) {
    return phrases.any((phrase) => _containsPhrase(text, phrase));
  }

  static bool _containsPhrase(String text, String phrase) {
    if (_ethiopic.hasMatch(phrase)) return text.contains(phrase);
    return ' $text '.contains(' $phrase ');
  }
}
