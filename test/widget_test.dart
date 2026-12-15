import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vocax/app.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/models/app_language.dart';
import 'package:vocax/models/launch_status.dart';
import 'package:vocax/models/mic_access.dart';
import 'package:vocax/models/supported_app.dart';
import 'package:vocax/models/voice_state.dart';
import 'package:vocax/services/preferences_service.dart';
import 'package:vocax/widgets/microphone_button.dart';
import 'package:vocax/widgets/status_indicator.dart';

import 'helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget wrap(Widget child) {
    return MaterialApp(home: Scaffold(body: Center(child: child)));
  }

  group('MicrophoneButton', () {
    testWidgets('shows a mic when idle and reports taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          MicrophoneButton(state: VoiceState.idle, onPressed: () => taps++),
        ),
      );

      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
      await tester.tap(find.byType(MicrophoneButton));
      expect(taps, 1);
    });

    testWidgets('shows stop while listening', (tester) async {
      await tester.pumpWidget(
        wrap(MicrophoneButton(state: VoiceState.listening, onPressed: () {})),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
      expect(find.byIcon(Icons.mic_rounded), findsNothing);
    });

    testWidgets('shows a spinner while processing', (tester) async {
      await tester.pumpWidget(
        wrap(MicrophoneButton(state: VoiceState.processing, onPressed: () {})),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows stop-speaking while speaking', (tester) async {
      await tester.pumpWidget(
        wrap(MicrophoneButton(state: VoiceState.speaking, onPressed: () {})),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
    });
  });

  group('StatusIndicator', () {
    testWidgets('describes each state', (tester) async {
      final expected = <VoiceState, String>{
        VoiceState.listening: 'Listening…',
        VoiceState.processing: 'Thinking…',
        VoiceState.speaking: 'Speaking… tap to stop',
        VoiceState.error: 'Tap the mic to try again',
      };

      for (final entry in expected.entries) {
        await tester.pumpWidget(wrap(StatusIndicator(state: entry.key)));
        expect(find.text(entry.value), findsOneWidget);
      }
    });
  });

  testWidgets('the app starts, opens Home and runs a command from Apps',
      (tester) async {
    // A typical phone: 360 x 780 logical pixels.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(await PreferencesService.create());
    final launcher = FakeLauncher(LaunchStatus.launched);
    final assistant = AssistantController(
      settings: settings,
      speech: FakeSpeech(locales: {AppLanguage.english}),
      tts: FakeTts(),
      launcher: launcher,
      permissions: FakePermissions(MicAccess.granted),
    );

    await tester.pumpWidget(VocaxApp(settings: settings, assistant: assistant));
    await tester.pump(const Duration(milliseconds: 1200));

    // Splash screen, first launch.
    expect(find.text('Vocax'), findsOneWidget);
    expect(find.text('Your Voice. Your World.'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Home screen.
    expect(find.text('Hello! How can I help you?'), findsOneWidget);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
    expect(settings.onboarded, isTrue);

    // Apps tab -> tap YouTube.
    await tester.tap(find.text('Apps'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('YouTube'));
    await tester.pumpAndSettle();

    expect(launcher.launched, [AppId.youtube]);
    expect(assistant.responseText, 'Opening YouTube.');

    assistant.dispose();
  });
}
