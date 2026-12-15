import 'package:flutter/material.dart';
import 'package:vocax/core/theme/app_colors.dart';

/// The Vocax mark: a rising and falling voice waveform in the brand gradient.
class VocaxLogo extends StatelessWidget {
  const VocaxLogo({super.key, this.size = 120});

  /// Width of the mark. Height is proportional.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Vocax logo',
      child: SizedBox(
        width: size,
        height: size * 0.72,
        child: const CustomPaint(painter: _LogoPainter()),
      ),
    );
  }
}

/// The logo on a dark rounded square, like the app icon.
class VocaxLogoBadge extends StatelessWidget {
  const VocaxLogoBadge({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1226), Color(0xFF1A2250)],
        ),
      ),
      alignment: Alignment.center,
      child: VocaxLogo(size: size * 0.62),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  static const List<double> _heights = [0.28, 0.5, 0.78, 1.0, 0.62, 0.42, 0.24];

  @override
  void paint(Canvas canvas, Size size) {
    final count = _heights.length;
    final barWidth = size.width / (count * 2 - 1);

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.cyan, AppColors.electricBlue, AppColors.purple],
      ).createShader(Offset.zero & size);

    for (var i = 0; i < count; i++) {
      final barHeight = size.height * _heights[i];
      final left = i * barWidth * 2;
      final top = (size.height - barHeight) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barWidth, barHeight),
          Radius.circular(barWidth / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
