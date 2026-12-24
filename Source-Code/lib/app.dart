import 'package:flutter/material.dart';

import 'screens/alerts_screen.dart';
import 'screens/guides_screen.dart';
import 'screens/home_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sos_screen.dart';
import 'state/safora_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_shell.dart';

/// Root widget for Safora configuring Material 3 themes and adaptive navigation.
class SaforaApp extends StatefulWidget {
  const SaforaApp({super.key, required this.controller});

  final SaforaController controller;

  @override
  State<SaforaApp> createState() => _SaforaAppState();
}

class _SaforaAppState extends State<SaforaApp> {
  int _currentIndex = 0;

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        return MaterialApp(
          title: 'Safora — Safety Progress & Disaster Management',
          debugShowCheckedModeBanner: false,
          theme: SaforaTheme.light(),
          darkTheme: SaforaTheme.dark(),
          themeMode: controller.profile.themePreference.themeMode,
          home: Builder(
            builder: (navContext) {
              final destinations = <SaforaDestination>[
                const SaforaDestination(
                  label: 'Home',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                ),
                const SaforaDestination(
                  label: 'Progress',
                  icon: Icons.checklist_outlined,
                  selectedIcon: Icons.checklist_rounded,
                ),
                SaforaDestination(
                  label: 'Alerts',
                  icon: Icons.notifications_outlined,
                  selectedIcon: Icons.notifications_rounded,
                  badgeCount: controller.unreadAlertsCount,
                ),
                const SaforaDestination(
                  label: 'Guides',
                  icon: Icons.menu_book_outlined,
                  selectedIcon: Icons.menu_book_rounded,
                ),
                const SaforaDestination(
                  label: 'SOS',
                  icon: Icons.sos_outlined,
                  selectedIcon: Icons.sos_rounded,
                ),
              ];

              final pages = <Widget>[
                HomeScreen(
                  controller: controller,
                  onNavigateTab: (index) =>
                      setState(() => _currentIndex = index),
                  onOpenSettings: () => _openSettings(navContext),
                ),
                ProgressScreen(controller: controller),
                AlertsScreen(controller: controller),
                GuidesScreen(controller: controller),
                SosScreen(
                  controller: controller,
                  onOpenSettings: () => _openSettings(navContext),
                ),
              ];

              return ResponsiveShell(
                currentIndex: _currentIndex,
                onSelected: (index) => setState(() => _currentIndex = index),
                destinations: destinations,
                body: IndexedStack(
                  index: _currentIndex,
                  children: pages,
                ),
              );
            },
          ),
        );
      },
    );
  }
}
