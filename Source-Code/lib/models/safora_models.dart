import 'package:flutter/material.dart';

/// Disaster hazard categories supported across Safora.
enum HazardType {
  general('General', Icons.shield_outlined),
  earthquake('Earthquake', Icons.landslide_outlined),
  flood('Flood', Icons.water_outlined),
  fire('Fire', Icons.local_fire_department_outlined),
  cyclone('Cyclone', Icons.cyclone_outlined),
  heatwave('Heatwave', Icons.wb_sunny_outlined),
  medical('Medical', Icons.medical_services_outlined);

  const HazardType(this.label, this.icon);

  final String label;
  final IconData icon;

  static HazardType fromName(String? raw) {
    return HazardType.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => HazardType.general,
    );
  }
}

/// Preparedness phase for checklist tasks.
enum DisasterPhase {
  before('Before'),
  during('During'),
  after('After');

  const DisasterPhase(this.label);

  final String label;

  static DisasterPhase fromName(String? raw) {
    return DisasterPhase.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => DisasterPhase.before,
    );
  }
}

/// Severity level for alerts and incident reports.
enum AlertSeverity {
  critical('Critical'),
  warning('Warning'),
  advisory('Advisory');

  const AlertSeverity(this.label);

  final String label;

  static AlertSeverity fromName(String? raw) {
    return AlertSeverity.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => AlertSeverity.advisory,
    );
  }
}

/// Tracking status for user-submitted local incident reports.
enum IncidentStatus {
  open('Open'),
  monitoring('Monitoring'),
  resolved('Resolved');

  const IncidentStatus(this.label);

  final String label;

  static IncidentStatus fromName(String? raw) {
    return IncidentStatus.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => IncidentStatus.open,
    );
  }
}

/// Emergency kit item grouping.
enum KitCategory {
  waterFood('Water & Food', Icons.water_drop_outlined),
  firstAid('First Aid', Icons.healing_outlined),
  documents('Documents', Icons.folder_outlined),
  toolsLight('Tools & Light', Icons.flashlight_on_outlined),
  commsPower('Comms & Power', Icons.battery_charging_full_outlined);

  const KitCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static KitCategory fromName(String? raw) {
    return KitCategory.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => KitCategory.toolsLight,
    );
  }
}

/// App theme preference saved locally.
enum ThemePreference {
  system('System'),
  light('Light'),
  dark('Dark');

  const ThemePreference(this.label);

  final String label;

  ThemeMode get themeMode {
    switch (this) {
      case ThemePreference.light:
        return ThemeMode.light;
      case ThemePreference.dark:
        return ThemeMode.dark;
      case ThemePreference.system:
        return ThemeMode.system;
    }
  }

  static ThemePreference fromName(String? raw) {
    return ThemePreference.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => ThemePreference.system,
    );
  }
}

/// Simple local profile used to personalize greetings and SOS messages.
class UserProfile {
  const UserProfile({
    this.displayName = 'Safety Explorer',
    this.homeArea = 'Home Zone (Not Set)',
    this.themePreference = ThemePreference.system,
    this.sosActive = false,
    this.lastCheckInAt,
  });

  final String displayName;
  final String homeArea;
  final ThemePreference themePreference;
  final bool sosActive;
  final DateTime? lastCheckInAt;

  UserProfile copyWith({
    String? displayName,
    String? homeArea,
    ThemePreference? themePreference,
    bool? sosActive,
    DateTime? lastCheckInAt,
    bool clearLastCheckIn = false,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      homeArea: homeArea ?? this.homeArea,
      themePreference: themePreference ?? this.themePreference,
      sosActive: sosActive ?? this.sosActive,
      lastCheckInAt:
          clearLastCheckIn ? null : (lastCheckInAt ?? this.lastCheckInAt),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'displayName': displayName,
      'homeArea': homeArea,
      'themePreference': themePreference.name,
      'sosActive': sosActive,
      'lastCheckInAt': lastCheckInAt?.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawCheckIn = json['lastCheckInAt'] as String?;
    return UserProfile(
      displayName: (json['displayName'] as String?)?.trim().isNotEmpty == true
          ? (json['displayName'] as String).trim()
          : 'Safety Explorer',
      homeArea: (json['homeArea'] as String?)?.trim().isNotEmpty == true
          ? (json['homeArea'] as String).trim()
          : 'Home Zone (Not Set)',
      themePreference:
          ThemePreference.fromName(json['themePreference'] as String?),
      sosActive: json['sosActive'] as bool? ?? false,
      lastCheckInAt:
          rawCheckIn == null ? null : DateTime.tryParse(rawCheckIn),
    );
  }
}

/// A single actionable item in the preparedness checklist.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    required this.hazard,
    required this.phase,
    this.completed = false,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String description;
  final HazardType hazard;
  final DisasterPhase phase;
  final bool completed;
  final bool isCustom;

