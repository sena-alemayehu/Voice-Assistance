import 'package:flutter/material.dart';
import 'package:vocax/core/theme/app_colors.dart';
import 'package:vocax/models/voice_state.dart';

/// The big round button in the middle of the home screen.
///
/// What it shows depends on [state]:
/// idle/error -> mic, listening -> stop, processing -> spinner,
/// speaking -> "stop speaking".
class MicrophoneButton extends StatefulWidget {
  const MicrophoneButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.size = 96,
  });

  final VoiceState state;
  final VoidCallback onPressed;

  /// Diameter of the solid button. The glow rings are drawn around it.
  final double size;

  @override
  State<MicrophoneButton> createState() => _MicrophoneButtonState();
}

class _MicrophoneButtonState extends State<MicrophoneButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(MicrophoneButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _syncAnimation();
  }

  void _syncAnimation() {
    final active = widget.state == VoiceState.listening ||
        widget.state == VoiceState.speaking;
    if (active) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String get _label {
    switch (widget.state) {
      case VoiceState.listening:
        return 'Stop listening';
      case VoiceState.processing:
        return 'Working on it';
      case VoiceState.speaking:
        return 'Stop speaking';
      case VoiceState.idle:
      case VoiceState.error:
        return 'Tap to speak';
    }
  }

  Widget _icon() {
    switch (widget.state) {
      case VoiceState.listening:
        return const Icon(Icons.stop_rounded, color: Colors.white, size: 46);
      case VoiceState.processing:
        return const SizedBox(
          width: 34,
          height: 34,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: Colors.white,
          ),
        );
      case VoiceState.speaking:
        return const Icon(
          Icons.volume_off_rounded,
          color: Colors.white,
          size: 44,
        );
      case VoiceState.idle:
      case VoiceState.error:
        return const Icon(Icons.mic_rounded, color: Colors.white, size: 46);
    }
  }

  Widget _ring(double diameter, double opacity) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.electricBlue.withValues(alpha: opacity),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return Semantics(
      button: true,
      label: _label,
      child: GestureDetector(
        onTap: widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: size * 1.9,
          height: size * 1.9,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = _pulse.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  _ring(size * (1.55 + 0.3 * t), 0.12 * (1 - t) + 0.04),
                  _ring(size * 1.28, 0.14),
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.brandGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.electricBlue.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(child: _icon()),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
