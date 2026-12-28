import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/safora_card.dart';

/// Project management, milestones, team assignment, and action-plan tasks
/// tracking pending, ongoing, overdue, and completed work.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({
    super.key,
    required this.controller,
    required this.onOpenSearch,
  });

  final SaforaController controller;
  final VoidCallback onOpenSearch;

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  int _sectionIndex = 0; // 0 = Projects, 1 = Tasks & Action Plan
  ProjectStatus? _projectStatusFilter;
  String _projectSortBy = 'targetDate'; // targetDate | progress | name
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;
  String _sortBy = 'dueDate'; // dueDate | priority | title

  SaforaController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final counts = controller.taskCountsByStatus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects & Action Plans'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Export Report / CSV',
            onPressed: _openExportDialog,
            icon: const Icon(Icons.download_outlined),
          ),
          IconButton(
            tooltip: 'Global Search',
            onPressed: widget.onOpenSearch,
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_sectionIndex == 0 && controller.canManageProjects) {
            _openProjectDialog();
          } else {
            _openTaskDialog();
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _sectionIndex == 0 && controller.canManageProjects
              ? 'New Project'
              : 'New Task',
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<int>(
              segments: const <ButtonSegment<int>>[
                ButtonSegment<int>(
                  value: 0,
                  icon: Icon(Icons.folder_special_outlined),
                  label: Text('Projects & Milestones'),
                ),
                ButtonSegment<int>(
                  value: 1,
                  icon: Icon(Icons.assignment_turned_in_outlined),
                  label: Text('Tasks & Action Plan'),
                ),
              ],
              selected: <int>{_sectionIndex},
              onSelectionChanged: (selected) {
                setState(() => _sectionIndex = selected.first);
              },
            ),
          ),
          if (_sectionIndex == 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    _StatusFilterChip(
                      label: 'All (${controller.tasks.length})',
                      selected: _statusFilter == null,
                      onTap: () => setState(() => _statusFilter = null),
                    ),
                    const SizedBox(width: 6),
                    _StatusFilterChip(
                      label: 'Pending (${counts[TaskStatus.pending] ?? 0})',
                      selected: _statusFilter == TaskStatus.pending,
                      onTap: () =>
                          setState(() => _statusFilter = TaskStatus.pending),
                    ),
                    const SizedBox(width: 6),
                    _StatusFilterChip(
                      label: 'Ongoing (${counts[TaskStatus.ongoing] ?? 0})',
                      selected: _statusFilter == TaskStatus.ongoing,
                      onTap: () =>
                          setState(() => _statusFilter = TaskStatus.ongoing),
                    ),
                    const SizedBox(width: 6),
                    _StatusFilterChip(
                      label: 'Overdue (${counts[TaskStatus.overdue] ?? 0})',
                      selected: _statusFilter == TaskStatus.overdue,
                      onTap: () =>
                          setState(() => _statusFilter = TaskStatus.overdue),
                    ),
                    const SizedBox(width: 6),
                    _StatusFilterChip(
                      label: 'Done (${counts[TaskStatus.completed] ?? 0})',
                      selected: _statusFilter == TaskStatus.completed,
                      onTap: () =>
                          setState(() => _statusFilter = TaskStatus.completed),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: _sectionIndex == 0
                ? _buildProjectsList(textTheme)
                : _buildTasksList(textTheme),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectsList(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;
    final projects = controller.projects.where((p) {
      if (_projectStatusFilter != null && p.status != _projectStatusFilter) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        if (_projectSortBy == 'progress') {
          return controller
              .projectProgressPercent(b.id)
              .compareTo(controller.projectProgressPercent(a.id));
        }
        if (_projectSortBy == 'name') {
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        }
        return a.targetDate.compareTo(b.targetDate);
      });

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: <Widget>[
              DropdownButton<ProjectStatus?>(
                value: _projectStatusFilter,
                hint: const Text('Status'),
                items: <DropdownMenuItem<ProjectStatus?>>[
                  const DropdownMenuItem<ProjectStatus?>(
                    value: null,
                    child: Text('All Statuses'),
                  ),
                  ...ProjectStatus.values.map(
                    (s) => DropdownMenuItem<ProjectStatus?>(
                      value: s,
                      child: Text(s.label),
                    ),
                  ),
                ],
                onChanged: (val) => setState(() => _projectStatusFilter = val),
              ),
              const Spacer(),
              DropdownButton<String>(
                value: _projectSortBy,
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(
                    value: 'targetDate',
                    child: Text('Sort: Target Date'),
                  ),
                  DropdownMenuItem(
                    value: 'progress',
                    child: Text('Sort: Progress'),
                  ),
                  DropdownMenuItem(value: 'name', child: Text('Sort: Name')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _projectSortBy = val);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: projects.isEmpty
              ? const Center(child: Text('No matching safety projects found.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: projects.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
        final project = projects[index];
        final percent = controller.projectProgressPercent(project.id);
        final progress = controller.projectProgress(project.id);
        final statusColor = _projectStatusColor(project.status, colorScheme);
        final teamNames = project.assignedUserIds
            .map(controller.userNameById)
            .where((n) => n != 'Unassigned')
            .toList();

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
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      project.status.label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$percent% complete',
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  if (controller.canManageProjects) ...<Widget>[
                    IconButton(
                      tooltip: 'Edit project',
                      onPressed: () => _openProjectDialog(existing: project),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Delete project',
                      onPressed: () => _confirmDeleteProject(project),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                project.name,
                style:
                    textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                project.description,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  Chip(
                    avatar: const Icon(Icons.location_on_outlined, size: 16),
                    label: Text(project.location),
                  ),
                  Chip(
                    avatar: const Icon(Icons.event_outlined, size: 16),
                    label: Text('Target ${_formatDate(project.targetDate)}'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.groups_outlined, size: 16),
                    label: Text(
                      teamNames.isEmpty ? 'No team' : teamNames.join(', '),
                    ),
                  ),
                ],
              ),
              const Divider(height: 22),
              Row(
                children: <Widget>[
                  Text(
                    'Milestones (${project.milestones.where((m) => m.completed).length}/${project.milestones.length})',
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _openAddMilestoneDialog(project.id),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Milestone'),
                  ),
                ],
              ),
              if (project.milestones.isEmpty)
                Text(
                  'No milestones added yet.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else
                ...project.milestones.map(
                  (m) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    value: m.completed,
                    onChanged: (_) =>
                        controller.toggleMilestone(project.id, m.id),
                    title: Text(
                      m.title,
                      style: TextStyle(
                        decoration:
                            m.completed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text('Due ${_formatDate(m.dueDate)}'),
                  ),
                ),
            ],
          ),
        );
      },
    ),
        ),
      ],
    );
  }

  Future<void> _openExportDialog() async {
    final report = controller.exportProjectCompletionReport();
    final csv = controller.exportCsvReport();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Project Reports & CSV Export'),
        content: SingleChildScrollView(
          child: SelectableText(
            report,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csv));
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('CSV report copied to clipboard')),
              );
            },
            icon: const Icon(Icons.table_chart_outlined, size: 18),
            label: const Text('Copy CSV'),
          ),
          FilledButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: report));
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Completion report copied to clipboard'),
                ),
              );
            },
            icon: const Icon(Icons.copy_all_outlined, size: 18),
            label: const Text('Copy Report'),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;
    final now = DateTime.now();

    final filtered = controller.tasks.where((task) {
      if (_statusFilter != null && task.effectiveStatus(now) != _statusFilter) {
        return false;
      }
      if (_priorityFilter != null && task.priority != _priorityFilter) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (_sortBy == 'priority') {
        return b.priority.index.compareTo(a.priority.index);
      }
      if (_sortBy == 'title') {
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
      return a.dueDate.compareTo(b.dueDate);
    });

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: <Widget>[
              DropdownButton<TaskPriority?>(
                value: _priorityFilter,
                hint: const Text('Priority'),
                items: <DropdownMenuItem<TaskPriority?>>[
                  const DropdownMenuItem<TaskPriority?>(
                    value: null,
                    child: Text('All Priorities'),
                  ),
                  ...TaskPriority.values.map(
                    (p) => DropdownMenuItem<TaskPriority?>(
                      value: p,
                      child: Text(p.label),
                    ),
                  ),
                ],
                onChanged: (val) => setState(() => _priorityFilter = val),
              ),
              const Spacer(),
              DropdownButton<String>(
                value: _sortBy,
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(value: 'dueDate', child: Text('Sort: Due Date')),
                  DropdownMenuItem(value: 'priority', child: Text('Sort: Priority')),
                  DropdownMenuItem(value: 'title', child: Text('Sort: A–Z')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _sortBy = val);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No matching tasks found.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = filtered[index];
                    final effective = task.effectiveStatus(now);
                    final statusColor = _taskStatusColor(effective);
                    final priorityColor = _priorityColor(task.priority);

                    return SaforaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  effective.label.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: priorityColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${task.priority.label} Priority',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: priorityColor,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Edit task',
                                onPressed: () =>
                                    _openTaskDialog(existing: task),
                                icon: const Icon(Icons.edit_outlined, size: 19),
                              ),
                              IconButton(
                                tooltip: 'Delete task',
                                onPressed: () => controller.deleteTask(task.id),
                                icon:
                                    const Icon(Icons.delete_outline, size: 19),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            task.title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: effective == TaskStatus.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            task.description,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: <Widget>[
                              Chip(
                                label: Text(
                                  controller.projectNameById(task.projectId),
                                ),
                              ),
                              Chip(
                                avatar: const Icon(Icons.person_outline, size: 15),
                                label: Text(
                                  controller.userNameById(task.assigneeId),
                                ),
                              ),
                              Chip(
                                avatar: const Icon(Icons.schedule, size: 15),
                                label: Text('Due ${_formatDate(task.dueDate)}'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: <Widget>[
                              if (effective != TaskStatus.ongoing &&
                                  effective != TaskStatus.completed)
                                OutlinedButton(
                                  onPressed: () => controller.updateTaskStatus(
                                    task.id,
                                    TaskStatus.ongoing,
                                  ),
                                  child: const Text('Start'),
                                ),
                              if (effective != TaskStatus.completed)
                                FilledButton.icon(
                                  onPressed: () => controller.updateTaskStatus(
                                    task.id,
                                    TaskStatus.completed,
                                  ),
                                  icon: const Icon(Icons.check_rounded, size: 18),
                                  label: const Text('Mark Complete'),
                                )
                              else
                                OutlinedButton(
                                  onPressed: () => controller.updateTaskStatus(
                                    task.id,
                                    TaskStatus.pending,
                                  ),
                                  child: const Text('Reopen'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _openProjectDialog({SafetyProject? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final locCtrl = TextEditingController(text: existing?.location ?? '');
    var status = existing?.status ?? ProjectStatus.active;
    var targetDate =
        existing?.targetDate ?? DateTime.now().add(const Duration(days: 21));
    final selectedUsers = Set<String>.from(
      existing?.assignedUserIds ??
          <String>[if (controller.currentUser != null) controller.currentUser!.id],
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'New Safety Project' : 'Edit Project'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Project Name'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: locCtrl,
                      decoration: const InputDecoration(labelText: 'Location'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ProjectStatus>(
                      value: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: ProjectStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => status = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Target Completion Date'),
                      subtitle: Text(_formatDate(targetDate)),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: targetDate,
                          firstDate: DateTime.now()
                              .subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 730)),
                        );
                        if (picked != null) {
                          setDialogState(() => targetDate = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Assign Team Members',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: controller.users
                          .map(
                            (u) => FilterChip(
                              label: Text(u.name),
                              selected: selectedUsers.contains(u.id),
                              onSelected: (sel) {
                                setDialogState(() {
                                  if (sel) {
                                    selectedUsers.add(u.id);
                                  } else {
                                    selectedUsers.remove(u.id);
                                  }
                                });
                              },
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
                    if (nameCtrl.text.trim().isEmpty) return;
                    controller.saveProject(
                      existingId: existing?.id,
                      name: nameCtrl.text,
                      description: descCtrl.text,
                      location: locCtrl.text,
                      status: status,
                      assignedUserIds: selectedUsers.toList(),
                      targetDate: targetDate,
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openAddMilestoneDialog(String projectId) async {
    final titleCtrl = TextEditingController();
    var dueDate = DateTime.now().add(const Duration(days: 7));

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Milestone'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Milestone Title'),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Due Date'),
                    subtitle: Text(_formatDate(dueDate)),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: dueDate,
                        firstDate:
                            DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) {
                        setDialogState(() => dueDate = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    controller.addMilestone(
                      projectId: projectId,
                      title: titleCtrl.text,
                      dueDate: dueDate,
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openTaskDialog({ActionTask? existing}) async {
    if (controller.projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a project first.')),
      );
      return;
    }

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    var projectId = existing?.projectId ?? controller.projects.first.id;
    var priority = existing?.priority ?? TaskPriority.medium;
    var status = existing?.status ?? TaskStatus.pending;
    var assigneeId = existing?.assigneeId ??
        controller.currentUser?.id ??
        controller.users.first.id;
    var dueDate =
        existing?.dueDate ?? DateTime.now().add(const Duration(days: 5));

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'New Action Task' : 'Edit Task'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Task Title'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: projectId,
                      decoration: const InputDecoration(labelText: 'Project'),
                      items: controller.projects
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.name, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => projectId = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: assigneeId,
                      decoration: const InputDecoration(labelText: 'Assign To'),
                      items: controller.users
                          .map(
                            (u) => DropdownMenuItem(
                              value: u.id,
                              child: Text(u.name),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => assigneeId = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: DropdownButtonFormField<TaskPriority>(
                            value: priority,
                            decoration: const InputDecoration(labelText: 'Priority'),
                            items: TaskPriority.values
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(p.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() => priority = val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<TaskStatus>(
                            value: status == TaskStatus.overdue
                                ? TaskStatus.pending
                                : status,
                            decoration: const InputDecoration(labelText: 'Status'),
                            items: <TaskStatus>[
                              TaskStatus.pending,
                              TaskStatus.ongoing,
                              TaskStatus.completed,
                            ]
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() => status = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Deadline'),
                      subtitle: Text(_formatDate(dueDate)),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dueDate,
                          firstDate:
                              DateTime.now().subtract(const Duration(days: 60)),
                          lastDate: DateTime.now().add(const Duration(days: 730)),
                        );
                        if (picked != null) {
                          setDialogState(() => dueDate = picked);
                        }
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
                    if (titleCtrl.text.trim().isEmpty) return;
                    controller.saveTask(
                      existingId: existing?.id,
                      projectId: projectId,
                      title: titleCtrl.text,
                      description: descCtrl.text,
                      priority: priority,
                      status: status,
                      assigneeId: assigneeId,
                      dueDate: dueDate,
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Save Task'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteProject(SafetyProject project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text('Delete "${project.name}" and its linked tasks?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      controller.deleteProject(project.id);
    }
  }

  Color _projectStatusColor(ProjectStatus status, ColorScheme scheme) {
    switch (status) {
      case ProjectStatus.planning:
        return SaforaTheme.infoColor;
      case ProjectStatus.active:
        return scheme.primary;
      case ProjectStatus.atRisk:
        return SaforaTheme.criticalColor;
      case ProjectStatus.completed:
        return SaforaTheme.safeColor;
    }
  }

  Color _taskStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return SaforaTheme.infoColor;
      case TaskStatus.ongoing:
        return SaforaTheme.warningColor;
      case TaskStatus.overdue:
        return SaforaTheme.criticalColor;
      case TaskStatus.completed:
        return SaforaTheme.safeColor;
    }
  }

  Color _priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return SaforaTheme.infoColor;
      case TaskPriority.medium:
        return SaforaTheme.seedColor;
      case TaskPriority.high:
        return SaforaTheme.warningColor;
      case TaskPriority.critical:
        return SaforaTheme.criticalColor;
    }
  }

  String _formatDate(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
