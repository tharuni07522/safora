import 'package:flutter/material.dart';

import 'screens/admin_screen.dart';
import 'screens/guides_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/safety_ops_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sos_screen.dart';
import 'screens/splash_screen.dart';
import 'state/safora_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/global_search_sheet.dart';
import 'widgets/loading_overlay.dart';
import 'widgets/responsive_shell.dart';

/// Root widget for Safora configuring Material 3 themes, splash intro,
/// authentication gate, role-based navigation, and named routes.
class SaforaApp extends StatefulWidget {
  const SaforaApp({
    super.key,
    required this.controller,
    this.showSplash = true,
  });

  final SaforaController controller;
  final bool showSplash;

  @override
  State<SaforaApp> createState() => _SaforaAppState();
}

class _SaforaAppState extends State<SaforaApp> {
  int _currentIndex = 0;
  late bool _showingSplash;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/settings'),
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  void _openSearch(BuildContext context) {
    showGlobalSearchSheet(
      context: context,
      controller: widget.controller,
      onNavigateTab: (index) {
        if (mounted) {
          setState(() => _currentIndex = index);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;

        return MaterialApp(
          title: 'Safora — Safety Management System',
          debugShowCheckedModeBanner: false,
          theme: SaforaTheme.light(),
          darkTheme: SaforaTheme.dark(),
          themeMode: controller.profile.themePreference.themeMode,
          routes: <String, WidgetBuilder>{
            '/login': (_) => LoginScreen(controller: controller),
            '/settings': (_) => SettingsScreen(controller: controller),
          },
          home: Builder(
            builder: (navContext) {
              if (_showingSplash) {
                return SplashScreen(
                  key: const ValueKey<String>('safora-splash'),
                  onFinished: () {
                    if (mounted) {
                      setState(() => _showingSplash = false);
                    }
                  },
                );
              }

              if (!controller.initialized) {
                return const Scaffold(
                  body: SaforaLoadingOverlay(
                    label: 'Initializing Safora workspace...',
                  ),
                );
              }

              if (!controller.isAuthenticated) {
                return LoginScreen(
                  key: const ValueKey<String>('safora-login'),
                  controller: controller,
                );
              }

              final destinations = <SaforaDestination>[
                const SaforaDestination(
                  label: 'Dashboard',
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard_rounded,
                ),
                const SaforaDestination(
                  label: 'Projects',
                  icon: Icons.folder_special_outlined,
                  selectedIcon: Icons.folder_special_rounded,
                ),
                SaforaDestination(
                  label: 'Safety Ops',
                  icon: Icons.health_and_safety_outlined,
                  selectedIcon: Icons.health_and_safety_rounded,
                  badgeCount: controller.unreadAlertsCount,
                ),
                const SaforaDestination(
                  label: 'Readiness',
                  icon: Icons.checklist_outlined,
                  selectedIcon: Icons.checklist_rounded,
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
                if (controller.isAdmin)
                  const SaforaDestination(
                    label: 'Admin',
                    icon: Icons.admin_panel_settings_outlined,
                    selectedIcon: Icons.admin_panel_settings_rounded,
                  ),
              ];

              final pages = <Widget>[
                HomeScreen(
                  controller: controller,
                  onNavigateTab: (index) =>
                      setState(() => _currentIndex = index),
                  onOpenSettings: () => _openSettings(navContext),
                  onOpenSearch: () => _openSearch(navContext),
                ),
                ProjectsScreen(
                  controller: controller,
                  onOpenSearch: () => _openSearch(navContext),
                ),
                SafetyOpsScreen(
                  controller: controller,
                  onOpenSearch: () => _openSearch(navContext),
                ),
                ProgressScreen(controller: controller),
                GuidesScreen(controller: controller),
                SosScreen(
                  controller: controller,
                  onOpenSettings: () => _openSettings(navContext),
                ),
                if (controller.isAdmin)
                  AdminScreen(
                    controller: controller,
                    onNavigateTab: (index) =>
                        setState(() => _currentIndex = index),
                  ),
              ];

              final safeIndex = _currentIndex.clamp(0, pages.length - 1);

              return ResponsiveShell(
                key: const ValueKey<String>('safora-main-shell'),
                currentIndex: safeIndex,
                onSelected: (index) => setState(() => _currentIndex = index),
                destinations: destinations,
                body: IndexedStack(
                  index: safeIndex,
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
