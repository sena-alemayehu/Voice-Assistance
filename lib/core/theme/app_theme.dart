import 'package:flutter/material.dart';
import 'package:vocax/core/theme/app_colors.dart';

/// Material 3 light and dark themes for Vocax.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.electricBlue,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.electricBlue,
      secondary: AppColors.purple,
      surface: isDark ? AppColors.darkSurface : Colors.white,
      onSurface: isDark ? Colors.white : AppColors.navy,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );

    return base.copyWith(
      scaffoldBackgroundColor:
          isDark ? AppColors.darkBottom : AppColors.lightBottom,
      textTheme: base.textTheme.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        indicatorColor: AppColors.electricBlue.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
        height: 68,
      ),
    );
  }

  /// A softer text colour for secondary text.
  static Color mutedText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.mutedDark
        : AppColors.mutedLight;
  }
}
