import 'package:flutter/material.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/theme/app_colors.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/widgets/gradient_background.dart';
import 'package:vocax/widgets/vocax_card.dart';

/// Lets the user choose English, Afaan Oromo or Amharic. Saved on the phone.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key, required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: settings,
            builder: (context, _) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Language',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Vocax listens and replies in this language. Whether '
                      'your phone can recognise and speak it depends on the '
                      'speech services installed - you will see a clear '
                      'message if it cannot.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedText(context),
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final language in AppLanguage.values) ...[
                    _LanguageOption(
                      language: language,
                      selected: language == settings.language,
                      onTap: () async {
                        await settings.setLanguage(language);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      selected: selected,
      label: language.englishName,
      child: VocaxCard(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language.nativeName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    language.englishName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.mutedText(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.electricBlue : null,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
