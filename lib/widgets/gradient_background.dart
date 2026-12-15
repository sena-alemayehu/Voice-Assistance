import 'package:flutter/material.dart';
import 'package:vocax/core/theme/app_colors.dart';

/// The soft light-blue (or deep navy in dark mode) background behind screens.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [AppColors.darkTop, AppColors.darkBottom]
              : const [AppColors.lightTop, AppColors.lightBottom],
        ),
      ),
      child: SizedBox.expand(child: child),
    );
  }
}
