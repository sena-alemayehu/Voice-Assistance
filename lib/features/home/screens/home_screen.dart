import 'package:flutter/material.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/constants/app_constants.dart';
import 'package:vocax/core/localization/response_texts.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/features/home/widgets/conversation_cards.dart';
import 'package:vocax/features/home/widgets/mic_rationale_dialog.dart';
import 'package:vocax/features/home/widgets/quick_command_chips.dart';
import 'package:vocax/features/language/screens/language_screen.dart';
import 'package:vocax/models/mic_access.dart';
import 'package:vocax/models/voice_state.dart';
import 'package:vocax/widgets/microphone_button.dart';
import 'package:vocax/widgets/status_indicator.dart';
import 'package:vocax/widgets/vocax_logo.dart';
import 'package:vocax/widgets/voice_waveform.dart';

/// The main screen: greeting, conversation, waveform and the microphone.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.settings,
    required this.assistant,
  });

  final SettingsController settings;
  final AssistantController assistant;

  Future<void> _onMicPressed(BuildContext context) async {
    final state = assistant.state;

    if (state == VoiceState.listening || state == VoiceState.speaking) {
      await assistant.interrupt();
      return;
    }
    if (state == VoiceState.processing) return;

    // Explain why we need the microphone *before* Android asks.
    if (await assistant.micAccess() == MicAccess.denied) {
      if (!context.mounted) return;
      final agreed = await showMicrophoneRationale(context);
      if (!agreed) return;
    }
    await assistant.startListening();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([assistant, settings]),
        builder: (context, _) {
          final state = assistant.state;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _Header(settings: settings),
                Expanded(child: _Content(assistant: assistant, settings: settings)),
                VoiceWaveform(
                  active: state == VoiceState.listening ||
                      state == VoiceState.speaking,
                  level: assistant.soundLevel,
                ),
                const SizedBox(height: 8),
                StatusIndicator(state: state),
                MicrophoneButton(
                  state: state,
                  onPressed: () => _onMicPressed(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: 64,
      child: Row(
        children: [
          const VocaxLogo(size: 34),
          const SizedBox(width: 10),
          Text(
            AppConstants.appName,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          _LanguageChip(settings: settings),
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () => settings.setThemeMode(
              isDark ? ThemeMode.light : ThemeMode.dark,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: 'Language: ${settings.language.englishName}. Tap to change.',
      child: Material(
        color: theme.colorScheme.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LanguageScreen(settings: settings),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language_rounded, size: 20),
                const SizedBox(width: 6),
                Text(
                  settings.language.shortLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Icon(Icons.arrow_drop_down_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.assistant, required this.settings});

  final AssistantController assistant;
  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final texts = ResponseTexts(settings.language);

    final hasConversation = assistant.recognizedText.isNotEmpty ||
        assistant.responseText.isNotEmpty ||
        assistant.errorMessage != null;

    final children = <Widget>[];

    if (!hasConversation) {
      children.addAll([
        const VocaxLogo(size: 130),
        const SizedBox(height: 24),
        Text(
          AppConstants.tagline,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          texts.greeting,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          texts.tryHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.mutedText(context),
            height: 1.4,
          ),
        ),
      ]);
    } else {
      if (assistant.recognizedText.isNotEmpty) {
        children.add(
          MessageCard(
            label: 'You said',
            text: assistant.recognizedText,
            icon: Icons.person_rounded,
          ),
        );
      }
      if (assistant.responseText.isNotEmpty) {
        children
          ..add(const SizedBox(height: 14))
          ..add(
            MessageCard(
              label: AppConstants.appName,
              text: assistant.responseText,
              icon: Icons.graphic_eq_rounded,
              accent: true,
            ),
          );
      }
      final error = assistant.errorMessage;
      if (error != null) {
        children
          ..add(const SizedBox(height: 14))
          ..add(
            ProblemCard(
              message: error,
              actions: [
                if (assistant.canSwitchToEnglish)
                  FilledButton.tonal(
                    onPressed: assistant.switchToEnglish,
                    child: const Text('Use English'),
                  ),
                if (assistant.needsAppSettings)
                  FilledButton.tonal(
                    onPressed: assistant.openAppSettings,
                    child: const Text('Open app settings'),
                  ),
              ],
            ),
          );
      }
      final notice = assistant.notice;
      if (notice != null) {
        children
          ..add(const SizedBox(height: 12))
          ..add(NoticeLine(text: notice));
      }
    }

    children
      ..add(const SizedBox(height: 24))
      ..add(
        QuickCommandChips(assistant: assistant, language: settings.language),
      );

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in children)
                  child is VocaxLogo ? Center(child: child) : child,
              ],
            ),
          ),
        );
      },
    );
  }
}
