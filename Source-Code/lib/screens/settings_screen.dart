import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/safora_card.dart';

/// App settings screen for local profile, appearance mode, and data reset.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    this.onOpenAdmin,
  });

  final SaforaController controller;
  final VoidCallback? onOpenAdmin;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;

  SaforaController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: controller.profile.displayName);
    _areaController = TextEditingController(text: controller.profile.homeArea);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: <Widget>[
              Text(
                'Local Profile',
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SaforaCard(
                child: Column(
                  children: <Widget>[
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Display name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _areaController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Home area / city',
                        hintText: 'Included in SOS & I\'m Safe messages',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          controller.updateProfile(
                            displayName: _nameController.text,
                            homeArea: _areaController.text,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Profile saved offline'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save profile'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Administration',
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SaforaCard(
                onTap: widget.onOpenAdmin,
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.admin_panel_settings_outlined),
                  title: Text(
                    'Management workspace',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Review safety reports, readiness tasks, and action plans on this device.',
                  ),
                  trailing: Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Appearance',
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SaforaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Theme mode',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemePreference>(
                        segments: const <ButtonSegment<ThemePreference>>[
                          ButtonSegment<ThemePreference>(
                            value: ThemePreference.system,
                            label: Text('System'),
                            icon: Icon(Icons.brightness_auto_outlined),
                          ),
                          ButtonSegment<ThemePreference>(
                            value: ThemePreference.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment<ThemePreference>(
                            value: ThemePreference.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: <ThemePreference>{
                          controller.profile.themePreference,
                        },
                        onSelectionChanged: (selection) {
                          controller.updateProfile(
                            themePreference: selection.first,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (controller.currentUser != null) ...<Widget>[
                Text(
                  'Account & Access',
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SaforaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Color(
                              controller.currentUser!.avatarColorValue,
                            ),
                            backgroundImage:
                                controller.currentUser!.photoUrl.isNotEmpty
                                    ? NetworkImage(
                                        controller.currentUser!.photoUrl,
                                      )
                                    : null,
                            onBackgroundImageError:
                                controller.currentUser!.photoUrl.isNotEmpty
                                    ? (_, __) {}
                                    : null,
                            child: controller.currentUser!.photoUrl.isEmpty
                                ? Text(
                                    controller.currentUser!.initials,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  controller.currentUser!.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${controller.currentUser!.email} • ${controller.currentUser!.role.label}',
                                ),
                                Text(
                                  'Dept: ${controller.currentUser!.department}'
                                  '${controller.currentUser!.phone.isNotEmpty ? ' • ${controller.currentUser!.phone}' : ''}',
                                  style: textTheme.bodySmall,
                                ),
                                if (controller.sessionStartedAt != null)
                                  Text(
                                    'Session active since ${controller.sessionStartedAt!.toLocal().toString().substring(0, 16)}',
                                    style: textTheme.labelSmall,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () => _openEditAccountDialog(context),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Edit Profile & Photo'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                controller.logout();
                                Navigator.of(context).pop();
                              },
                              icon: const Icon(Icons.logout_rounded),
                              label: const Text('Sign Out'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Text(
                'About Safora',
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const SaforaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Safora — Safety Progress & Disaster Management',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text('Version 1.0.0 • Offline-first • No login required'),
                    SizedBox(height: 8),
                    Text(
                      'Your checklist, kit supplies, drills, contacts, and hazard reports stay stored locally on this device.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SaforaCard(
                color: SaforaTheme.criticalColor.withValues(alpha: 0.08),
                borderColor: SaforaTheme.criticalColor.withValues(alpha: 0.3),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.restart_alt_rounded,
                    color: SaforaTheme.criticalColor,
                  ),
                  title: const Text(
                    'Reset all local data',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: SaforaTheme.criticalColor,
                    ),
                  ),
                  subtitle: const Text(
                    'Restore starter checklists and clear saved contacts, reports, and check-ins.',
                  ),
                  onTap: () => _confirmReset(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openEditAccountDialog(BuildContext context) async {
    final user = controller.currentUser;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.name);
    final deptCtrl = TextEditingController(text: user.department);
    final phoneCtrl = TextEditingController(text: user.phone);
    final photoCtrl = TextEditingController(text: user.photoUrl);
    var selectedColor = user.avatarColorValue;
    const palette = <int>[
      0xFF0F766E,
      0xFF0284C7,
      0xFF7C3AED,
      0xFFDC2626,
      0xFFD97706,
      0xFF16A34A,
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Profile & Avatar'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deptCtrl,
                  decoration: const InputDecoration(labelText: 'Department'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: photoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Profile Photo URL (optional)',
                    hintText: 'https://...',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Avatar Accent Color',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: palette
                      .map(
                        (hex) => GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedColor = hex),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color(hex),
                              shape: BoxShape.circle,
                              border: selectedColor == hex
                                  ? Border.all(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                controller.updateCurrentUserProfile(
                  name: nameCtrl.text,
                  department: deptCtrl.text,
                  phone: phoneCtrl.text,
                  avatarColorValue: selectedColor,
                  photoUrl: photoCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Safora Data?'),
          content: const Text(
            'This clears your custom checklist tasks, emergency contacts, hazard reports, check-ins, and progress score.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: SaforaTheme.criticalColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await controller.resetAllData();
                _nameController.text = controller.profile.displayName;
                _areaController.text = controller.profile.homeArea;
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All local data reset')),
                  );
                }
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }
}
