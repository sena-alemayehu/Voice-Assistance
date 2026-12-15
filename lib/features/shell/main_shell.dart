import 'package:flutter/material.dart';
import 'package:vocax/controllers/assistant_controller.dart';
import 'package:vocax/controllers/settings_controller.dart';
import 'package:vocax/features/apps/screens/apps_screen.dart';
import 'package:vocax/features/home/screens/home_screen.dart';
import 'package:vocax/features/settings/screens/settings_screen.dart';
import 'package:vocax/widgets/gradient_background.dart';

/// The main frame: three tabs (Home, Apps, Settings) and the bottom bar.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.settings,
    required this.assistant,
  });

  final SettingsController settings;
  final AssistantController assistant;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              settings: widget.settings,
              assistant: widget.assistant,
            ),
            AppsScreen(
              settings: widget.settings,
              assistant: widget.assistant,
              onCommandRun: () => setState(() => _index = 0),
            ),
            SettingsScreen(
              settings: widget.settings,
              assistant: widget.assistant,
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.apps_outlined),
            selectedIcon: Icon(Icons.apps_rounded),
            label: 'Apps',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
