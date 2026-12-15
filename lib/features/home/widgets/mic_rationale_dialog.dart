import 'package:flutter/material.dart';

/// Explains *why* Vocax needs the microphone before Android asks.
/// Returns `true` if the user agrees to continue.
Future<bool> showMicrophoneRationale(BuildContext context) async {
  final agreed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.mic_rounded),
        title: const Text('Microphone access'),
        content: const Text(
          'Vocax uses the microphone only while you are talking to it (after '
          'you tap the mic) to turn your voice into text.\n\n'
          'Vocax does not record or save audio. To recognise speech, your '
          "phone's speech service (usually Google) may process the audio "
          'online.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Continue'),
          ),
        ],
      );
    },
  );
  return agreed ?? false;
}