  ChecklistItem copyWith({
    String? title,
    String? description,
    HazardType? hazard,
    DisasterPhase? phase,
    bool? completed,
  }) {
    return ChecklistItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      hazard: hazard ?? this.hazard,
      phase: phase ?? this.phase,
      completed: completed ?? this.completed,
      isCustom: isCustom,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'hazard': hazard.name,
      'phase': phase.name,
      'completed': completed,
      'isCustom': isCustom,
    };
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      hazard: HazardType.fromName(json['hazard'] as String?),
      phase: DisasterPhase.fromName(json['phase'] as String?),
      completed: json['completed'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}

/// A supply item tracked inside the emergency go-bag / kit builder.
class KitItem {
  const KitItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantityHint,
    this.essential = true,
    this.packed = false,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final KitCategory category;
  final String quantityHint;
  final bool essential;
  final bool packed;
  final bool isCustom;

  KitItem copyWith({
    String? name,
    KitCategory? category,
    String? quantityHint,
    bool? essential,
    bool? packed,
  }) {
    return KitItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantityHint: quantityHint ?? this.quantityHint,
      essential: essential ?? this.essential,
      packed: packed ?? this.packed,
      isCustom: isCustom,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'category': category.name,
      'quantityHint': quantityHint,
      'essential': essential,
      'packed': packed,
      'isCustom': isCustom,
    };
  }

  factory KitItem.fromJson(Map<String, dynamic> json) {
    return KitItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: KitCategory.fromName(json['category'] as String?),
      quantityHint: json['quantityHint'] as String? ?? '',
      essential: json['essential'] as bool? ?? true,
      packed: json['packed'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}

/// Guided safety practice drill to build muscle memory before a disaster.
class SafetyDrill {
  const SafetyDrill({
    required this.id,
    required this.title,
    required this.hazard,
    required this.durationMinutes,
    required this.summary,
    required this.steps,
    this.completed = false,
  });

  final String id;
  final String title;
  final HazardType hazard;
  final int durationMinutes;
  final String summary;
  final List<String> steps;
  final bool completed;

  SafetyDrill copyWith({bool? completed}) {
    return SafetyDrill(
      id: id,
      title: title,
      hazard: hazard,
      durationMinutes: durationMinutes,
      summary: summary,
      steps: steps,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'hazard': hazard.name,
      'durationMinutes': durationMinutes,
      'summary': summary,
      'steps': steps,
      'completed': completed,
    };
  }

  factory SafetyDrill.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'] as List<dynamic>? ?? const <dynamic>[];
    return SafetyDrill(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      hazard: HazardType.fromName(json['hazard'] as String?),
      durationMinutes: json['durationMinutes'] as int? ?? 5,
      summary: json['summary'] as String? ?? '',
      steps: rawSteps.map((step) => step.toString()).toList(),
      completed: json['completed'] as bool? ?? false,
    );
  }
}

/// Disaster advisory shown in the Alerts feed.
class DisasterAlert {
  const DisasterAlert({
    required this.id,
    required this.title,
    required this.hazard,
    required this.severity,
    required this.area,
    required this.issuedAtLabel,
    required this.summary,
    required this.actions,
    this.isRead = false,
    this.isBookmarked = false,
    this.isDemo = true,
  });

  final String id;
  final String title;
  final HazardType hazard;
  final AlertSeverity severity;
  final String area;
  final String issuedAtLabel;
  final String summary;
  final List<String> actions;
  final bool isRead;
  final bool isBookmarked;
  final bool isDemo;

