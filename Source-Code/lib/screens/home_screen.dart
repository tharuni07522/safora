import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/hazard_badge.dart';
import '../widgets/progress_ring.dart';
import '../widgets/safora_card.dart';

/// Main dashboard displaying overall safety readiness, quick actions,
/// category progress breakdown, unlocked badges, and the top active advisory.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
    required this.onOpenSettings,
  });

  final SaforaController controller;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final score = controller.overallScorePercent;
    final topAlert = _pickTopAlert(controller.alerts);
    final unlockedBadges =
        controller.badges.where((badge) => badge.unlocked).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Safora'),
            Text(
              'Safety Progress & Disaster Management',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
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
              onTap: () => onNavigateTab(4),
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
            const SizedBox(height: 14),
          ],

          // Hero Safety Progress Card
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
                      'Hello, ${controller.profile.displayName}',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.profile.homeArea,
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
                    icon: Icons.sos_rounded,
                    label: 'Emergency SOS',
                    subtitle: 'Alert & contacts',
                    color: SaforaTheme.criticalColor,
                    onTap: () => onNavigateTab(4),
                  ),
                  _QuickActionTile(
                    icon: Icons.checklist_rounded,
                    label: 'Safety Progress',
                    subtitle: 'Checklist & kit',
                    color: colorScheme.primary,
                    onTap: () => onNavigateTab(1),
                  ),
                  _QuickActionTile(
                    icon: Icons.notifications_active_outlined,
                    label: 'Alerts & Reports',
                    subtitle: '${controller.unreadAlertsCount} unread',
                    color: SaforaTheme.warningColor,
                    onTap: () => onNavigateTab(2),
                  ),
                  _QuickActionTile(
                    icon: Icons.menu_book_rounded,
                    label: 'Survival Guides',
                    subtitle: '${controller.reviewedGuidesCount}/${controller.guides.length} read',
                    color: SaforaTheme.infoColor,
                    onTap: () => onNavigateTab(3),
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
    return SaforaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
            Text(
              detail,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 7,
            color: color,
            backgroundColor: color.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}
