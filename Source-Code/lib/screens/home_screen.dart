import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/hazard_badge.dart';
import '../widgets/progress_ring.dart';
import '../widgets/safora_card.dart';
import '../widgets/safora_charts.dart';

/// Main dashboard displaying overall safety status, readiness score,
/// project progress statistics, interactive charts, quick actions, and alerts.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
    required this.onOpenSettings,
    required this.onOpenSearch,
  });

  final SaforaController controller;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final score = controller.overallScorePercent;
    final projectPct = controller.overallProjectCompletionPercent;
    final taskCounts = controller.taskCountsByStatus;
    final topAlert = _pickTopAlert(controller.alerts);
    final unlockedBadges =
        controller.badges.where((badge) => badge.unlocked).toList();
    final currentUser = controller.currentUser;

    final statusLabel = controller.safetyStatusLabel;
    final statusColor = statusLabel == 'Action Required'
        ? SaforaTheme.criticalColor
        : statusLabel == 'Monitor Closely'
            ? SaforaTheme.warningColor
            : SaforaTheme.safeColor;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Text('Safora'),
                if (currentUser != null) ...<Widget>[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: currentUser.role == UserRole.admin
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      currentUser.role.label.toUpperCase(),
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: currentUser.role == UserRole.admin
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Text(
              'Safety Management & Readiness System',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Global Search',
            onPressed: onOpenSearch,
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          if (controller.isAuthenticated)
            IconButton(
              tooltip: 'Sign Out',
              onPressed: controller.logout,
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          if (controller.profile.sosActive) ...<Widget>[
            SaforaCard(
              color: SaforaTheme.criticalColor.withValues(alpha: 0.12),
              borderColor: SaforaTheme.criticalColor,
              onTap: () => onNavigateTab(5),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: SaforaTheme.criticalColor,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'SOS Mode Active',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: SaforaTheme.criticalColor,
                          ),
                        ),
                        const Text(
                          'Tap to view your emergency message or send an I\'m Safe update.',
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Safety Status Banner
          SaforaCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: statusColor.withValues(alpha: 0.10),
            borderColor: statusColor.withValues(alpha: 0.35),
            child: Row(
              children: <Widget>[
                Icon(Icons.shield_outlined, color: statusColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'System Safety Status: $statusLabel',
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
                Text(
                  '${controller.openRisksCount} open risks',
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Hero Readiness & Project Progress Card
          SaforaCard(
            padding: const EdgeInsets.all(20),
            color: colorScheme.primaryContainer.withValues(alpha: 0.52),
            borderColor: colorScheme.primary.withValues(alpha: 0.25),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 360;
                final ring = ProgressRing(
                  progress: controller.overallProgress,
                  label: '$score%',
                  subtitle: controller.readinessTier,
                  size: compact ? 112 : 128,
                  activeColor: _scoreColor(score, colorScheme.primary),
                );
                final info = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Hello, ${currentUser?.name ?? controller.profile.displayName}',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${controller.profile.homeArea} • Projects $projectPct% complete',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Recommended next step',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.nextStepHint,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );

                if (compact) {
                  return Column(
                    children: <Widget>[
                      ring,
                      const SizedBox(height: 16),
                      info,
                    ],
                  );
                }
                return Row(
                  children: <Widget>[
                    ring,
                    const SizedBox(width: 20),
                    Expanded(child: info),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Live KPI Strip
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 600 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: cols == 4 ? 1.5 : 2.15,
                children: <Widget>[
                  _KpiCard(
                    label: 'Project Progress',
                    value: '$projectPct%',
                    detail: '${controller.projects.length} active projects',
                    color: colorScheme.primary,
                    onTap: () => onNavigateTab(1),
                  ),
                  _KpiCard(
                    label: 'Overdue Tasks',
                    value: '${taskCounts[TaskStatus.overdue] ?? 0}',
                    detail: '${taskCounts[TaskStatus.ongoing] ?? 0} ongoing',
                    color: (taskCounts[TaskStatus.overdue] ?? 0) > 0
                        ? SaforaTheme.criticalColor
                        : SaforaTheme.safeColor,
                    onTap: () => onNavigateTab(1),
                  ),
                  _KpiCard(
                    label: 'Critical Risks',
                    value: '${controller.criticalRisksCount}',
                    detail: '${controller.openRisksCount} total open',
                    color: controller.criticalRisksCount > 0
                        ? SaforaTheme.criticalColor
                        : SaforaTheme.warningColor,
                    onTap: () => onNavigateTab(2),
                  ),
                  _KpiCard(
                    label: 'Corrective Actions',
                    value: '${controller.openCorrectiveActionsCount}',
                    detail: '${controller.openIncidentsCount} open incidents',
                    color: SaforaTheme.infoColor,
                    onTap: () => onNavigateTab(2),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 18),
          Text(
            'Interactive Progress & Task Charts',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SaforaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Project Completion (%) — Tap a bar for details',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SaforaBarChart(
                  entries: controller.projects
                      .map(
                        (p) => BarChartEntry(
                          label: p.name.split(' ').first,
                          value: controller.projectProgressPercent(p.id).toDouble(),
                          color: p.status == ProjectStatus.atRisk
                              ? SaforaTheme.warningColor
                              : colorScheme.primary,
                        ),
                      )
                      .toList(),
                ),
                const Divider(height: 24),
                Text(
                  'Task Lifecycle Breakdown',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                TaskDistributionBar(
                  segments: <StackedStatusSegment>[
                    StackedStatusSegment(
                      label: 'Pending',
                      count: taskCounts[TaskStatus.pending] ?? 0,
                      color: SaforaTheme.infoColor,
                    ),
                    StackedStatusSegment(
                      label: 'Ongoing',
                      count: taskCounts[TaskStatus.ongoing] ?? 0,
                      color: SaforaTheme.warningColor,
                    ),
                    StackedStatusSegment(
                      label: 'Overdue',
                      count: taskCounts[TaskStatus.overdue] ?? 0,
                      color: SaforaTheme.criticalColor,
                    ),
                    StackedStatusSegment(
                      label: 'Completed',
                      count: taskCounts[TaskStatus.completed] ?? 0,
                      color: SaforaTheme.safeColor,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Text(
            'Quick Actions',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: columns == 4 ? 1.25 : 2.1,
                children: <Widget>[
                  _QuickActionTile(
                    icon: Icons.folder_special_outlined,
                    label: 'Projects & Tasks',
                    subtitle: '$projectPct% complete',
                    color: colorScheme.primary,
                    onTap: () => onNavigateTab(1),
                  ),
                  _QuickActionTile(
                    icon: Icons.health_and_safety_outlined,
                    label: 'Safety Ops',
                    subtitle: '${controller.openRisksCount} open risks',
                    color: SaforaTheme.warningColor,
                    onTap: () => onNavigateTab(2),
                  ),
                  _QuickActionTile(
                    icon: Icons.checklist_rounded,
                    label: 'Readiness',
                    subtitle: '$score% ready',
                    color: SaforaTheme.safeColor,
                    onTap: () => onNavigateTab(3),
                  ),
                  _QuickActionTile(
                    icon: Icons.sos_rounded,
                    label: 'Emergency SOS',
                    subtitle: 'Alert & contacts',
                    color: SaforaTheme.criticalColor,
                    onTap: () => onNavigateTab(5),
                  ),
                ],
              );
            },
          ),

          if (topAlert != null) ...<Widget>[
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Text(
                  'Priority Advisory',
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => onNavigateTab(2),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            SaforaCard(
              onTap: () => onNavigateTab(2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      SeverityBadge(severity: topAlert.severity),
                      const SizedBox(width: 8),
                      HazardChip(hazard: topAlert.hazard),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    topAlert.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    topAlert.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    topAlert.issuedAtLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          Text(
            'Readiness Breakdown',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SaforaCard(
            child: Column(
              children: <Widget>[
                _BreakdownRow(
                  icon: Icons.task_alt_rounded,
                  label: 'Preparedness Checklist',
                  value: controller.checklistProgress,
                  detail:
                      '${controller.completedChecklistCount}/${controller.checklist.length} done',
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 14),
                _BreakdownRow(
                  icon: Icons.medical_information_outlined,
                  label: 'Emergency Go-Bag Kit',
                  value: controller.kitProgress,
                  detail:
                      '${controller.packedKitCount}/${controller.kitItems.length} packed',
                  color: SaforaTheme.safeColor,
                ),
                const SizedBox(height: 14),
                _BreakdownRow(
                  icon: Icons.fitness_center_outlined,
                  label: 'Safety Drills',
                  value: controller.drillsProgress,
                  detail:
                      '${controller.completedDrillsCount}/${controller.drills.length} completed',
                  color: SaforaTheme.warningColor,
                ),
                const SizedBox(height: 14),
                _BreakdownRow(
                  icon: Icons.menu_book_outlined,
                  label: 'Offline Guides Reviewed',
                  value: controller.guidesProgress,
                  detail:
                      '${controller.reviewedGuidesCount}/${controller.guides.length} reviewed',
                  color: SaforaTheme.infoColor,
                ),
                const SizedBox(height: 14),
                _BreakdownRow(
                  icon: Icons.contacts_outlined,
                  label: 'Emergency Contacts',
                  value: controller.contactsProgress,
                  detail: '${controller.contacts.length} saved (goal: 2+)',
                  color: SaforaTheme.criticalColor,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text(
            'Badges Earned (${unlockedBadges.length}/${controller.badges.length})',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: controller.badges.map((badge) {
              return Chip(
                avatar: Icon(
                  badge.unlocked
                      ? Icons.verified_rounded
                      : Icons.lock_outline_rounded,
                  size: 18,
                  color: badge.unlocked
                      ? SaforaTheme.safeColor
                      : colorScheme.outline,
                ),
                label: Text(
                  badge.title,
                  style: TextStyle(
                    fontWeight:
                        badge.unlocked ? FontWeight.w700 : FontWeight.w500,
                    color: badge.unlocked
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                backgroundColor: badge.unlocked
                    ? SaforaTheme.safeColor.withValues(alpha: 0.12)
                    : colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.45),
                side: BorderSide(
                  color: badge.unlocked
                      ? SaforaTheme.safeColor.withValues(alpha: 0.35)
                      : Colors.transparent,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  static Color _scoreColor(int score, Color fallback) {
    if (score >= 75) return SaforaTheme.safeColor;
    if (score >= 40) return fallback;
    return SaforaTheme.warningColor;
  }

  static DisasterAlert? _pickTopAlert(List<DisasterAlert> alerts) {
    if (alerts.isEmpty) return null;
    for (final alert in alerts) {
      if (alert.severity == AlertSeverity.critical) return alert;
    }
    return alerts.first;
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String value;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SaforaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return SaforaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  final IconData icon;
  final String label;
  final double value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              detail,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          minHeight: 7,
          borderRadius: BorderRadius.circular(999),
          color: color,
          backgroundColor: colorScheme.surfaceContainerHighest,
        ),
      ],
    );
  }
}
