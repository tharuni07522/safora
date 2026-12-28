import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/hazard_badge.dart';
import '../widgets/risk_matrix.dart';
import '../widgets/safora_card.dart';

/// Unified Safety Operations hub:
/// 1) Hazard Identification & Risk Assessment
/// 2) Safety Inspection Forms & Corrective Actions
/// 3) Safety Alerts & Incident Reporting / Tracking
class SafetyOpsScreen extends StatefulWidget {
  const SafetyOpsScreen({
    super.key,
    required this.controller,
    required this.onOpenSearch,
  });

  final SaforaController controller;
  final VoidCallback onOpenSearch;

  @override
  State<SafetyOpsScreen> createState() => _SafetyOpsScreenState();
}

class _SafetyOpsScreenState extends State<SafetyOpsScreen> {
  int _tabIndex = 0; // 0 = Risks, 1 = Inspections, 2 = Alerts & Incidents
  RiskLevel? _riskSeverityFilter;

  SaforaController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Operations'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Global Search',
            onPressed: widget.onOpenSearch,
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabIndex == 0) {
            _openRiskDialog();
          } else if (_tabIndex == 1) {
            _openInspectionDialog();
          } else {
            _openIncidentDialog();
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _tabIndex == 0
              ? 'Assess Risk'
              : _tabIndex == 1
                  ? 'New Inspection'
                  : 'Report Incident',
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SegmentedButton<int>(
              segments: <ButtonSegment<int>>[
                ButtonSegment<int>(
                  value: 0,
                  icon: const Icon(Icons.warning_amber_outlined),
                  label: Text('Risks (${controller.openRisksCount})'),
                ),
                ButtonSegment<int>(
                  value: 1,
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text('Inspections (${controller.inspections.length})'),
                ),
                ButtonSegment<int>(
                  value: 2,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text('Alerts (${controller.unreadAlertsCount})'),
                ),
              ],
              selected: <int>{_tabIndex},
              onSelectionChanged: (sel) => setState(() => _tabIndex = sel.first),
            ),
          ),
          Expanded(
            child: _tabIndex == 0
                ? _buildRisksTab(textTheme)
                : _tabIndex == 1
                    ? _buildInspectionsTab(textTheme)
                    : _buildAlertsAndIncidentsTab(textTheme),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 1: Hazard Identification & Risk Assessment
  // ---------------------------------------------------------------------------

  Widget _buildRisksTab(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;
    final compliance = controller.complianceScorePercent;
    final complianceColor = compliance >= 75
        ? SaforaTheme.safeColor
        : compliance >= 45
            ? SaforaTheme.warningColor
            : SaforaTheme.criticalColor;
    final filtered = controller.risks.where((r) {
      if (_riskSeverityFilter != null && r.severity != _riskSeverityFilter) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.riskScore.compareTo(a.riskScore));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: <Widget>[
        // Compliance Monitoring Summary Card
        SaforaCard(
          color: complianceColor.withValues(alpha: 0.08),
          borderColor: complianceColor.withValues(alpha: 0.35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.verified_user_outlined, color: complianceColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Safety Compliance Score',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '$compliance%',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: complianceColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: compliance / 100.0,
                minHeight: 7,
                borderRadius: BorderRadius.circular(999),
                color: complianceColor,
              ),
              const SizedBox(height: 6),
              Text(
                'Combines inspections, mitigated risks, completed tasks, and readiness.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SaforaCard(
          child: RiskPriorityMatrix(risks: controller.risks),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: <Widget>[
              FilterChip(
                label: const Text('All'),
                selected: _riskSeverityFilter == null,
                onSelected: (_) => setState(() => _riskSeverityFilter = null),
              ),
              const SizedBox(width: 8),
              ...RiskLevel.values.map(
                (level) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(level.label),
                    selected: _riskSeverityFilter == level,
                    onSelected: (_) =>
                        setState(() => _riskSeverityFilter = level),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const SaforaCard(child: Text('No hazards recorded.'))
        else
          ...filtered.map((risk) {
            final sevColor = _riskColor(risk.severity);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SaforaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: sevColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${risk.severity.label.toUpperCase()} • SCORE ${risk.riskScore}/25',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: sevColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        HazardChip(hazard: risk.hazard),
                        IconButton(
                          tooltip: 'Edit risk',
                          onPressed: () => _openRiskDialog(existing: risk),
                          icon: const Icon(Icons.edit_outlined, size: 19),
                        ),
                        IconButton(
                          tooltip: 'Delete risk',
                          onPressed: () => controller.deleteRisk(risk.id),
                          icon: const Icon(Icons.delete_outline, size: 19),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      risk.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration:
                            risk.resolved ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mitigation: ${risk.mitigation}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Likelihood ${risk.likelihood}/5 • Impact ${risk.impact}/5 • ${risk.priority.label} Priority',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () =>
                              controller.toggleRiskResolved(risk.id),
                          icon: Icon(
                            risk.resolved
                                ? Icons.restart_alt_rounded
                                : Icons.verified_outlined,
                            size: 18,
                          ),
                          label: Text(
                            risk.resolved ? 'Reopen' : 'Mark Mitigated',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 2: Safety Inspections & Corrective Actions
  // ---------------------------------------------------------------------------

  Widget _buildInspectionsTab(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;
    final list = controller.inspections;

    if (list.isEmpty) {
      return const Center(child: Text('No safety inspections logged yet.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final ins = list[index];
        final resultColor = _inspectionColor(ins.overallResult);
        return SaforaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: resultColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      ins.overallResult.label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: resultColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Delete inspection',
                    onPressed: () => controller.deleteInspection(ins.id),
                    icon: const Icon(Icons.delete_outline, size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                ins.title,
                style:
                    textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                '${ins.location} • Inspector: ${ins.inspectorName}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              ...ins.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        item.result == InspectionResult.pass
                            ? Icons.check_circle_outline
                            : item.result == InspectionResult.needsAction
                                ? Icons.warning_amber_rounded
                                : Icons.cancel_outlined,
                        size: 17,
                        color: _inspectionColor(item.result),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(item.label, style: textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
              ),
              if (ins.correctiveAction.isNotEmpty) ...<Widget>[
                const Divider(height: 18),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: ins.correctiveDone,
                  onChanged: (_) =>
                      controller.toggleInspectionCorrectiveDone(ins.id),
                  title: Text(
                    'Corrective Action: ${ins.correctiveAction}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: ins.correctiveDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    ins.correctiveDone ? 'Completed' : 'Pending verification',
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 3: Safety Alerts & Incident Tracking
  // ---------------------------------------------------------------------------

  Widget _buildAlertsAndIncidentsTab(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: <Widget>[
        Text(
          'Safety Alerts & Risk Notifications',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...controller.alerts.map(
          (alert) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SaforaCard(
              onTap: () => controller.markAlertRead(alert.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      SeverityBadge(severity: alert.severity),
                      const SizedBox(width: 8),
                      HazardChip(hazard: alert.hazard),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Bookmark alert',
                        onPressed: () =>
                            controller.toggleAlertBookmark(alert.id),
                        icon: Icon(
                          alert.isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      if (!alert.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          alert.title,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${alert.area} • ${alert.issuedAtLabel}',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(alert.summary, style: textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Incident Reports (${controller.incidents.length})',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (controller.incidents.isEmpty)
          const SaforaCard(
            child: Text('No incident reports logged. Tap Report Incident to add one.'),
          )
        else
          ...controller.incidents.map(
            (inc) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SaforaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        SeverityBadge(severity: inc.severity),
                        const SizedBox(width: 8),
                        HazardChip(hazard: inc.hazard),
                        const Spacer(),
                        ActionChip(
                          label: Text(inc.status.label),
                          onPressed: () =>
                              controller.cycleIncidentStatus(inc.id),
                        ),
                        IconButton(
                          tooltip: 'Delete report',
                          onPressed: () =>
                              controller.deleteIncidentReport(inc.id),
                          icon: const Icon(Icons.delete_outline, size: 19),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      inc.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      inc.location,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(inc.description, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Dialogs
  // ---------------------------------------------------------------------------

  Future<void> _openRiskDialog({HazardRisk? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final mitigationCtrl =
        TextEditingController(text: existing?.mitigation ?? '');
    final projectId = existing?.projectId ??
        (controller.projects.isNotEmpty ? controller.projects.first.id : 'prj-1');
    var hazard = existing?.hazard ?? HazardType.general;
    var likelihood = existing?.likelihood ?? 3;
    var impact = existing?.impact ?? 4;
    var severity = existing?.severity ?? RiskLevel.high;
    var priority = existing?.priority ?? TaskPriority.high;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Identify Hazard & Risk' : 'Edit Risk'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Hazard Title'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<HazardType>(
                  value: hazard,
                  decoration: const InputDecoration(labelText: 'Hazard Category'),
                  items: HazardType.values
                      .map((h) => DropdownMenuItem(value: h, child: Text(h.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => hazard = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: likelihood,
                        decoration: const InputDecoration(labelText: 'Likelihood'),
                        items: <int>[1, 2, 3, 4, 5]
                            .map((n) => DropdownMenuItem(value: n, child: Text('$n / 5')))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setDialogState(() => likelihood = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: impact,
                        decoration: const InputDecoration(labelText: 'Impact'),
                        items: <int>[1, 2, 3, 4, 5]
                            .map((n) => DropdownMenuItem(value: n, child: Text('$n / 5')))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setDialogState(() => impact = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: DropdownButtonFormField<RiskLevel>(
                        value: severity,
                        decoration: const InputDecoration(labelText: 'Severity'),
                        items: RiskLevel.values
                            .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setDialogState(() => severity = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<TaskPriority>(
                        value: priority,
                        decoration: const InputDecoration(labelText: 'Priority'),
                        items: TaskPriority.values
                            .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setDialogState(() => priority = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: mitigationCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Preventive / Corrective Mitigation',
                  ),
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
                if (titleCtrl.text.trim().isEmpty) return;
                controller.saveRisk(
                  existingId: existing?.id,
                  projectId: projectId,
                  title: titleCtrl.text,
                  hazard: hazard,
                  likelihood: likelihood,
                  impact: impact,
                  severity: severity,
                  priority: priority,
                  mitigation: mitigationCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save Risk'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openInspectionDialog() async {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final correctiveCtrl = TextEditingController();
    final items = <InspectionCheckItem>[
      const InspectionCheckItem(
        label: 'Emergency exits unobstructed',
        result: InspectionResult.pass,
      ),
      const InspectionCheckItem(
        label: 'PPE & first-aid supplies stocked',
        result: InspectionResult.pass,
      ),
      const InspectionCheckItem(
        label: 'Fire / electrical equipment inspected',
        result: InspectionResult.pass,
      ),
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Safety Inspection Form'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Inspection Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Site / Zone'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Inspection Checklist',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                ...List<Widget>.generate(items.length, (i) {
                  final item = items[i];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(item.label, style: const TextStyle(fontSize: 13)),
                        ),
                        DropdownButton<InspectionResult>(
                          value: item.result,
                          items: InspectionResult.values
                              .map(
                                (r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r.label),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() {
                                items[i] = item.copyWith(result: val);
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 10),
                TextField(
                  controller: correctiveCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Corrective Action (if needed)',
                  ),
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
                if (titleCtrl.text.trim().isEmpty) return;
                controller.addInspection(
                  projectId: controller.projects.isNotEmpty
                      ? controller.projects.first.id
                      : 'prj-1',
                  title: titleCtrl.text,
                  location: locationCtrl.text,
                  items: items,
                  correctiveAction: correctiveCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Submit Inspection'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openIncidentDialog() async {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var hazard = HazardType.general;
    var severity = AlertSeverity.warning;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Report Safety Incident'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Incident Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<HazardType>(
                  value: hazard,
                  decoration: const InputDecoration(labelText: 'Hazard Type'),
                  items: HazardType.values
                      .map((h) => DropdownMenuItem(value: h, child: Text(h.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => hazard = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<AlertSeverity>(
                  value: severity,
                  decoration: const InputDecoration(labelText: 'Severity'),
                  items: AlertSeverity.values
                      .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => severity = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Details'),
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
                if (titleCtrl.text.trim().isEmpty) return;
                controller.addIncidentReport(
                  title: titleCtrl.text,
                  hazard: hazard,
                  severity: severity,
                  location: locationCtrl.text,
                  description: descCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  Color _riskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return SaforaTheme.infoColor;
      case RiskLevel.medium:
        return SaforaTheme.seedColor;
      case RiskLevel.high:
        return SaforaTheme.warningColor;
      case RiskLevel.critical:
        return SaforaTheme.criticalColor;
    }
  }

  Color _inspectionColor(InspectionResult result) {
    switch (result) {
      case InspectionResult.pass:
        return SaforaTheme.safeColor;
      case InspectionResult.needsAction:
        return SaforaTheme.warningColor;
      case InspectionResult.fail:
        return SaforaTheme.criticalColor;
    }
  }
}
