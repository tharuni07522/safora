import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/hazard_badge.dart';
import '../widgets/safora_card.dart';

/// Disaster advisories feed (clearly marked offline demo data) and local
/// incident report log where users track hazards in their neighborhood.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key, required this.controller});

  final SaforaController controller;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  int _tab = 0; // 0 = Advisories, 1 = Incident Reports
  AlertSeverity? _severityFilter;
  String _query = '';

  SaforaController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts & Reports'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showReportIncidentSheet(context),
        icon: const Icon(Icons.add_alert_outlined),
        label: const Text('Report hazard'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SegmentedButton<int>(
              segments: <ButtonSegment<int>>[
                ButtonSegment<int>(
                  value: 0,
                  label: Text('Advisories (${controller.alerts.length})'),
                  icon: const Icon(Icons.campaign_outlined),
                ),
                ButtonSegment<int>(
                  value: 1,
                  label: Text('My Reports (${controller.incidents.length})'),
                  icon: const Icon(Icons.report_problem_outlined),
                ),
              ],
              selected: <int>{_tab},
              onSelectionChanged: (selection) {
                setState(() => _tab = selection.first);
              },
            ),
          ),
          Expanded(
            child: _tab == 0 ? _buildAdvisories() : _buildIncidentReports(),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisories() {
    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = controller.alerts.where((alert) {
      if (_severityFilter != null && alert.severity != _severityFilter) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final haystack =
            '${alert.title} ${alert.area} ${alert.summary} ${alert.hazard.label}'
                .toLowerCase();
        return haystack.contains(normalizedQuery);
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
      children: <Widget>[
        SaforaCard(
          padding: const EdgeInsets.all(12),
          color: SaforaTheme.infoColor.withValues(alpha: 0.1),
          borderColor: SaforaTheme.infoColor.withValues(alpha: 0.25),
          child: const Row(
            children: <Widget>[
              Icon(Icons.info_outline, color: SaforaTheme.infoColor, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Offline sample advisories are shown for practice and demo use. Connect an official weather/NDMA feed for live warnings.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'Search alerts by hazard or area...',
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              FilterChip(
                label: const Text('All'),
                selected: _severityFilter == null,
                onSelected: (_) => setState(() => _severityFilter = null),
              ),
              const SizedBox(width: 8),
              ...AlertSeverity.values.map(
                (severity) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(severity.label),
                    selected: _severityFilter == severity,
                    onSelected: (_) => setState(
                      () => _severityFilter =
                          _severityFilter == severity ? null : severity,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 42),
            child: Center(
              child: Text('No advisories match your search or filter.'),
            ),
          )
        else
          ...filtered.map(
            (alert) => SaforaCard(
              margin: const EdgeInsets.only(bottom: 10),
              onTap: () {
                controller.markAlertRead(alert.id);
                _showAlertDetail(context, alert);
              },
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
                        tooltip: alert.isBookmarked
                            ? 'Remove bookmark'
                            : 'Bookmark alert',
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            controller.toggleAlertBookmark(alert.id),
                        icon: Icon(
                          alert.isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: alert.isBookmarked
                              ? Theme.of(context).colorScheme.primary
                              : null,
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
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          alert.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alert.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${alert.area}  •  ${alert.issuedAtLabel}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIncidentReports() {
    if (controller.incidents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.report_outlined,
                size: 50,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                'No local hazard reports yet',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Log waterlogging, fallen trees, power outages, or fire hazards locally to track status.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
      itemCount: controller.incidents.length,
      itemBuilder: (context, index) {
        final report = controller.incidents[index];
        final statusColor = switch (report.status) {
          IncidentStatus.open => SaforaTheme.criticalColor,
          IncidentStatus.monitoring => SaforaTheme.warningColor,
          IncidentStatus.resolved => SaforaTheme.safeColor,
        };
        return SaforaCard(
          margin: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  SeverityBadge(severity: report.severity),
                  const SizedBox(width: 8),
                  HazardChip(hazard: report.hazard),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Delete report',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => controller.deleteIncidentReport(report.id),
                    icon: const Icon(Icons.delete_outline, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                report.title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                report.location,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                report.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  ActionChip(
                    avatar: Icon(
                      Icons.circle,
                      size: 10,
                      color: statusColor,
                    ),
                    label: Text(
                      'Status: ${report.status.label}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => controller.cycleIncidentStatus(report.id),
                  ),
                  const Spacer(),
                  Text(
                    'Tap status to update',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAlertDetail(BuildContext context, DisasterAlert alert) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      SeverityBadge(severity: alert.severity),
                      const SizedBox(width: 8),
                      HazardChip(hazard: alert.hazard),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    alert.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${alert.area}  •  ${alert.issuedAtLabel}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Text(alert.summary),
                  const SizedBox(height: 16),
                  Text(
                    'Recommended Actions',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...alert.actions.map(
                    (action) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: SaforaTheme.safeColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(action)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showReportIncidentSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ReportIncidentSheet(
        controller: controller,
        onSaved: () {
          if (mounted) setState(() => _tab = 1);
        },
      ),
    );
  }
}

class _ReportIncidentSheet extends StatefulWidget {
  const _ReportIncidentSheet({
    required this.controller,
    required this.onSaved,
  });

  final SaforaController controller;
  final VoidCallback onSaved;

  @override
  State<_ReportIncidentSheet> createState() => _ReportIncidentSheetState();
}

class _ReportIncidentSheetState extends State<_ReportIncidentSheet> {
  final _titleController = TextEditingController();
  late final TextEditingController _locationController;
  final _descController = TextEditingController();
  var _selectedHazard = HazardType.flood;
  var _selectedSeverity = AlertSeverity.warning;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController(
      text: widget.controller.profile.homeArea,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Report Local Hazard',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Saved offline on this device so you can keep track of hazards.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Hazard title',
                hintText: 'e.g., Waterlogged main road',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Location / landmark',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Details',
                hintText: 'Describe risk level or blocked path',
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Severity',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: AlertSeverity.values
                  .map(
                    (severity) => ChoiceChip(
                      label: Text(severity.label),
                      selected: _selectedSeverity == severity,
                      onSelected: (_) =>
                          setState(() => _selectedSeverity = severity),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            const Text(
              'Hazard type',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: HazardType.values
                  .map(
                    (hazard) => ChoiceChip(
                      label: Text(hazard.label),
                      selected: _selectedHazard == hazard,
                      onSelected: (_) =>
                          setState(() => _selectedHazard = hazard),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (_titleController.text.trim().isEmpty) return;
                  widget.controller.addIncidentReport(
                    title: _titleController.text,
                    hazard: _selectedHazard,
                    severity: _selectedSeverity,
                    location: _locationController.text,
                    description: _descController.text,
                  );
                  widget.onSaved();
                  Navigator.of(context).pop();
                },
                child: const Text('Save hazard report'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
