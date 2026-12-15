import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/constants/app_constants.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/features/shell/main_shell.dart';
import 'package:vocax/widgets/gradient_background.dart';
import 'package:vocax/widgets/gradient_button.dart';
import 'package:vocax/widgets/vocax_logo.dart';

/// Opening screen: animated logo, name and tagline.
///
/// The first time Vocax is opened it waits for "Get Started". After that it
/// goes straight to the app after a short moment.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.settings,
    required this.assistant,
  });

  final SettingsController settings;
  final AssistantController assistant;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _scale = Tween<double>(begin: 0.8, end: 1.0)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

  Timer? _autoContinue;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    if (widget.settings.onboarded) {
      _autoContinue = Timer(const Duration(milliseconds: 1800), _continue);
    }
  }

  @override
  void dispose() {
    _autoContinue?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _getStarted() async {
    await widget.settings.markOnboarded();
    _continue();
  }

  void _continue() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => MainShell(
          settings: widget.settings,
          assistant: widget.assistant,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = AppTheme.mutedText(context);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: const VocaxLogo(size: 170),
                  ),
                ),
                const SizedBox(height: 36),
                FadeTransition(
                  opacity: _fade,
                  child: Column(
                    children: [
                      Text(
                        AppConstants.appName,
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        AppConstants.tagline,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        AppConstants.description,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: muted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 4),
                if (!widget.settings.onboarded)
                  FadeTransition(
                    opacity: _fade,
                    child: GradientButton(
                      label: 'Get Started',
                      onPressed: _getStarted,
                    ),
                  )
                else
                  const SizedBox(height: 68),
                const SizedBox(height: 18),
                Text(
                  AppConstants.copyright,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
