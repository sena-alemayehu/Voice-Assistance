import 'package:flutter/material.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/constants/supported_apps.dart';
import 'package:vocax/core/localization/response_texts.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/features/apps/app_visuals.dart';
import 'package:vocax/models/supported_app.dart';
import 'package:vocax/widgets/vocax_card.dart';

/// Quick commands: every app Vocax can open, as a tappable card.
/// Tapping runs the same command as saying it out loud.
class AppsScreen extends StatelessWidget {
  const AppsScreen({
    super.key,
    required this.settings,
    required this.assistant,
    required this.onCommandRun,
  });

  final SettingsController settings;
  final AssistantController assistant;

  /// Called after a card is tapped, so the shell can show the Home tab
  /// where the reply appears.
  final VoidCallback onCommandRun;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final texts = ResponseTexts(settings.language);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text(
                'Apps',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap a card, or say the command out loud.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.mutedText(context),
                ),
              ),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.72,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final app in kSupportedApps)
                    _AppCard(
                      app: app,
                      command: texts.openPhrase(app),
                      onTap: () {
                        assistant.submitText(texts.openPhrase(app));
                        onCommandRun();
                      },
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard({
    required this.app,
    required this.command,
    required this.onTap,
  });

  final SupportedApp app;
  final String command;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visual = visualFor(app.id);

    return Semantics(
      button: true,
      label: command,
      child: VocaxCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: visual.color.withValues(alpha: 0.14),
              ),
              child: Icon(visual.icon, color: visual.color, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              app.displayName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '“$command”',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.mutedText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}