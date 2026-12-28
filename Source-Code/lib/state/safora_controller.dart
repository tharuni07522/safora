import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/safora_models.dart';
import '../services/auth_security.dart';
import '../services/safora_storage.dart';

/// Badge awarded automatically as the user reaches preparedness milestones.
class SafetyBadge {
  const SafetyBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final bool unlocked;
}

/// Result returned by [SaforaController.login] and [SaforaController.register].
class AuthResult {
  const AuthResult({required this.success, this.error});

  final bool success;
  final String? error;
}

/// Single source of truth for Safora's offline-first state, RBAC auth,
/// safety management CRUD, and readiness analytics.
class SaforaController extends ChangeNotifier {
  SaforaController({required SaforaStorage storage})
      : _storage = storage,
        _profile = const UserProfile(),
        _checklist = SeedData.initialChecklist(),
        _kitItems = SeedData.initialKitItems(),
        _drills = SeedData.initialDrills(),
        _alerts = SeedData.initialAlerts(),
        _guides = SeedData.safetyGuides(),
        _hotlines = SeedData.emergencyHotlines(),
        _reviewedGuideIds = <String>{},
        _incidents = SeedData.initialIncidents(),
        _contacts = <EmergencyContact>[],
        _checkIns = <CheckInRecord>[],
        _users = SeedData.initialUsers(),
        _projects = SeedData.initialProjects(),
        _tasks = SeedData.initialTasks(),
        _risks = SeedData.initialRisks(),
        _inspections = SeedData.initialInspections();

  final SaforaStorage _storage;

  UserProfile _profile;
  List<ChecklistItem> _checklist;
  List<KitItem> _kitItems;
  List<SafetyDrill> _drills;
  List<DisasterAlert> _alerts;
  final List<SafetyGuide> _guides;
  final List<EmergencyHotline> _hotlines;
  Set<String> _reviewedGuideIds;
  List<IncidentReport> _incidents;
  List<EmergencyContact> _contacts;
  List<CheckInRecord> _checkIns;
  List<AppUser> _users;
  String? _currentUserId;
  DateTime? _sessionStartedAt;
  List<SafetyProject> _projects;
  List<ActionTask> _tasks;
  List<HazardRisk> _risks;
  List<SafetyInspection> _inspections;
  bool _initialized = false;

  // ---------------------------------------------------------------------------
  // Read-only state & Auth getters
  // ---------------------------------------------------------------------------

  bool get initialized => _initialized;
  UserProfile get profile => _profile;
  List<ChecklistItem> get checklist => List<ChecklistItem>.unmodifiable(_checklist);
  List<KitItem> get kitItems => List<KitItem>.unmodifiable(_kitItems);
  List<SafetyDrill> get drills => List<SafetyDrill>.unmodifiable(_drills);
  List<DisasterAlert> get alerts => List<DisasterAlert>.unmodifiable(_alerts);
  List<SafetyGuide> get guides => List<SafetyGuide>.unmodifiable(_guides);
  List<EmergencyHotline> get hotlines => List<EmergencyHotline>.unmodifiable(_hotlines);
  Set<String> get reviewedGuideIds => Set<String>.unmodifiable(_reviewedGuideIds);
  List<IncidentReport> get incidents => List<IncidentReport>.unmodifiable(_incidents);
  List<EmergencyContact> get contacts => List<EmergencyContact>.unmodifiable(_contacts);
  List<CheckInRecord> get checkIns => List<CheckInRecord>.unmodifiable(_checkIns);

  List<AppUser> get users => List<AppUser>.unmodifiable(_users);
  List<SafetyProject> get projects => List<SafetyProject>.unmodifiable(_projects);
  List<ActionTask> get tasks => List<ActionTask>.unmodifiable(_tasks);
  List<HazardRisk> get risks => List<HazardRisk>.unmodifiable(_risks);
  List<SafetyInspection> get inspections =>
      List<SafetyInspection>.unmodifiable(_inspections);

  AppUser? get currentUser {
    if (_currentUserId == null) return null;
    for (final user in _users) {
      if (user.id == _currentUserId && user.active) return user;
    }
    return null;
  }

  bool get isAuthenticated => currentUser != null;
  bool get isAdmin => currentUser?.role == UserRole.admin;
  bool get canManageProjects => isAdmin;
  bool get canManageUsers => isAdmin;
  DateTime? get sessionStartedAt => _sessionStartedAt;

  /// Compliance percentage combining inspections passed, mitigated risks,
  /// completed tasks, and overall readiness.
  int get complianceScorePercent {
    final insTotal = _inspections.length;
    final insScore = insTotal == 0
        ? 1.0
        : _inspections
                .where(
                  (i) =>
                      i.overallResult == InspectionResult.pass ||
                      i.correctiveDone,
                )
                .length /
            insTotal;
    final riskTotal = _risks.length;
    final riskScore = riskTotal == 0
        ? 1.0
        : _risks.where((r) => r.resolved).length / riskTotal;
    final taskTotal = _tasks.length;
    final taskScore = taskTotal == 0
        ? 1.0
        : _tasks.where((t) => t.status == TaskStatus.completed).length /
            taskTotal;
    final combined = (insScore * 0.35) +
        (riskScore * 0.25) +
        (taskScore * 0.20) +
        (overallProgress * 0.20);
    return (combined.clamp(0.0, 1.0) * 100).round();
  }

  int get unreadAlertsCount => _alerts.where((item) => !item.isRead).length;
  int get completedChecklistCount =>
      _checklist.where((item) => item.completed).length;
  int get packedKitCount => _kitItems.where((item) => item.packed).length;
  int get completedDrillsCount =>
      _drills.where((item) => item.completed).length;
  int get reviewedGuidesCount => _reviewedGuideIds.length;

  // ---------------------------------------------------------------------------
  // Safety Readiness & Project Progress Analytics
  // ---------------------------------------------------------------------------

