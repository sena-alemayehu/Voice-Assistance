import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vocax/core/theme/app_colors.dart';

/// Animated bars that move while Vocax is listening or speaking.
///
/// While listening, [level] (0..1, the microphone loudness) makes the bars
/// react to the user's voice. When not [active] the bars rest flat.
class VoiceWaveform extends StatefulWidget {
  const VoiceWaveform({
    super.key,
    required this.active,
    required this.level,
    this.height = 56,
    this.barCount = 27,
  });

  final bool active;
  final ValueListenable<double> level;
  final double height;
  final int barCount;

  @override
  State<VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<VoiceWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(VoiceWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _syncAnimation();
  }

  void _syncAnimation() {
    if (widget.active) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: Listenable.merge([_controller, widget.level]),
          builder: (context, _) {
            return CustomPaint(
              painter: _WavePainter(
                phase: _controller.value,
                level: widget.level.value,
                active: widget.active,
                barCount: widget.barCount,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.phase,
    required this.level,
    required this.active,
    required this.barCount,
  });

  final double phase;
  final double level;
  final bool active;
  final int barCount;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / barCount;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = slot * 0.5
      ..shader = const LinearGradient(
        colors: [AppColors.cyan, AppColors.electricBlue, AppColors.purple],
      ).createShader(Offset.zero & size);

    final midY = size.height / 2;
    // Keep gentle motion even when the room is quiet.
    final strength = active ? 0.25 + 0.75 * level : 0.0;

    for (var i = 0; i < barCount; i++) {
      final x = slot * (i + 0.5);
      final envelope = math.sin(math.pi * (i + 0.5) / barCount);
      final wave = 0.5 + 0.5 * math.sin(phase * 2 * math.pi + i * 0.55);
      final fraction = 0.08 + 0.92 * envelope * wave * strength;
      final barHeight = size.height * fraction;
      canvas.drawLine(
        Offset(x, midY - barHeight / 2),
        Offset(x, midY + barHeight / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}
