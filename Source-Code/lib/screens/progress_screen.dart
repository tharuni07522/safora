import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/hazard_badge.dart';
import '../widgets/safora_card.dart';

/// Hub for tracking safety progress across Checklists, Emergency Kit, and Drills.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.controller});

  final SaforaController controller;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _section = 0; // 0 = Checklist, 1 = Kit, 2 = Drills
  DisasterPhase? _phaseFilter;

  SaforaController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Progress'),
      ),
      floatingActionButton: _section == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                if (_section == 0) {
                  _showAddChecklistSheet(context);
                } else {
                  _showAddKitItemSheet(context);
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(_section == 0 ? 'Add task' : 'Add item'),
            ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SegmentedButton<int>(
              segments: const <ButtonSegment<int>>[
                ButtonSegment<int>(
                  value: 0,
                  label: Text('Checklist'),
                  icon: Icon(Icons.task_alt_rounded),
                ),
                ButtonSegment<int>(
                  value: 1,
                  label: Text('Kit'),
                  icon: Icon(Icons.backpack_outlined),
                ),
                ButtonSegment<int>(
                  value: 2,
                  label: Text('Drills'),
                  icon: Icon(Icons.fitness_center_outlined),
                ),
              ],
              selected: <int>{_section},
              onSelectionChanged: (selection) {
                setState(() => _section = selection.first);
              },
            ),
          ),
          Expanded(
            child: switch (_section) {
              0 => _buildChecklistView(),
              1 => _buildKitView(),
              _ => _buildDrillsView(),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistView() {
    final items = _phaseFilter == null
        ? controller.checklist
        : controller.checklist
            .where((item) => item.phase == _phaseFilter)
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
      children: <Widget>[
        _ProgressSummaryBanner(
          title: 'Preparedness Checklist',
          subtitle:
              '${controller.completedChecklistCount} of ${controller.checklist.length} tasks completed',
          progress: controller.checklistProgress,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              FilterChip(
                label: const Text('All phases'),
                selected: _phaseFilter == null,
                onSelected: (_) => setState(() => _phaseFilter = null),
              ),
              const SizedBox(width: 8),
              ...DisasterPhase.values.map(
                (phase) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(phase.label),
                    selected: _phaseFilter == phase,
                    onSelected: (_) => setState(
                      () => _phaseFilter = _phaseFilter == phase ? null : phase,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const _EmptyState(
            icon: Icons.check_circle_outline,
            message: 'No checklist tasks in this phase yet.',
          )
        else
          ...items.map(
            (item) => SaforaCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              onTap: () => controller.toggleChecklistItem(item.id),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Checkbox(
                    value: item.completed,
                    onChanged: (_) => controller.toggleChecklistItem(item.id),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration: item.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.description,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: <Widget>[
                              HazardChip(hazard: item.hazard),
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  item.phase.label,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (item.isCustom)
                    IconButton(
                      tooltip: 'Delete custom task',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => controller.deleteChecklistItem(item.id),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildKitView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
      children: <Widget>[
        _ProgressSummaryBanner(
          title: 'Emergency Go-Bag',
          subtitle:
              '${controller.packedKitCount} of ${controller.kitItems.length} supplies packed',
          progress: controller.kitProgress,
          color: SaforaTheme.safeColor,
        ),
        const SizedBox(height: 14),
        ...KitCategory.values.map((category) {
          final categoryItems = controller.kitItems
              .where((item) => item.category == category)
              .toList();
          if (categoryItems.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Row(
                  children: <Widget>[
                    Icon(
                      category.icon,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category.label,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              ...categoryItems.map(
                (item) => SaforaCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  onTap: () => controller.toggleKitItem(item.id),
                  child: Row(
                    children: <Widget>[
                      Checkbox(
                        value: item.packed,
                        onChanged: (_) => controller.toggleKitItem(item.id),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    item.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      decoration: item.packed
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                                if (item.essential) ...<Widget>[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SaforaTheme.warningColor
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Essential',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: SaforaTheme.warningColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              item.quantityHint,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      if (item.isCustom)
                        IconButton(
                          tooltip: 'Delete item',
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => controller.deleteKitItem(item.id),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildDrillsView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: <Widget>[
        _ProgressSummaryBanner(
          title: 'Guided Safety Drills',
          subtitle:
              '${controller.completedDrillsCount} of ${controller.drills.length} drills practiced',
          progress: controller.drillsProgress,
          color: SaforaTheme.warningColor,
        ),
        const SizedBox(height: 12),
        ...controller.drills.map(
          (drill) => SaforaCard(
            margin: const EdgeInsets.only(bottom: 10),
            onTap: () => _showDrillSheet(context, drill),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    HazardChip(hazard: drill.hazard),
                    const SizedBox(width: 8),
                    Text(
                      '${drill.durationMinutes} min',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const Spacer(),
                    if (drill.completed)
                      const Icon(
                        Icons.verified_rounded,
                        color: SaforaTheme.safeColor,
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  drill.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  drill.summary,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Text(
                      '${drill.steps.length} guided steps',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      drill.completed ? 'Completed' : 'Tap to start',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: drill.completed
                            ? SaforaTheme.safeColor
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDrillSheet(BuildContext context, SafetyDrill drill) {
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
                      HazardChip(hazard: drill.hazard),
                      const SizedBox(width: 8),
                      Text('${drill.durationMinutes} min practice'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    drill.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(drill.summary),
                  const SizedBox(height: 16),
                  ...List<Widget>.generate(drill.steps.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          CircleAvatar(
                            radius: 12,
                            backgroundColor:
                                Theme.of(context).colorScheme.primaryContainer,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(drill.steps[index])),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        controller.toggleDrillCompleted(drill.id);
                        Navigator.of(sheetContext).pop();
                      },
                      icon: Icon(
                        drill.completed
                            ? Icons.replay_rounded
                            : Icons.check_circle_outline,
                      ),
                      label: Text(
                        drill.completed
                            ? 'Mark drill as incomplete'
                            : 'Mark drill completed',
                      ),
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

  void _showAddChecklistSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddChecklistSheet(controller: controller),
    );
  }

  void _showAddKitItemSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddKitItemSheet(controller: controller),
    );
  }
}

class _AddChecklistSheet extends StatefulWidget {
  const _AddChecklistSheet({required this.controller});

  final SaforaController controller;

  @override
  State<_AddChecklistSheet> createState() => _AddChecklistSheetState();
}

class _AddChecklistSheetState extends State<_AddChecklistSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  var _selectedHazard = HazardType.general;
  var _selectedPhase = DisasterPhase.before;

  @override
  void dispose() {
    _titleController.dispose();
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
              'Add Checklist Task',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Task title',
                hintText: 'e.g., Charge spare flashlight',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Helpful detail for your household',
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Phase',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: DisasterPhase.values
                  .map(
                    (phase) => ChoiceChip(
                      label: Text(phase.label),
                      selected: _selectedPhase == phase,
                      onSelected: (_) =>
                          setState(() => _selectedPhase = phase),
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
                  widget.controller.addChecklistItem(
                    title: _titleController.text,
                    description: _descController.text,
                    hazard: _selectedHazard,
                    phase: _selectedPhase,
                  );
                  Navigator.of(context).pop();
                },
                child: const Text('Save task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddKitItemSheet extends StatefulWidget {
  const _AddKitItemSheet({required this.controller});

  final SaforaController controller;

  @override
  State<_AddKitItemSheet> createState() => _AddKitItemSheetState();
}

class _AddKitItemSheetState extends State<_AddKitItemSheet> {
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();
  var _selectedCategory = KitCategory.toolsLight;
  var _essential = true;

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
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
              'Add Emergency Kit Item',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Item name',
                hintText: 'e.g., Baby formula or pet food',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _qtyController,
              decoration: const InputDecoration(
                labelText: 'Quantity / note (optional)',
                hintText: 'e.g., 3-day supply',
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: KitCategory.values
                  .map(
                    (category) => ChoiceChip(
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as essential supply'),
              value: _essential,
              onChanged: (value) => setState(() => _essential = value),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (_nameController.text.trim().isEmpty) return;
                  widget.controller.addKitItem(
                    name: _nameController.text,
                    category: _selectedCategory,
                    quantityHint: _qtyController.text,
                    essential: _essential,
                  );
                  Navigator.of(context).pop();
                },
                child: const Text('Save item'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressSummaryBanner extends StatelessWidget {
  const _ProgressSummaryBanner({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.color,
  });

  final String title;
  final String subtitle;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percent = (progress.clamp(0.0, 1.0) * 100).round();
    return SaforaCard(
      color: color.withValues(alpha: 0.1),
      borderColor: color.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 44, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
