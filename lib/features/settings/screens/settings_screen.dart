import 'package:flutter/material.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/core/constants/app_constants.dart';
import 'package:vocax/core/theme/app_colors.dart';
import 'package:vocax/core/theme/app_theme.dart';
import 'package:vocax/features/language/screens/language_screen.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/device_capabilities.dart';
import 'package:vocax/models/mic_access.dart';
import 'package:vocax/widgets/vocax_card.dart';
import 'package:vocax/widgets/vocax_logo.dart';

/// Settings. Every control here does something real.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.assistant,
  });

  final SettingsController settings;
  final AssistantController assistant;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  DeviceCapabilities? _capabilities;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may have changed permissions in Android Settings.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (_checking) return;
    setState(() => _checking = true);
    final result = await widget.assistant.checkCapabilities();
    if (!mounted) return;
    setState(() {
      _capabilities = result;
      _checking = false;
    });
  }

  Future<void> _onMicAction(MicAccess access) async {
    if (access == MicAccess.permanentlyDenied) {
      await widget.assistant.openAppSettings();
    } else {
      await widget.assistant.requestMicrophone();
      await _refresh();
    }
  }

  Future<void> _previewVoice() async {
    final messenger = ScaffoldMessenger.of(context);
    final spoke = await widget.assistant.previewVoice();
    if (!spoke) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            "This phone can't speak ${widget.settings.language.englishName}. "
            'No text-to-speech voice is installed for it.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListenableBuilder(
        listenable: widget.settings,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text(
                'Settings',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              _section('Language'),
              _languageCard(context),
              const SizedBox(height: 20),
              _section('Voice'),
              _voiceCard(context),
              const SizedBox(height: 20),
              _section('Appearance'),
              _themeCard(context),
              const SizedBox(height: 20),
              _section('Permissions and speech services'),
              _servicesCard(context),
              const SizedBox(height: 20),
              _section('About'),
              _aboutCard(context),
            ],
          );
        },
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.mutedText(context),
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _languageCard(BuildContext context) {
    final language = widget.settings.language;
    return VocaxCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LanguageScreen(settings: widget.settings),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.language_rounded),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferred language',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  language.nativeName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedText(context),
                      ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  Widget _voiceCard(BuildContext context) {
    final theme = Theme.of(context);
    final settings = widget.settings;
    final rate = settings.speechRate;
    final rateLabel = rate < 0.4
        ? 'Slow'
        : rate < 0.6
            ? 'Normal'
            : 'Fast';

    return VocaxCard(
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Voice output'),
            subtitle: const Text('Vocax speaks its replies aloud'),
            value: settings.voiceOutput,
            onChanged: settings.setVoiceOutput,
          ),
          const Divider(height: 24),
          Row(
            children: [
              Text('Speech rate', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                rateLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.electricBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider(
            value: rate.clamp(0.25, 0.75).toDouble(),
            min: 0.25,
            max: 0.75,
            divisions: 10,
            label: rateLabel,
            onChanged: settings.setSpeechRate,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _previewVoice,
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Preview voice'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeCard(BuildContext context) {
    return VocaxCard(
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.system,
              label: Text('System'),
              icon: Icon(Icons.brightness_auto_rounded),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              label: Text('Light'),
              icon: Icon(Icons.light_mode_rounded),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text('Dark'),
              icon: Icon(Icons.dark_mode_rounded),
            ),
          ],
          selected: {widget.settings.themeMode},
          onSelectionChanged: (selection) =>
              widget.settings.setThemeMode(selection.first),
        ),
      ),
    );
  }

  Widget _servicesCard(BuildContext context) {
    final theme = Theme.of(context);
    final caps = _capabilities;

    if (caps == null) {
      return const VocaxCard(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final micText = switch (caps.micAccess) {
      MicAccess.granted => 'Allowed',
      MicAccess.denied => 'Not allowed yet',
      MicAccess.permanentlyDenied => 'Blocked in Android Settings',
    };

    final speechText = switch (caps.speechServiceAvailable) {
      true => 'Available',
      false => 'Not available. Install or enable Google speech services.',
      null => 'Allow the microphone to check',
    };

    return VocaxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mic_rounded),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Microphone', style: theme.textTheme.titleMedium),
                    Text(
                      micText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedText(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (caps.micAccess != MicAccess.granted)
                FilledButton.tonal(
                  onPressed: () => _onMicAction(caps.micAccess),
                  child: Text(
                    caps.micAccess == MicAccess.permanentlyDenied
                        ? 'Open settings'
                        : 'Allow',
                  ),
                ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              const Icon(Icons.hearing_rounded),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Speech recognition',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      speechText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedText(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          for (final language in AppLanguage.values)
            _languageSupportRow(context, language, caps),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _checking ? null : _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Check again'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageSupportRow(
    BuildContext context,
    AppLanguage language,
    DeviceCapabilities caps,
  ) {
    final theme = Theme.of(context);
    final heard = caps.speechLanguages[language];
    final spoken = caps.voiceLanguages[language];

    String yesNo(bool? value) {
      if (value == null) return 'unknown';
      return value ? 'yes' : 'no';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(language.englishName, style: theme.textTheme.bodyLarge),
          ),
          Text(
            'Hears: ${yesNo(heard)}   Speaks: ${yesNo(spoken)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.mutedText(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutCard(BuildContext context) {
    final theme = Theme.of(context);
    return VocaxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const VocaxLogoBadge(size: 56),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      AppConstants.tagline,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedText(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Version ${AppConstants.version}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Vocax does not record or store your voice, and it collects no '
            'personal information. It only opens the apps on its built-in '
            'list.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.mutedText(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppConstants.copyright,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.mutedText(context),
            ),
          ),
        ],
      ),
    );
  }
}
