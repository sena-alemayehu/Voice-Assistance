import 'package:flutter/material.dart';
import 'package:vocax/core/theme/app_colors.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/models/voice_state.dart';

/// One line of text that tells the user what Vocax is doing.
class StatusIndicator extends StatelessWidget {
  const StatusIndicator({
    super.key,
    required this.state,
    this.idleHint = 'Tap the mic and say “Hello Vocax”.',
  });

  final VoiceState state;
  final String idleHint;

  String get label {
    switch (state) {
      case VoiceState.idle:
        return idleHint;
      case VoiceState.listening:
        return 'Listening…';
      case VoiceState.processing:
        return 'Thinking…';
      case VoiceState.speaking:
        return 'Speaking… tap to stop';
      case VoiceState.error:
        return 'Tap the mic to try again';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isIdle = state == VoiceState.idle;
    final color = state == VoiceState.error
        ? scheme.error
        : isIdle
            ? AppTheme.mutedText(context)
            : AppColors.electricBlue;

    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isIdle) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: color,
                    fontWeight: isIdle ? FontWeight.w400 : FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