  double get checklistProgress =>
      _checklist.isEmpty ? 0 : completedChecklistCount / _checklist.length;

  double get kitProgress =>
      _kitItems.isEmpty ? 0 : packedKitCount / _kitItems.length;

  double get drillsProgress =>
      _drills.isEmpty ? 0 : completedDrillsCount / _drills.length;

  double get guidesProgress =>
      _guides.isEmpty ? 0 : reviewedGuidesCount / _guides.length;

  /// Full contacts score unlocks once at least 2 trusted contacts are saved.
  double get contactsProgress => (_contacts.length / 2).clamp(0.0, 1.0);

  /// Weighted overall safety readiness score from 0.0 to 1.0.
  double get overallProgress {
    final weighted = (checklistProgress * 0.30) +
        (kitProgress * 0.25) +
        (drillsProgress * 0.20) +
        (guidesProgress * 0.15) +
        (contactsProgress * 0.10);
    return weighted.clamp(0.0, 1.0);
  }

  int get overallScorePercent => (overallProgress * 100).round();

  String get readinessTier {
    final score = overallScorePercent;
    if (score >= 85) return 'Guardian';
    if (score >= 60) return 'Resilient';
    if (score >= 35) return 'Prepared';
    return 'Starter';
  }

  Map<TaskStatus, int> get taskCountsByStatus {
    final counts = <TaskStatus, int>{
      TaskStatus.pending: 0,
      TaskStatus.ongoing: 0,
      TaskStatus.overdue: 0,
      TaskStatus.completed: 0,
    };
    final now = DateTime.now();
    for (final task in _tasks) {
      final status = task.effectiveStatus(now);
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return counts;
  }

  Map<RiskLevel, int> get riskCountsBySeverity {
    final counts = <RiskLevel, int>{
      RiskLevel.low: 0,
      RiskLevel.medium: 0,
      RiskLevel.high: 0,
      RiskLevel.critical: 0,
    };
    for (final risk in _risks.where((r) => !r.resolved)) {
      counts[risk.severity] = (counts[risk.severity] ?? 0) + 1;
    }
    return counts;
  }

  int get openRisksCount => _risks.where((r) => !r.resolved).length;

  int get criticalRisksCount =>
      _risks.where((r) => !r.resolved && r.severity == RiskLevel.critical).length;

  int get openIncidentsCount =>
      _incidents.where((i) => i.status != IncidentStatus.resolved).length;

  int get openCorrectiveActionsCount => _inspections
      .where((i) => !i.correctiveDone && i.correctiveAction.trim().isNotEmpty)
      .length;

  double projectProgress(String projectId) {
    SafetyProject? project;
    for (final item in _projects) {
      if (item.id == projectId) {
        project = item;
        break;
      }
    }
    final projTasks = _tasks.where((t) => t.projectId == projectId).toList();
    final milestones = project?.milestones ?? const <ProjectMilestone>[];
    final total = projTasks.length + milestones.length;
    if (total == 0) {
      return project?.status == ProjectStatus.completed ? 1.0 : 0.0;
    }
    final doneTasks =
        projTasks.where((t) => t.status == TaskStatus.completed).length;
    final doneMilestones = milestones.where((m) => m.completed).length;
    return (doneTasks + doneMilestones) / total;
  }

  int projectProgressPercent(String projectId) =>
      (projectProgress(projectId) * 100).round();

  double get overallProjectProgress {
    if (_projects.isEmpty) return 0.0;
    var sum = 0.0;
    for (final project in _projects) {
      sum += projectProgress(project.id);
    }
    return (sum / _projects.length).clamp(0.0, 1.0);
  }

  int get overallProjectCompletionPercent =>
      (overallProjectProgress * 100).round();

  String get safetyStatusLabel {
    if (_profile.sosActive || criticalRisksCount > 0) {
      return 'Action Required';
    }
    if ((taskCountsByStatus[TaskStatus.overdue] ?? 0) > 0 ||
        openIncidentsCount > 0) {
      return 'Monitor Closely';
    }
    return 'Nominal';
  }

  String get nextStepHint {
    if ((taskCountsByStatus[TaskStatus.overdue] ?? 0) > 0) {
      return 'Resolve overdue safety tasks in the Projects tab.';
    }
    if (_contacts.isEmpty) {
      return 'Add at least 1 emergency contact in the SOS tab.';
    }
    if (kitProgress < 0.5) {
      return 'Pack essential supplies in your Emergency Kit.';
    }
    if (completedDrillsCount < 2) {
      return 'Complete another guided Safety Drill in Readiness.';
    }
    if (reviewedGuidesCount < 2) {
      return 'Review an offline survival guide in the Guides tab.';
    }
    if (checklistProgress < 1.0) {
      return 'Finish your remaining readiness checklist tasks.';
    }
    return 'Great work! Keep inspections and contacts reviewed monthly.';
  }

  List<SafetyBadge> get badges {
    return <SafetyBadge>[
      SafetyBadge(
        id: 'bdg-first-step',
        title: 'First Step',
        description: 'Completed at least 1 checklist task.',
        unlocked: completedChecklistCount >= 1,
      ),
      SafetyBadge(
        id: 'bdg-kit-starter',
        title: 'Go-Bag Builder',
        description: 'Packed 5 or more emergency kit items.',
        unlocked: packedKitCount >= 5,
      ),
      SafetyBadge(
        id: 'bdg-drill-pro',
        title: 'Drill Ready',
        description: 'Completed 2 or more safety drills.',
        unlocked: completedDrillsCount >= 2,
      ),
      SafetyBadge(
        id: 'bdg-circle',
        title: 'Safety Circle',
        description: 'Saved 2+ trusted emergency contacts.',
        unlocked: _contacts.length >= 2,
      ),
      SafetyBadge(
        id: 'bdg-scholar',
        title: 'Offline Scholar',
        description: 'Reviewed 3+ survival guides.',
        unlocked: reviewedGuidesCount >= 3,
      ),
      SafetyBadge(
        id: 'bdg-guardian',
        title: 'Safora Guardian',
        description: 'Reached 85% overall readiness.',
        unlocked: overallScorePercent >= 85,
      ),
    ];
  }

  String userNameById(String userId) {
    for (final user in _users) {
      if (user.id == userId) return user.name;
    }
    return 'Unassigned';
  }

  String projectNameById(String projectId) {
    for (final project in _projects) {
      if (project.id == projectId) return project.name;
    }
    return 'General Operations';
  }

  // ---------------------------------------------------------------------------
  // Loading & Persistence
  // ---------------------------------------------------------------------------

  Future<void> load() async {
    final raw = await _storage.read();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _restoreFromJson(decoded);
      } catch (_) {
        // Keep clean seed defaults if stored data is malformed.
      }
    }
    _initialized = true;
    notifyListeners();
  }

  void _restoreFromJson(Map<String, dynamic> json) {
    final profileJson = json['profile'];
    if (profileJson is Map<String, dynamic>) {
      _profile = UserProfile.fromJson(profileJson);
    }

    final rawUsers = json['users'];
    if (rawUsers is List<dynamic> && rawUsers.isNotEmpty) {
      _users = rawUsers
          .whereType<Map<String, dynamic>>()
          .map(AppUser.fromJson)
          .where((u) => u.id.isNotEmpty && u.email.isNotEmpty)
          .toList();
    }
    _currentUserId = json['currentUserId'] as String?;
    final rawSession = json['sessionStartedAt'] as String?;
    _sessionStartedAt = rawSession == null ? null : DateTime.tryParse(rawSession);

    final rawProjects = json['projects'];
    if (rawProjects is List<dynamic>) {
      _projects = rawProjects
          .whereType<Map<String, dynamic>>()
          .map(SafetyProject.fromJson)
          .where((p) => p.id.isNotEmpty && p.name.isNotEmpty)
          .toList();
    }

    final rawTasks = json['tasks'];
    if (rawTasks is List<dynamic>) {
      _tasks = rawTasks
          .whereType<Map<String, dynamic>>()
          .map(ActionTask.fromJson)
          .where((t) => t.id.isNotEmpty && t.title.isNotEmpty)
          .toList();
    }

    final rawRisks = json['risks'];
    if (rawRisks is List<dynamic>) {
      _risks = rawRisks
          .whereType<Map<String, dynamic>>()
          .map(HazardRisk.fromJson)
          .where((r) => r.id.isNotEmpty && r.title.isNotEmpty)
          .toList();
    }

    final rawInspections = json['inspections'];
    if (rawInspections is List<dynamic>) {
      _inspections = rawInspections
          .whereType<Map<String, dynamic>>()
          .map(SafetyInspection.fromJson)
          .where((i) => i.id.isNotEmpty && i.title.isNotEmpty)
          .toList();
    }

    final rawChecklist = json['checklist'];
    if (rawChecklist is List<dynamic> && rawChecklist.isNotEmpty) {
      _checklist = rawChecklist
          .whereType<Map<String, dynamic>>()
          .map(ChecklistItem.fromJson)
          .where((item) => item.id.isNotEmpty && item.title.isNotEmpty)
          .toList();
    }

    final rawKit = json['kitItems'];
    if (rawKit is List<dynamic> && rawKit.isNotEmpty) {
      _kitItems = rawKit
          .whereType<Map<String, dynamic>>()
          .map(KitItem.fromJson)
          .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
          .toList();
    }

    final rawDrills = json['drills'];
    if (rawDrills is List<dynamic> && rawDrills.isNotEmpty) {
      _drills = rawDrills
          .whereType<Map<String, dynamic>>()
          .map(SafetyDrill.fromJson)
          .where((item) => item.id.isNotEmpty && item.title.isNotEmpty)
          .toList();
    }

    final rawReadAlerts =
        (json['readAlertIds'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => e.toString())
            .toSet();
    final rawBookmarkedAlerts =
        (json['bookmarkedAlertIds'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => e.toString())
            .toSet();
    _alerts = SeedData.initialAlerts()
        .map(
          (alert) => alert.copyWith(
            isRead: rawReadAlerts.contains(alert.id),
            isBookmarked: rawBookmarkedAlerts.contains(alert.id),
          ),
        )
        .toList();

    _reviewedGuideIds =
        (json['reviewedGuideIds'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => e.toString())
            .toSet();

    final rawIncidents = json['incidents'];
    if (rawIncidents is List<dynamic>) {
      _incidents = rawIncidents
          .whereType<Map<String, dynamic>>()
          .map(IncidentReport.fromJson)
          .where((item) => item.id.isNotEmpty && item.title.isNotEmpty)
          .toList();
    }

    final rawContacts = json['contacts'];
    if (rawContacts is List<dynamic>) {
      _contacts = rawContacts
          .whereType<Map<String, dynamic>>()
          .map(EmergencyContact.fromJson)
          .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
          .toList();
    }

    final rawCheckIns = json['checkIns'];
    if (rawCheckIns is List<dynamic>) {
      _checkIns = rawCheckIns
          .whereType<Map<String, dynamic>>()
          .map(CheckInRecord.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList();
    }
  }

  Future<void> _persist() async {
    final payload = <String, dynamic>{
      'profile': _profile.toJson(),
      'currentUserId': _currentUserId,
      'sessionStartedAt': _sessionStartedAt?.toIso8601String(),
      'users': _users.map((u) => u.toJson()).toList(),
      'projects': _projects.map((p) => p.toJson()).toList(),
      'tasks': _tasks.map((t) => t.toJson()).toList(),
      'risks': _risks.map((r) => r.toJson()).toList(),
      'inspections': _inspections.map((i) => i.toJson()).toList(),
      'checklist': _checklist.map((item) => item.toJson()).toList(),
      'kitItems': _kitItems.map((item) => item.toJson()).toList(),
      'drills': _drills.map((item) => item.toJson()).toList(),
      'readAlertIds': _alerts
          .where((item) => item.isRead)
          .map((item) => item.id)
          .toList(),
      'bookmarkedAlertIds': _alerts
          .where((item) => item.isBookmarked)
          .map((item) => item.id)
          .toList(),
      'reviewedGuideIds': _reviewedGuideIds.toList(),
      'incidents': _incidents.map((item) => item.toJson()).toList(),
      'contacts': _contacts.map((item) => item.toJson()).toList(),
      'checkIns': _checkIns.map((item) => item.toJson()).toList(),
    };
    await _storage.write(jsonEncode(payload));
  }

  void _updateAndSave(VoidCallback mutate) {
    mutate();
    notifyListeners();
    _persist();
  }

  String _generateId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}';
  }

  // ---------------------------------------------------------------------------
  // Authentication & Role-Based Access Control (RBAC)
  // ---------------------------------------------------------------------------

  AuthResult login({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (!AuthSecurity.isValidEmail(normalizedEmail)) {
      return const AuthResult(
        success: false,
        error: 'Enter a valid email address.',
      );
    }
    if (password.isEmpty) {
      return const AuthResult(
        success: false,
        error: 'Password is required.',
      );
    }

    AppUser? matched;
    for (final user in _users) {
      if (user.email.toLowerCase() == normalizedEmail) {
        matched = user;
        break;
      }
    }

    if (matched == null ||
        !AuthSecurity.verifyPassword(password, matched.passwordHash)) {
      return const AuthResult(
        success: false,
        error: 'Invalid email or password.',
      );
    }
    if (!matched.active) {
      return const AuthResult(
        success: false,
        error: 'This account has been deactivated by an administrator.',
      );
    }

    _updateAndSave(() {
      _currentUserId = matched!.id;
      _sessionStartedAt = DateTime.now();
      _profile = _profile.copyWith(displayName: matched.name);
    });
    return const AuthResult(success: true);
  }

  /// Resets the password for an existing account identified by [email].
  AuthResult resetPassword({
    required String email,
    required String newPassword,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (!AuthSecurity.isValidEmail(normalizedEmail)) {
      return const AuthResult(
        success: false,
        error: 'Enter a valid registered email address.',
      );
    }
    if (newPassword.length < 6) {
      return const AuthResult(
        success: false,
        error: 'New password must be at least 6 characters.',
      );
    }
    final index = _users.indexWhere(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );
    if (index == -1) {
      return const AuthResult(
        success: false,
        error: 'No account found with that email address.',
      );
    }
    final newHash = AuthSecurity.hashPassword(newPassword);
    _updateAndSave(() {
      _users = _users
          .map(
            (u) => u.email.toLowerCase() == normalizedEmail
                ? u.copyWith(passwordHash: newHash)
                : u,
          )
          .toList();
    });
    return const AuthResult(success: true);
  }

  /// Updates the currently signed-in user's editable profile details and avatar.
  void updateCurrentUserProfile({
    String? name,
    String? department,
    String? phone,
    int? avatarColorValue,
    String? photoUrl,
  }) {
    final activeId = _currentUserId;
    if (activeId == null) return;
    _updateAndSave(() {
      _users = _users.map((u) {
        if (u.id != activeId) return u;
        return u.copyWith(
          name: (name != null && name.trim().isNotEmpty) ? name.trim() : u.name,
          department: department?.trim() ?? u.department,
          phone: phone?.trim() ?? u.phone,
          avatarColorValue: avatarColorValue ?? u.avatarColorValue,
          photoUrl: photoUrl?.trim() ?? u.photoUrl,
        );
      }).toList();
      if (name != null && name.trim().isNotEmpty) {
        _profile = _profile.copyWith(displayName: name.trim());
      }
    });
  }

  AuthResult register({
    required String name,
    required String email,
    required String password,
    String department = 'Field Operations',
    UserRole role = UserRole.user,
    bool signInAfterRegister = true,
  }) {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (trimmedName.length < 2) {
      return const AuthResult(
        success: false,
        error: 'Enter your full name (at least 2 characters).',
      );
    }
    if (!AuthSecurity.isValidEmail(normalizedEmail)) {
      return const AuthResult(
        success: false,
        error: 'Enter a valid email address.',
      );
    }
    if (password.length < 6) {
      return const AuthResult(
        success: false,
        error: 'Password must be at least 6 characters.',
      );
    }
    if (_users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return const AuthResult(
        success: false,
        error: 'An account with this email already exists.',
      );
    }

    final newUser = AppUser(
      id: _generateId('usr'),
      name: trimmedName,
      email: normalizedEmail,
      passwordHash: AuthSecurity.hashPassword(password),
      role: role,
      department: department.trim().isEmpty
          ? 'Field Operations'
          : department.trim(),
      createdAt: DateTime.now(),
    );

    _updateAndSave(() {
      _users = <AppUser>[..._users, newUser];
      if (signInAfterRegister) {
        _currentUserId = newUser.id;
        _sessionStartedAt = DateTime.now();
        _profile = _profile.copyWith(displayName: newUser.name);
      }
    });
    return const AuthResult(success: true);
  }

  void logout() {
    _updateAndSave(() {
      _currentUserId = null;
      _sessionStartedAt = null;
    });
  }

  // Admin User Management
  bool updateUserRole(String userId, UserRole role) {
    if (!isAdmin) return false;
    _updateAndSave(() {
      _users = _users
          .map((u) => u.id == userId ? u.copyWith(role: role) : u)
          .toList();
    });
    return true;
  }

  bool toggleUserActive(String userId) {
    if (!isAdmin || userId == _currentUserId) return false;
    _updateAndSave(() {
      _users = _users
          .map((u) => u.id == userId ? u.copyWith(active: !u.active) : u)
          .toList();
    });
    return true;
  }

  bool deleteUser(String userId) {
    if (!isAdmin || userId == _currentUserId) return false;
    _updateAndSave(() {
      _users = _users.where((u) => u.id != userId).toList();
    });
    return true;
  }

  // ---------------------------------------------------------------------------
  // Projects & Milestones CRUD
  // ---------------------------------------------------------------------------

  void saveProject({
    String? existingId,
    required String name,
    required String description,
    required String location,
    required ProjectStatus status,
    required List<String> assignedUserIds,
    required DateTime targetDate,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;

    _updateAndSave(() {
      if (existingId != null) {
        _projects = _projects
            .map(
              (p) => p.id == existingId
                  ? p.copyWith(
                      name: trimmedName,
                      description: description.trim(),
                      location: location.trim().isEmpty
                          ? 'Main Site'
                          : location.trim(),
                      status: status,
                      assignedUserIds: assignedUserIds,
                      targetDate: targetDate,
                    )
                  : p,
            )
            .toList();
      } else {
        _projects = <SafetyProject>[
          SafetyProject(
            id: _generateId('prj'),
            name: trimmedName,
            description: description.trim().isEmpty
                ? 'Safety initiative & risk mitigation project.'
                : description.trim(),
            location: location.trim().isEmpty ? 'Main Site' : location.trim(),
            status: status,
            assignedUserIds: assignedUserIds,
            milestones: const <ProjectMilestone>[],
            createdAt: DateTime.now(),
            targetDate: targetDate,
          ),
          ..._projects,
        ];
      }
    });
  }

  void deleteProject(String projectId) {
    if (!isAdmin) return;
    _updateAndSave(() {
      _projects = _projects.where((p) => p.id != projectId).toList();
      _tasks = _tasks.where((t) => t.projectId != projectId).toList();
    });
  }

  void addMilestone({
    required String projectId,
    required String title,
    required DateTime dueDate,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _updateAndSave(() {
      _projects = _projects.map((p) {
        if (p.id != projectId) return p;
        return p.copyWith(
          milestones: <ProjectMilestone>[
            ...p.milestones,
            ProjectMilestone(
              id: _generateId('ms'),
              title: trimmed,
              dueDate: dueDate,
            ),
          ],
        );
      }).toList();
    });
  }

  void toggleMilestone(String projectId, String milestoneId) {
    _updateAndSave(() {
      _projects = _projects.map((p) {
        if (p.id != projectId) return p;
        return p.copyWith(
          milestones: p.milestones
              .map(
                (m) => m.id == milestoneId
                    ? m.copyWith(completed: !m.completed)
                    : m,
              )
              .toList(),
        );
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Action Plan & Task Management CRUD
  // ---------------------------------------------------------------------------

  void saveTask({
    String? existingId,
    required String projectId,
    required String title,
    required String description,
    required TaskPriority priority,
    required TaskStatus status,
    required String assigneeId,
    required DateTime dueDate,
    HazardType hazard = HazardType.general,
    bool isActionPlan = true,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    _updateAndSave(() {
      if (existingId != null) {
        _tasks = _tasks
            .map(
              (t) => t.id == existingId
                  ? t.copyWith(
                      projectId: projectId,
                      title: trimmedTitle,
                      description: description.trim(),
                      priority: priority,
                      status: status,
                      assigneeId: assigneeId,
                      dueDate: dueDate,
                      hazard: hazard,
                      isActionPlan: isActionPlan,
                    )
                  : t,
            )
            .toList();
      } else {
        _tasks = <ActionTask>[
          ActionTask(
            id: _generateId('tsk'),
            projectId: projectId,
            title: trimmedTitle,
            description: description.trim().isEmpty
                ? 'Assigned safety action item.'
                : description.trim(),
            priority: priority,
            status: status,
            assigneeId: assigneeId,
            dueDate: dueDate,
            createdAt: DateTime.now(),
            hazard: hazard,
            isActionPlan: isActionPlan,
          ),
          ..._tasks,
        ];
      }
    });
  }

  void updateTaskStatus(String taskId, TaskStatus status) {
    _updateAndSave(() {
      _tasks = _tasks
          .map((t) => t.id == taskId ? t.copyWith(status: status) : t)
          .toList();
    });
  }

  void deleteTask(String taskId) {
    _updateAndSave(() {
      _tasks = _tasks.where((t) => t.id != taskId).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Hazard Identification & Risk Assessment CRUD
  // ---------------------------------------------------------------------------

  void saveRisk({
    String? existingId,
    required String projectId,
    required String title,
    required HazardType hazard,
    required int likelihood,
    required int impact,
    required RiskLevel severity,
    required TaskPriority priority,
    required String mitigation,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    _updateAndSave(() {
      if (existingId != null) {
        _risks = _risks
            .map(
              (r) => r.id == existingId
                  ? r.copyWith(
                      projectId: projectId,
                      title: trimmed,
                      hazard: hazard,
                      likelihood: likelihood,
                      impact: impact,
                      severity: severity,
                      priority: priority,
                      mitigation: mitigation.trim(),
                    )
                  : r,
            )
            .toList();
      } else {
        _risks = <HazardRisk>[
          HazardRisk(
            id: _generateId('rsk'),
            projectId: projectId,
            title: trimmed,
            hazard: hazard,
            likelihood: likelihood,
            impact: impact,
            severity: severity,
            priority: priority,
            mitigation: mitigation.trim().isEmpty
                ? 'Monitor and apply standard PPE / engineering controls.'
                : mitigation.trim(),
            createdAt: DateTime.now(),
          ),
          ..._risks,
        ];
      }
    });
  }

  void toggleRiskResolved(String riskId) {
    _updateAndSave(() {
      _risks = _risks
          .map((r) => r.id == riskId ? r.copyWith(resolved: !r.resolved) : r)
          .toList();
    });
  }

  void deleteRisk(String riskId) {
    _updateAndSave(() {
      _risks = _risks.where((r) => r.id != riskId).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Safety Inspections & Corrective Actions CRUD
  // ---------------------------------------------------------------------------

  void addInspection({
    required String projectId,
    required String title,
    required String location,
    required List<InspectionCheckItem> items,
    required String correctiveAction,
    String notes = '',
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    final hasFail = items.any((i) => i.result == InspectionResult.fail);
    final hasAction = items.any((i) => i.result == InspectionResult.needsAction);
    final overall = hasFail
        ? InspectionResult.fail
        : (hasAction ? InspectionResult.needsAction : InspectionResult.pass);

    _updateAndSave(() {
      _inspections = <SafetyInspection>[
        SafetyInspection(
          id: _generateId('ins'),
          projectId: projectId,
          title: trimmed,
          inspectorName: currentUser?.name ?? _profile.displayName,
          location: location.trim().isEmpty ? _profile.homeArea : location.trim(),
          date: DateTime.now(),
          items: items,
          correctiveAction: correctiveAction.trim(),
          correctiveDone: correctiveAction.trim().isEmpty,
          overallResult: overall,
          notes: notes.trim(),
        ),
        ..._inspections,
      ];
    });
  }

  void toggleInspectionCorrectiveDone(String inspectionId) {
    _updateAndSave(() {
      _inspections = _inspections
          .map(
            (ins) => ins.id == inspectionId
                ? ins.copyWith(correctiveDone: !ins.correctiveDone)
                : ins,
          )
          .toList();
    });
  }

  void deleteInspection(String inspectionId) {
    _updateAndSave(() {
      _inspections = _inspections.where((i) => i.id != inspectionId).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Global Search across all Safora modules
  // ---------------------------------------------------------------------------

  List<GlobalSearchResult> globalSearch(String query, {String? categoryFilter}) {
    final q = query.trim().toLowerCase();
    final results = <GlobalSearchResult>[];

    bool matches(String text) => q.isEmpty || text.toLowerCase().contains(q);
    bool allow(String cat) =>
        categoryFilter == null || categoryFilter == 'All' || categoryFilter == cat;

    if (allow('Projects')) {
      for (final p in _projects) {
        if (matches('${p.name} ${p.description} ${p.location}')) {
          results.add(
            GlobalSearchResult(
              id: p.id,
              category: 'Projects',
              title: p.name,
              subtitle: '${p.location} • ${projectProgressPercent(p.id)}% done',
              tabIndex: 1,
              badgeText: p.status.label,
            ),
          );
        }
      }
    }

    if (allow('Tasks')) {
      for (final t in _tasks) {
        if (matches('${t.title} ${t.description} ${userNameById(t.assigneeId)}')) {
          results.add(
            GlobalSearchResult(
              id: t.id,
              category: 'Tasks',
              title: t.title,
              subtitle:
                  '${projectNameById(t.projectId)} • ${userNameById(t.assigneeId)}',
              tabIndex: 1,
              badgeText: t.effectiveStatus().label,
            ),
          );
        }
      }
    }

    if (allow('Risks')) {
      for (final r in _risks) {
        if (matches('${r.title} ${r.mitigation} ${r.hazard.label}')) {
          results.add(
            GlobalSearchResult(
              id: r.id,
              category: 'Risks',
              title: r.title,
              subtitle: '${r.hazard.label} • Score ${r.riskScore}/25',
              tabIndex: 2,
              badgeText: r.severity.label,
            ),
          );
        }
      }
    }

    if (allow('Inspections')) {
      for (final ins in _inspections) {
        if (matches('${ins.title} ${ins.location} ${ins.correctiveAction}')) {
          results.add(
            GlobalSearchResult(
              id: ins.id,
              category: 'Inspections',
              title: ins.title,
              subtitle: '${ins.location} • ${ins.inspectorName}',
              tabIndex: 2,
              badgeText: ins.overallResult.label,
            ),
          );
        }
      }
    }

    if (allow('Incidents')) {
      for (final inc in _incidents) {
        if (matches('${inc.title} ${inc.location} ${inc.description}')) {
          results.add(
            GlobalSearchResult(
              id: inc.id,
              category: 'Incidents',
              title: inc.title,
              subtitle: '${inc.location} • ${inc.hazard.label}',
              tabIndex: 2,
              badgeText: inc.status.label,
            ),
          );
        }
      }
    }

    if (allow('Alerts')) {
      for (final alt in _alerts) {
        if (matches('${alt.title} ${alt.area} ${alt.summary}')) {
          results.add(
            GlobalSearchResult(
              id: alt.id,
              category: 'Alerts',
              title: alt.title,
              subtitle: alt.area,
              tabIndex: 2,
              badgeText: alt.severity.label,
            ),
          );
        }
      }
    }

    if (allow('Guides')) {
      for (final gd in _guides) {
        if (matches('${gd.title} ${gd.subtitle} ${gd.hazard.label}')) {
          results.add(
            GlobalSearchResult(
              id: gd.id,
              category: 'Guides',
              title: gd.title,
              subtitle: gd.subtitle,
              tabIndex: 4,
              badgeText: gd.hazard.label,
            ),
          );
        }
      }
    }

    return results;
  }

  // ---------------------------------------------------------------------------
  // Profile & Settings actions
  // ---------------------------------------------------------------------------

  void updateProfile({
    String? displayName,
    String? homeArea,
    ThemePreference? themePreference,
  }) {
    _updateAndSave(() {
      _profile = _profile.copyWith(
        displayName: displayName?.trim().isEmpty == true
            ? 'Safety Explorer'
            : displayName?.trim(),
        homeArea: homeArea?.trim().isEmpty == true
            ? 'Home Zone (Not Set)'
            : homeArea?.trim(),
        themePreference: themePreference,
      );
    });
  }

  void setSosActive(bool active) {
    _updateAndSave(() {
      _profile = _profile.copyWith(sosActive: active);
    });
  }

  Future<void> resetAllData() async {
    await _storage.clear();
    _profile = const UserProfile();
    _checklist = SeedData.initialChecklist();
    _kitItems = SeedData.initialKitItems();
    _drills = SeedData.initialDrills();
    _alerts = SeedData.initialAlerts();
    _reviewedGuideIds = <String>{};
    _incidents = SeedData.initialIncidents();
    _contacts = <EmergencyContact>[];
    _checkIns = <CheckInRecord>[];
    _users = SeedData.initialUsers();
    _currentUserId = null;
    _projects = SeedData.initialProjects();
    _tasks = SeedData.initialTasks();
    _risks = SeedData.initialRisks();
    _inspections = SeedData.initialInspections();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Checklist actions
  // ---------------------------------------------------------------------------

  void toggleChecklistItem(String id) {
    _updateAndSave(() {
      _checklist = _checklist
          .map(
            (item) =>
                item.id == id ? item.copyWith(completed: !item.completed) : item,
          )
          .toList();
    });
  }

  void addChecklistItem({
    required String title,
    required String description,
    required HazardType hazard,
    required DisasterPhase phase,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;
    _updateAndSave(() {
      _checklist = <ChecklistItem>[
        ChecklistItem(
          id: _generateId('chk'),
          title: trimmedTitle,
          description: description.trim().isEmpty
              ? 'Custom safety task added by you.'
              : description.trim(),
          hazard: hazard,
          phase: phase,
          isCustom: true,
        ),
        ..._checklist,
      ];
    });
  }

  void deleteChecklistItem(String id) {
    _updateAndSave(() {
      _checklist = _checklist.where((item) => item.id != id).toList();
    });
  }

  void addChecklistSubtask({
    required String checklistId,
    required String title,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _updateAndSave(() {
      _checklist = _checklist.map((item) {
        if (item.id != checklistId) return item;
        return item.copyWith(
          subtasks: <ChecklistSubtask>[
            ...item.subtasks,
            ChecklistSubtask(id: _generateId('sub'), title: trimmed),
          ],
        );
      }).toList();
    });
  }

  void toggleChecklistSubtask(String checklistId, String subtaskId) {
    _updateAndSave(() {
      _checklist = _checklist.map((item) {
        if (item.id != checklistId) return item;
        return item.copyWith(
          subtasks: item.subtasks
              .map(
                (s) => s.id == subtaskId
                    ? s.copyWith(completed: !s.completed)
                    : s,
              )
              .toList(),
        );
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // CSV & Printable Report Exports (Pure Dart, zero heavy packages)
  // ---------------------------------------------------------------------------

  static String _csvCell(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Generates a CSV export containing all projects, tasks, and risk records.
  String exportCsvReport() {
    final buffer = StringBuffer();
    buffer.writeln('Type,Title,Project,Status/Severity,Owner/Hazard,Due/Score');
    for (final p in _projects) {
      buffer.writeln(
        '${_csvCell('Project')},${_csvCell(p.name)},${_csvCell(p.location)},${_csvCell(p.status.label)},${_csvCell('${p.assignedUserIds.length} members')},${_csvCell('${projectProgressPercent(p.id)}%')}',
      );
    }
    for (final t in _tasks) {
      buffer.writeln(
        '${_csvCell('Task')},${_csvCell(t.title)},${_csvCell(projectNameById(t.projectId))},${_csvCell(t.effectiveStatus().label)},${_csvCell(userNameById(t.assigneeId))},${_csvCell(_formatShortDateTime(t.dueDate))}',
      );
    }
    for (final r in _risks) {
      buffer.writeln(
        '${_csvCell('Risk')},${_csvCell(r.title)},${_csvCell(projectNameById(r.projectId))},${_csvCell(r.severity.label)},${_csvCell(r.hazard.label)},${_csvCell('${r.riskScore}/25')}',
      );
    }
    return buffer.toString();
  }

  /// Generates a structured project completion & safety compliance report.
  String exportProjectCompletionReport() {
    final counts = taskCountsByStatus;
    final buffer = StringBuffer()
      ..writeln('SAFORA PROJECT & SAFETY COMPLIANCE REPORT')
      ..writeln('Generated: ${_formatShortDateTime(DateTime.now())}')
      ..writeln('Safety Status: $safetyStatusLabel')
      ..writeln('Compliance Score: $complianceScorePercent%')
      ..writeln('Readiness Score: $overallScorePercent% ($readinessTier)')
      ..writeln('Overall Project Completion: $overallProjectCompletionPercent%')
      ..writeln(
        'Tasks: Pending=${counts[TaskStatus.pending]}, Ongoing=${counts[TaskStatus.ongoing]}, Overdue=${counts[TaskStatus.overdue]}, Completed=${counts[TaskStatus.completed]}',
      )
      ..writeln('')
      ..writeln('PROJECT BREAKDOWN:');
    for (final p in _projects) {
      final doneMs = p.milestones.where((m) => m.completed).length;
      buffer.writeln(
        '- ${p.name} [${p.status.label}] — ${projectProgressPercent(p.id)}% | Milestones: $doneMs/${p.milestones.length} | Team: ${p.assignedUserIds.length}',
      );
    }
    buffer
      ..writeln('')
      ..writeln('OPEN RISKS (${openRisksCount}):');
    for (final r in _risks.where((r) => !r.resolved)) {
      buffer.writeln(
        '- ${r.title} [${r.severity.label}, Score ${r.riskScore}/25] — Mitigation: ${r.mitigation}',
      );
    }
    return buffer.toString();
  }

  // ---------------------------------------------------------------------------
  // Emergency Kit actions
  // ---------------------------------------------------------------------------

  void toggleKitItem(String id) {
    _updateAndSave(() {
      _kitItems = _kitItems
          .map((item) => item.id == id ? item.copyWith(packed: !item.packed) : item)
          .toList();
    });
  }

  void addKitItem({
    required String name,
    required KitCategory category,
    required String quantityHint,
    required bool essential,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;
    _updateAndSave(() {
      _kitItems = <KitItem>[
        KitItem(
          id: _generateId('kit'),
          name: trimmedName,
          category: category,
          quantityHint: quantityHint.trim().isEmpty
              ? 'Pack as needed'
              : quantityHint.trim(),
          essential: essential,
          isCustom: true,
        ),
        ..._kitItems,
      ];
    });
  }

  void deleteKitItem(String id) {
    _updateAndSave(() {
      _kitItems = _kitItems.where((item) => item.id != id).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Safety Drills & Guides
  // ---------------------------------------------------------------------------

  void toggleDrillCompleted(String id) {
    _updateAndSave(() {
      _drills = _drills
          .map(
            (drill) => drill.id == id
                ? drill.copyWith(completed: !drill.completed)
                : drill,
          )
          .toList();
    });
  }

  void toggleGuideReviewed(String guideId) {
    _updateAndSave(() {
      final updated = Set<String>.from(_reviewedGuideIds);
      if (updated.contains(guideId)) {
        updated.remove(guideId);
      } else {
        updated.add(guideId);
      }
      _reviewedGuideIds = updated;
    });
  }

  // ---------------------------------------------------------------------------
  // Alerts & Incident Reports
  // ---------------------------------------------------------------------------

  void markAlertRead(String id) {
    _updateAndSave(() {
      _alerts = _alerts
          .map((alert) => alert.id == id ? alert.copyWith(isRead: true) : alert)
          .toList();
    });
  }

  void toggleAlertBookmark(String id) {
    _updateAndSave(() {
      _alerts = _alerts
          .map(
            (alert) => alert.id == id
                ? alert.copyWith(isBookmarked: !alert.isBookmarked, isRead: true)
                : alert,
          )
          .toList();
    });
  }

  void addIncidentReport({
    required String title,
    required HazardType hazard,
    required AlertSeverity severity,
    required String location,
    required String description,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;
    _updateAndSave(() {
      _incidents = <IncidentReport>[
        IncidentReport(
          id: _generateId('inc'),
          title: trimmedTitle,
          hazard: hazard,
          severity: severity,
          location: location.trim().isEmpty
              ? _profile.homeArea
              : location.trim(),
          description: description.trim().isEmpty
              ? 'No additional notes provided.'
              : description.trim(),
          status: IncidentStatus.open,
          createdAt: DateTime.now(),
        ),
        ..._incidents,
      ];
    });
  }

  void cycleIncidentStatus(String id) {
    _updateAndSave(() {
      _incidents = _incidents.map((report) {
        if (report.id != id) return report;
        final next = switch (report.status) {
          IncidentStatus.open => IncidentStatus.monitoring,
          IncidentStatus.monitoring => IncidentStatus.resolved,
          IncidentStatus.resolved => IncidentStatus.open,
        };
        return report.copyWith(status: next);
      }).toList();
    });
  }

  void deleteIncidentReport(String id) {
    _updateAndSave(() {
      _incidents = _incidents.where((report) => report.id != id).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Emergency Contacts & Check-Ins
  // ---------------------------------------------------------------------------

  void saveContact({
    String? existingId,
    required String name,
    required String relation,
    required String phone,
    required bool isPrimary,
  }) {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    if (trimmedName.isEmpty || trimmedPhone.isEmpty) return;

    _updateAndSave(() {
      var list = List<EmergencyContact>.from(_contacts);
      if (isPrimary) {
        list = list.map((c) => c.copyWith(isPrimary: false)).toList();
      }
      if (existingId != null) {
        list = list
            .map(
              (c) => c.id == existingId
                  ? c.copyWith(
                      name: trimmedName,
                      relation: relation.trim().isEmpty
                          ? 'Trusted Contact'
                          : relation.trim(),
                      phone: trimmedPhone,
                      isPrimary: isPrimary,
                    )
                  : c,
            )
            .toList();
      } else {
        list.insert(
          0,
          EmergencyContact(
            id: _generateId('cnt'),
            name: trimmedName,
            relation: relation.trim().isEmpty
                ? 'Trusted Contact'
                : relation.trim(),
            phone: trimmedPhone,
            isPrimary: isPrimary || list.isEmpty,
          ),
        );
      }
      _contacts = list;
    });
  }

  void deleteContact(String id) {
    _updateAndSave(() {
      _contacts = _contacts.where((c) => c.id != id).toList();
    });
  }

  CheckInRecord recordSafeCheckIn({String? customNote}) {
    final now = DateTime.now();
    final note = customNote?.trim();
    final location = _profile.homeArea;
    final formattedTime = _formatShortDateTime(now);
    final message = note != null && note.isNotEmpty
        ? 'I am safe. Area: $location. Note: $note (Sent via Safora at $formattedTime)'
        : 'I am safe and accounted for. Area: $location. (Sent via Safora at $formattedTime)';
    final record = CheckInRecord(
      id: _generateId('chk-in'),
      message: message,
      location: location,
      timestamp: now,
    );
    _updateAndSave(() {
      _checkIns = <CheckInRecord>[record, ..._checkIns.take(14)];
      _profile = _profile.copyWith(lastCheckInAt: now, sosActive: false);
    });
    return record;
  }

  String buildSosMessage() {
    final now = _formatShortDateTime(DateTime.now());
    final name = _profile.displayName;
    final location = _profile.homeArea;
    final primaries = _contacts.where((c) => c.isPrimary);
    final primaryContact = primaries.isEmpty ? null : primaries.first;
    final contactNote = primaryContact != null
        ? ' Primary contact: ${primaryContact.name} (${primaryContact.phone}).'
        : '';
    return 'SOS EMERGENCY: $name needs urgent assistance. Last set area: $location. Time: $now.$contactNote Please try reaching out or notify local emergency services.';
  }

  static String _formatShortDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
}
