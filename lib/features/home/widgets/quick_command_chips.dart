import 'package:flutter/material.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/core/constants/supported_apps.dart';
import 'package:vocax/core/localization/response_texts.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/features/apps/app_visuals.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/supported_app.dart';

/// A small row of one-tap commands on the home screen.
class QuickCommandChips extends StatelessWidget {
  const QuickCommandChips({
    super.key,
    required this.assistant,
    required this.language,
  });

  final AssistantController assistant;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final texts = ResponseTexts(language);
    final apps = kSupportedApps.where((app) => app.id != AppId.settings);

    return Column(
      children: [
        Text(
          'Quick commands',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppTheme.mutedText(context),
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final app in apps)
              ActionChip(
                avatar: Icon(
                  visualFor(app.id).icon,
                  size: 18,
                  color: visualFor(app.id).color,
                ),
                label: Text(app.displayName),
                onPressed: () => assistant.submitText(texts.openPhrase(app)),
              ),
          ],
        ),
      ],
    );
  }
}