  DisasterAlert copyWith({
    bool? isRead,
    bool? isBookmarked,
  }) {
    return DisasterAlert(
      id: id,
      title: title,
      hazard: hazard,
      severity: severity,
      area: area,
      issuedAtLabel: issuedAtLabel,
      summary: summary,
      actions: actions,
      isRead: isRead ?? this.isRead,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isDemo: isDemo,
    );
  }
}

/// User-logged local hazard / incident report persisted offline.
class IncidentReport {
  const IncidentReport({
    required this.id,
    required this.title,
    required this.hazard,
    required this.severity,
    required this.location,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final HazardType hazard;
  final AlertSeverity severity;
  final String location;
  final String description;
  final IncidentStatus status;
  final DateTime createdAt;

  IncidentReport copyWith({IncidentStatus? status}) {
    return IncidentReport(
      id: id,
      title: title,
      hazard: hazard,
      severity: severity,
      location: location,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'hazard': hazard.name,
      'severity': severity.name,
      'location': location,
      'description': description,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory IncidentReport.fromJson(Map<String, dynamic> json) {
    return IncidentReport(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      hazard: HazardType.fromName(json['hazard'] as String?),
      severity: AlertSeverity.fromName(json['severity'] as String?),
      location: json['location'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: IncidentStatus.fromName(json['status'] as String?),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Trusted personal emergency contact stored offline.
class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.relation,
    required this.phone,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String relation;
  final String phone;
  final bool isPrimary;

  EmergencyContact copyWith({
    String? name,
    String? relation,
    String? phone,
    bool? isPrimary,
  }) {
    return EmergencyContact(
      id: id,
      name: name ?? this.name,
      relation: relation ?? this.relation,
      phone: phone ?? this.phone,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'relation': relation,
      'phone': phone,
      'isPrimary': isPrimary,
    };
  }

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      relation: json['relation'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }
}

/// Quick-reference emergency helpline directory entry.
class EmergencyHotline {
  const EmergencyHotline({
    required this.id,
    required this.label,
    required this.number,
    required this.description,
    required this.icon,
  });

  final String id;
  final String label;
  final String number;
  final String description;
  final IconData icon;
}

/// Static offline survival guide covering Before, During, and After actions.
class SafetyGuide {
  const SafetyGuide({
    required this.id,
    required this.title,
    required this.hazard,
    required this.subtitle,
    required this.beforeSteps,
    required this.duringSteps,
    required this.afterSteps,
    required this.dos,
    required this.donts,
  });

  final String id;
  final String title;
  final HazardType hazard;
  final String subtitle;
  final List<String> beforeSteps;
  final List<String> duringSteps;
  final List<String> afterSteps;
  final List<String> dos;
  final List<String> donts;
}

/// Saved record of an "I'm Safe" check-in message generated by the user.
class CheckInRecord {
  const CheckInRecord({
    required this.id,
    required this.message,
    required this.location,
    required this.timestamp,
  });

  final String id;
  final String message;
  final String location;
  final DateTime timestamp;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'message': message,
      'location': location,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CheckInRecord.fromJson(Map<String, dynamic> json) {
    return CheckInRecord(
      id: json['id'] as String? ?? '',
      message: json['message'] as String? ?? '',
      location: json['location'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

// =============================================================================
// Safety Management System Extensions (Auth, RBAC, Projects, Risks, Inspections)
// =============================================================================

/// Access control role for authenticated Safora users.
enum UserRole {
  admin('Admin'),
  user('User');

  const UserRole(this.label);

  final String label;

  static UserRole fromName(String? raw) {
    return UserRole.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => UserRole.user,
    );
  }
}

/// Authenticated user account stored offline with salted password hash.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.role,
    this.department = 'Field Operations',
    this.active = true,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final UserRole role;
  final String department;
  final bool active;
  final DateTime createdAt;

  AppUser copyWith({
    String? name,
    String? email,
    String? passwordHash,
    UserRole? role,
    String? department,
    bool? active,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      department: department ?? this.department,
      active: active ?? this.active,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'role': role.name,
      'department': department,
      'active': active,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'User',
      email: json['email'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      role: UserRole.fromName(json['role'] as String?),
      department: json['department'] as String? ?? 'Field Operations',
      active: json['active'] as bool? ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Priority level for action plans and project tasks.
enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High'),
  critical('Critical');

  const TaskPriority(this.label);

  final String label;

  static TaskPriority fromName(String? raw) {
    return TaskPriority.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => TaskPriority.medium,
    );
  }
}

/// Lifecycle status for tasks.
enum TaskStatus {
  pending('Pending'),
  ongoing('Ongoing'),
  completed('Completed'),
  overdue('Overdue');

  const TaskStatus(this.label);

  final String label;

  static TaskStatus fromName(String? raw) {
    return TaskStatus.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => TaskStatus.pending,
    );
  }
}

/// Overall health / phase status for safety projects.
enum ProjectStatus {
  planning('Planning'),
  active('Active'),
  atRisk('At Risk'),
  completed('Completed');

  const ProjectStatus(this.label);

  final String label;

  static ProjectStatus fromName(String? raw) {
    return ProjectStatus.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => ProjectStatus.active,
    );
  }
}

/// Milestone tracked inside a [SafetyProject].
class ProjectMilestone {
  const ProjectMilestone({
    required this.id,
    required this.title,
    required this.dueDate,
    this.completed = false,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final bool completed;

  ProjectMilestone copyWith({
    String? title,
    DateTime? dueDate,
    bool? completed,
  }) {
    return ProjectMilestone(
      id: id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'completed': completed,
    };
  }

  factory ProjectMilestone.fromJson(Map<String, dynamic> json) {
    return ProjectMilestone(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 7)),
      completed: json['completed'] as bool? ?? false,
    );
  }
}

/// Managed safety project with milestones and team assignment.
class SafetyProject {
  const SafetyProject({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.status,
    required this.assignedUserIds,
    required this.milestones,
    required this.createdAt,
    required this.targetDate,
  });

  final String id;
  final String name;
  final String description;
  final String location;
  final ProjectStatus status;
  final List<String> assignedUserIds;
  final List<ProjectMilestone> milestones;
  final DateTime createdAt;
  final DateTime targetDate;

  SafetyProject copyWith({
    String? name,
    String? description,
    String? location,
    ProjectStatus? status,
    List<String>? assignedUserIds,
    List<ProjectMilestone>? milestones,
    DateTime? targetDate,
  }) {
    return SafetyProject(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      status: status ?? this.status,
      assignedUserIds: assignedUserIds ?? this.assignedUserIds,
      milestones: milestones ?? this.milestones,
      createdAt: createdAt,
      targetDate: targetDate ?? this.targetDate,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'status': status.name,
      'assignedUserIds': assignedUserIds,
      'milestones': milestones.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'targetDate': targetDate.toIso8601String(),
    };
  }

  factory SafetyProject.fromJson(Map<String, dynamic> json) {
    final rawUsers = json['assignedUserIds'] as List<dynamic>? ?? const <dynamic>[];
    final rawMilestones = json['milestones'] as List<dynamic>? ?? const <dynamic>[];
    return SafetyProject(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? '',
      status: ProjectStatus.fromName(json['status'] as String?),
      assignedUserIds: rawUsers.map((e) => e.toString()).toList(),
      milestones: rawMilestones
          .whereType<Map<String, dynamic>>()
          .map(ProjectMilestone.fromJson)
          .where((m) => m.id.isNotEmpty)
          .toList(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      targetDate: DateTime.tryParse(json['targetDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 30)),
    );
  }
}

/// Task or action-plan item with priority, assignment, deadline, and status.
class ActionTask {
  const ActionTask({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.assigneeId,
    required this.dueDate,
    required this.createdAt,
    this.hazard = HazardType.general,
    this.isActionPlan = true,
  });

  final String id;
  final String projectId;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final String assigneeId;
  final DateTime dueDate;
  final DateTime createdAt;
  final HazardType hazard;
  final bool isActionPlan;

  /// Automatically reflects `overdue` when past [dueDate] and not completed.
  TaskStatus effectiveStatus([DateTime? reference]) {
    if (status == TaskStatus.completed) return TaskStatus.completed;
    final now = reference ?? DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    if (dueDate.isBefore(todayStart)) {
      return TaskStatus.overdue;
    }
    return status;
  }

  ActionTask copyWith({
    String? projectId,
    String? title,
    String? description,
    TaskPriority? priority,
    TaskStatus? status,
    String? assigneeId,
    DateTime? dueDate,
    HazardType? hazard,
    bool? isActionPlan,
  }) {
    return ActionTask(
      id: id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assigneeId: assigneeId ?? this.assigneeId,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
      hazard: hazard ?? this.hazard,
      isActionPlan: isActionPlan ?? this.isActionPlan,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'projectId': projectId,
      'title': title,
      'description': description,
      'priority': priority.name,
      'status': status.name,
      'assigneeId': assigneeId,
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'hazard': hazard.name,
      'isActionPlan': isActionPlan,
    };
  }

  factory ActionTask.fromJson(Map<String, dynamic> json) {
    return ActionTask(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priority: TaskPriority.fromName(json['priority'] as String?),
      status: TaskStatus.fromName(json['status'] as String?),
      assigneeId: json['assigneeId'] as String? ?? '',
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 3)),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      hazard: HazardType.fromName(json['hazard'] as String?),
      isActionPlan: json['isActionPlan'] as bool? ?? true,
    );
  }
}

/// Risk severity classification for hazard assessments.
enum RiskLevel {
  low('Low'),
  medium('Medium'),
  high('High'),
  critical('Critical');

  const RiskLevel(this.label);

  final String label;

  static RiskLevel fromName(String? raw) {
    return RiskLevel.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => RiskLevel.medium,
    );
  }
}

/// Identified hazard with likelihood x impact risk assessment and mitigation.
class HazardRisk {
  const HazardRisk({
    required this.id,
    required this.projectId,
    required this.title,
    required this.hazard,
    required this.likelihood,
    required this.impact,
    required this.severity,
    required this.priority,
    required this.mitigation,
    this.resolved = false,
    required this.createdAt,
  });

  final String id;
  final String projectId;
  final String title;
  final HazardType hazard;
  final int likelihood; // 1-5
  final int impact; // 1-5
  final RiskLevel severity;
  final TaskPriority priority;
  final String mitigation;
  final bool resolved;
  final DateTime createdAt;

  int get riskScore => (likelihood * impact).clamp(1, 25);

  HazardRisk copyWith({
    String? projectId,
    String? title,
    HazardType? hazard,
    int? likelihood,
    int? impact,
    RiskLevel? severity,
    TaskPriority? priority,
    String? mitigation,
    bool? resolved,
  }) {
    return HazardRisk(
      id: id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      hazard: hazard ?? this.hazard,
      likelihood: likelihood ?? this.likelihood,
      impact: impact ?? this.impact,
      severity: severity ?? this.severity,
      priority: priority ?? this.priority,
      mitigation: mitigation ?? this.mitigation,
      resolved: resolved ?? this.resolved,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'projectId': projectId,
      'title': title,
      'hazard': hazard.name,
      'likelihood': likelihood,
      'impact': impact,
      'severity': severity.name,
      'priority': priority.name,
      'mitigation': mitigation,
      'resolved': resolved,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory HazardRisk.fromJson(Map<String, dynamic> json) {
    return HazardRisk(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      hazard: HazardType.fromName(json['hazard'] as String?),
      likelihood: json['likelihood'] as int? ?? 3,
      impact: json['impact'] as int? ?? 3,
      severity: RiskLevel.fromName(json['severity'] as String?),
      priority: TaskPriority.fromName(json['priority'] as String?),
      mitigation: json['mitigation'] as String? ?? '',
      resolved: json['resolved'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Outcome of a safety inspection or line item.
enum InspectionResult {
  pass('Pass'),
  needsAction('Needs Action'),
  fail('Fail');

  const InspectionResult(this.label);

  final String label;

  static InspectionResult fromName(String? raw) {
    return InspectionResult.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => InspectionResult.needsAction,
    );
  }
}

/// Single line item inside a [SafetyInspection].
class InspectionCheckItem {
  const InspectionCheckItem({
    required this.label,
    required this.result,
  });

  final String label;
  final InspectionResult result;

  InspectionCheckItem copyWith({String? label, InspectionResult? result}) {
    return InspectionCheckItem(
      label: label ?? this.label,
      result: result ?? this.result,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'label': label,
      'result': result.name,
    };
  }

  factory InspectionCheckItem.fromJson(Map<String, dynamic> json) {
    return InspectionCheckItem(
      label: json['label'] as String? ?? '',
      result: InspectionResult.fromName(json['result'] as String?),
    );
  }
}

/// Safety inspection record with corrective actions.
class SafetyInspection {
  const SafetyInspection({
    required this.id,
    required this.projectId,
    required this.title,
    required this.inspectorName,
    required this.location,
    required this.date,
    required this.items,
    required this.correctiveAction,
    this.correctiveDone = false,
    required this.overallResult,
    this.notes = '',
  });

  final String id;
  final String projectId;
  final String title;
  final String inspectorName;
  final String location;
  final DateTime date;
  final List<InspectionCheckItem> items;
  final String correctiveAction;
  final bool correctiveDone;
  final InspectionResult overallResult;
  final String notes;

  SafetyInspection copyWith({
    String? title,
    String? location,
    List<InspectionCheckItem>? items,
    String? correctiveAction,
    bool? correctiveDone,
    InspectionResult? overallResult,
    String? notes,
  }) {
    return SafetyInspection(
      id: id,
      projectId: projectId,
      title: title ?? this.title,
      inspectorName: inspectorName,
      location: location ?? this.location,
      date: date,
      items: items ?? this.items,
      correctiveAction: correctiveAction ?? this.correctiveAction,
      correctiveDone: correctiveDone ?? this.correctiveDone,
      overallResult: overallResult ?? this.overallResult,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'projectId': projectId,
      'title': title,
      'inspectorName': inspectorName,
      'location': location,
      'date': date.toIso8601String(),
      'items': items.map((i) => i.toJson()).toList(),
      'correctiveAction': correctiveAction,
      'correctiveDone': correctiveDone,
      'overallResult': overallResult.name,
      'notes': notes,
    };
  }

  factory SafetyInspection.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const <dynamic>[];
    return SafetyInspection(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      inspectorName: json['inspectorName'] as String? ?? 'Inspector',
      location: json['location'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(InspectionCheckItem.fromJson)
          .where((i) => i.label.isNotEmpty)
          .toList(),
      correctiveAction: json['correctiveAction'] as String? ?? '',
      correctiveDone: json['correctiveDone'] as bool? ?? false,
      overallResult: InspectionResult.fromName(json['overallResult'] as String?),
      notes: json['notes'] as String? ?? '',
    );
  }
}

/// Unified search hit returned by global search across all Safora modules.
class GlobalSearchResult {
  const GlobalSearchResult({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.tabIndex,
    this.badgeText,
  });

  final String id;
  final String category;
  final String title;
  final String subtitle;
  final int tabIndex;
  final String? badgeText;
}

/// Priority assigned to an item in the action plan.
enum ActionPriority {
  high('High'),
  medium('Medium'),
  low('Low');

  const ActionPriority(this.label);

  final String label;

  static ActionPriority fromName(String? raw) {
    return ActionPriority.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => ActionPriority.medium,
    );
  }
}

/// A dated action item tracked independently from the preparedness checklist.
class ActionTask {
  const ActionTask({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    this.completed = false,
    this.isCustom = true,
  });

  final String id;
  final String title;
  final String description;
  final ActionPriority priority;
  final DateTime dueDate;
  final bool completed;
  final bool isCustom;

  bool get isOverdue {
    final today = DateTime.now();
    return !completed &&
        DateTime(dueDate.year, dueDate.month, dueDate.day)
            .isBefore(DateTime(today.year, today.month, today.day));
  }

  ActionTask copyWith({
    String? title,
    String? description,
    ActionPriority? priority,
    DateTime? dueDate,
    bool? completed,
  }) {
    return ActionTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      completed: completed ?? this.completed,
      isCustom: isCustom,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.name,
      'dueDate': dueDate.toIso8601String(),
      'completed': completed,
      'isCustom': isCustom,
    };
  }

  factory ActionTask.fromJson(Map<String, dynamic> json) {
    return ActionTask(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priority: ActionPriority.fromName(json['priority'] as String?),
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ??
          DateTime.now(),
      completed: json['completed'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}
