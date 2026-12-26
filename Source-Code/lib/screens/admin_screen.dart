import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/safora_card.dart';

/// Admin Panel for user management (RBAC), project governance, and reports.
class AdminScreen extends StatelessWidget {
  const AdminScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final SaforaController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (!controller.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Panel')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SaforaCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.lock_person_outlined,
                    size: 48,
                    color: SaforaTheme.criticalColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Administrator Access Required',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Only Admin accounts can manage users, roles, and project governance.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final taskCounts = controller.taskCountsByStatus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Console'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Copy Executive Report',
            onPressed: () {
              final report = _buildSummaryReport();
              Clipboard.setData(ClipboardData(text: report));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Project & safety report copied to clipboard'),
                ),
              );
            },
            icon: const Icon(Icons.copy_all_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          // Governance KPI Summary
          SaforaCard(
            color: colorScheme.primaryContainer.withValues(alpha: 0.45),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              children: <Widget>[
                _AdminStat(
                  label: 'Total Users',
                  value: '${controller.users.length}',
                ),
                _AdminStat(
                  label: 'Projects',
                  value: '${controller.projects.length}',
                ),
                _AdminStat(
                  label: 'Avg Completion',
                  value: '${controller.overallProjectCompletionPercent}%',
                ),
                _AdminStat(
                  label: 'Overdue Tasks',
                  value: '${taskCounts[TaskStatus.overdue] ?? 0}',
                ),
                _AdminStat(
                  label: 'Open Risks',
                  value: '${controller.openRisksCount}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Text(
                'User Access & Roles (${controller.users.length})',
                style:
                    textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _openAddUserDialog(context),
                icon: const Icon(Icons.person_add_outlined, size: 18),
                label: const Text('Add User'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...controller.users.map((user) {
            final isSelf = user.id == controller.currentUser?.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SaforaCard(
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      backgroundColor: user.role == UserRole.admin
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerHighest,
                      child: Icon(
                        user.role == UserRole.admin
                            ? Icons.admin_panel_settings_outlined
                            : Icons.person_outline,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                user.name,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (isSelf) ...<Widget>[
                                const SizedBox(width: 6),
                                const Text(
                                  '(You)',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            '${user.email} • ${user.department}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            children: <Widget>[
                              DropdownButton<UserRole>(
                                value: user.role,
                                isDense: true,
                                items: UserRole.values
                                    .map(
                                      (r) => DropdownMenuItem(
                                        value: r,
                                        child: Text(r.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: isSelf
                                    ? null
                                    : (role) {
                                        if (role != null) {
                                          controller.updateUserRole(
                                            user.id,
                                            role,
                                          );
                                        }
                                      },
                              ),
                              FilterChip(
                                label: Text(user.active ? 'Active' : 'Disabled'),
                                selected: user.active,
                                onSelected: isSelf
                                    ? null
                                    : (_) =>
                                        controller.toggleUserActive(user.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!isSelf)
                      IconButton(
                        tooltip: 'Delete user',
                        onPressed: () => controller.deleteUser(user.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Text(
                'Project Governance',
                style:
                    textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('Open Projects'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...controller.projects.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SaforaCard(
                onTap: () => onNavigateTab(1),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            p.name,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${p.location} • ${p.assignedUserIds.length} team member(s)',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${controller.projectProgressPercent(p.id)}%',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildSummaryReport() {
    final counts = controller.taskCountsByStatus;
    return '''
SAFORA EXECUTIVE SAFETY & PROJECT REPORT
Safety Status: ${controller.safetyStatusLabel}
Readiness Score: ${controller.overallScorePercent}% (${controller.readinessTier})
Project Completion: ${controller.overallProjectCompletionPercent}% across ${controller.projects.length} projects
Tasks: Pending=${counts[TaskStatus.pending]}, Ongoing=${counts[TaskStatus.ongoing]}, Overdue=${counts[TaskStatus.overdue]}, Completed=${counts[TaskStatus.completed]}
Open Risks: ${controller.openRisksCount} (${controller.criticalRisksCount} critical)
Open Incidents: ${controller.openIncidentsCount}
Open Corrective Actions: ${controller.openCorrectiveActionsCount}
''';
  }

  Future<void> _openAddUserDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final deptCtrl = TextEditingController(text: 'Field Operations');
    var role = UserRole.user;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create Team Member'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Temporary Password (min 6 chars)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deptCtrl,
                  decoration: const InputDecoration(labelText: 'Department'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<UserRole>(
                  value: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: UserRole.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => role = v);
                  },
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
                final result = controller.register(
                  name: nameCtrl.text,
                  email: emailCtrl.text,
                  password: passCtrl.text,
                  department: deptCtrl.text,
                  role: role,
                  signInAfterRegister: false,
                );
                if (result.success) {
                  Navigator.of(dialogContext).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result.error ?? 'Could not add user')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminStat extends StatelessWidget {
  const _AdminStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, style: textTheme.labelSmall),
      ],
    );
  }
}
