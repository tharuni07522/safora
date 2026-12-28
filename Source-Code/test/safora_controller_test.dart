import 'package:flutter_test/flutter_test.dart';
import 'package:safora/models/safora_models.dart';
import 'package:safora/services/safora_storage.dart';
import 'package:safora/state/safora_controller.dart';

void main() {
  group('SaforaController', () {
    late InMemorySaforaStorage storage;
    late SaforaController controller;

    setUp(() async {
      storage = InMemorySaforaStorage();
      controller = SaforaController(storage: storage);
      await controller.load();
    });

    test('loads starter offline seed data and computes initial score', () {
      expect(controller.initialized, isTrue);
      expect(controller.checklist, isNotEmpty);
      expect(controller.tasks, isNotEmpty);
      expect(controller.kitItems, isNotEmpty);
      expect(controller.drills, isNotEmpty);
      expect(controller.guides, isNotEmpty);
      expect(controller.alerts, isNotEmpty);
      expect(controller.overallScorePercent, inInclusiveRange(1, 99));
    });

    test('toggling checklist and kit items updates progress score', () {
      final initialScore = controller.overallScorePercent;
      final uncheckedTask =
          controller.checklist.firstWhere((item) => !item.completed);
      final unpackedItem =
          controller.kitItems.firstWhere((item) => !item.packed);

      controller.toggleChecklistItem(uncheckedTask.id);
      controller.toggleKitItem(unpackedItem.id);

      expect(controller.overallScorePercent, greaterThan(initialScore));
    });

    test('action tasks track priority, deadline, status, and persistence',
        () async {
      final dueDate = DateTime(2026, 12, 30);
      controller.saveTask(
        projectId: controller.projects.first.id,
        title: 'Review evacuation route',
        description: 'Confirm the alternate route is clear.',
        priority: TaskPriority.high,
        status: TaskStatus.pending,
        assigneeId: controller.users.first.id,
        dueDate: dueDate,
      );

      final created = controller.tasks.first;
      expect(created.title, 'Review evacuation route');
      expect(created.priority, TaskPriority.high);
      expect(created.dueDate, dueDate);

      controller.updateTaskStatus(created.id, TaskStatus.completed);
      expect(controller.tasks.first.status, TaskStatus.completed);

      final reloaded = SaforaController(storage: storage);
      await reloaded.load();
      final restored = reloaded.tasks.firstWhere((item) => item.id == created.id);
      expect(restored.status, TaskStatus.completed);
      expect(restored.priority, TaskPriority.high);
      expect(restored.dueDate, dueDate);

      reloaded.deleteTask(created.id);
      expect(reloaded.tasks.any((item) => item.id == created.id), isFalse);
    });

    test('tasks are not overdue until the day after their deadline', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dueToday = ActionTask(
        id: 'today',
        projectId: 'prj-1',
        title: 'Due today',
        description: '',
        priority: TaskPriority.medium,
        status: TaskStatus.pending,
        assigneeId: 'usr-user',
        dueDate: today,
        createdAt: today,
      );
      final overdue = ActionTask(
        id: 'yesterday',
        projectId: 'prj-1',
        title: 'Past due',
        description: '',
        priority: TaskPriority.high,
        status: TaskStatus.pending,
        assigneeId: 'usr-user',
        dueDate: today.subtract(const Duration(days: 1)),
        createdAt: today.subtract(const Duration(days: 2)),
      );

      expect(dueToday.effectiveStatus(now), TaskStatus.pending);
      expect(overdue.effectiveStatus(now), TaskStatus.overdue);
      expect(
        overdue.copyWith(status: TaskStatus.completed).effectiveStatus(now),
        TaskStatus.completed,
      );
    });

    test('adds and deletes custom checklist task and persists offline', () async {
      final initialCount = controller.checklist.length;
      controller.addChecklistItem(
        title: 'Store spare power bank cable',
        description: 'USB-C and Lightning cables in waterproof bag',
        hazard: HazardType.cyclone,
        phase: DisasterPhase.before,
      );

      expect(controller.checklist.length, initialCount + 1);
      final created = controller.checklist.first;
      expect(created.isCustom, isTrue);

      // Reload into a fresh controller backed by the same storage.
      final reloaded = SaforaController(storage: storage);
      await reloaded.load();
      expect(
        reloaded.checklist.any((item) => item.id == created.id),
        isTrue,
      );

      reloaded.deleteChecklistItem(created.id);
      expect(reloaded.checklist.length, initialCount);
    });

    test('manages contacts CRUD and includes primary contact in SOS message', () {
      controller.updateProfile(
        displayName: 'Aarav',
        homeArea: 'MG Road Sector 4',
      );
      controller.saveContact(
        name: 'Priya',
        relation: 'Sister',
        phone: '+91 9876543210',
        isPrimary: true,
      );

      expect(controller.contacts.length, 1);
      expect(controller.contacts.first.isPrimary, isTrue);

      final sosMessage = controller.buildSosMessage();
      expect(sosMessage, contains('Aarav'));
      expect(sosMessage, contains('MG Road Sector 4'));
      expect(sosMessage, contains('Priya'));
      expect(sosMessage, contains('+91 9876543210'));

      controller.deleteContact(controller.contacts.first.id);
      expect(controller.contacts, isEmpty);
    });

    test('incident reporting cycles status from open -> monitoring -> resolved', () {
      controller.addIncidentReport(
        title: 'Blocked drain near park',
        hazard: HazardType.flood,
        severity: AlertSeverity.warning,
        location: 'Central Park Gate',
        description: 'Water rising after rain.',
      );

      final report = controller.incidents.first;
      expect(report.status, IncidentStatus.open);

      controller.cycleIncidentStatus(report.id);
      expect(controller.incidents.first.status, IncidentStatus.monitoring);

      controller.cycleIncidentStatus(report.id);
      expect(controller.incidents.first.status, IncidentStatus.resolved);

      controller.cycleIncidentStatus(report.id);
      expect(controller.incidents.first.status, IncidentStatus.open);
    });

    test('recording check-in clears active SOS mode and saves record', () {
      controller.setSosActive(true);
      expect(controller.profile.sosActive, isTrue);

      final record = controller.recordSafeCheckIn(customNote: 'At shelter');
      expect(controller.profile.sosActive, isFalse);
      expect(controller.checkIns.first.id, record.id);
      expect(record.message, contains('At shelter'));
    });

    test('resetAllData clears custom entries and restores defaults', () async {
      controller.saveContact(
        name: 'Meera',
        relation: 'Mother',
        phone: '9999999999',
        isPrimary: true,
      );
      controller.toggleGuideReviewed(controller.guides.first.id);
      await controller.resetAllData();

      expect(controller.contacts, isEmpty);
      expect(controller.reviewedGuideIds, isEmpty);
      expect(controller.profile.displayName, 'Safety Explorer');
    });

    test('authenticates Admin/User with SHA-256 and enforces RBAC', () {
      expect(controller.isAuthenticated, isFalse);

      final badLogin = controller.login(
        email: 'admin@safora.app',
        password: 'wrong',
      );
      expect(badLogin.success, isFalse);

      final userLogin = controller.login(
        email: 'user@safora.app',
        password: 'User@123',
      );
      expect(userLogin.success, isTrue);
      expect(controller.isAdmin, isFalse);
      expect(controller.canManageUsers, isFalse);

      controller.logout();
      expect(controller.isAuthenticated, isFalse);

      final adminLogin = controller.login(
        email: 'admin@safora.app',
        password: 'Admin@123',
      );
      expect(adminLogin.success, isTrue);
      expect(controller.isAdmin, isTrue);
      expect(controller.canManageProjects, isTrue);
    });

    test('registers new user and prevents duplicate email', () {
      final res = controller.register(
        name: 'Kiran Rao',
        email: 'kiran@safora.app',
        password: 'Password123',
        department: 'Safety Audit',
      );
      expect(res.success, isTrue);
      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUser?.name, 'Kiran Rao');

      final dup = controller.register(
        name: 'Kiran Duplicate',
        email: 'kiran@safora.app',
        password: 'Password123',
      );
      expect(dup.success, isFalse);
    });

    test('manages projects, milestones, tasks, risks, inspections, and search', () {
      controller.login(email: 'admin@safora.app', password: 'Admin@123');
      final initialProjects = controller.projects.length;

      controller.saveProject(
        name: 'Substation Safety Audit',
        description: 'Inspect grounding and fire suppression.',
        location: 'Grid Station 2',
        status: ProjectStatus.active,
        assignedUserIds: const <String>['usr-admin'],
        targetDate: DateTime.now().add(const Duration(days: 15)),
      );
      expect(controller.projects.length, initialProjects + 1);
      final createdProject = controller.projects.first;

      controller.addMilestone(
        projectId: createdProject.id,
        title: 'Thermal imaging scan',
        dueDate: DateTime.now().add(const Duration(days: 5)),
      );
      expect(controller.projects.first.milestones.length, 1);

      controller.saveTask(
        projectId: createdProject.id,
        title: 'Lockout-tagout verification',
        description: 'Verify LOTO kits at panel B.',
        priority: TaskPriority.critical,
        status: TaskStatus.ongoing,
        assigneeId: 'usr-user',
        dueDate: DateTime.now().add(const Duration(days: 2)),
      );
      expect(
        controller.tasks.any((t) => t.title == 'Lockout-tagout verification'),
        isTrue,
      );

      controller.saveRisk(
        projectId: createdProject.id,
        title: 'Arc flash exposure',
        hazard: HazardType.fire,
        likelihood: 3,
        impact: 5,
        severity: RiskLevel.high,
        priority: TaskPriority.high,
        mitigation: 'Require arc-rated PPE.',
      );
      expect(controller.risks.first.riskScore, 15);

      controller.addInspection(
        projectId: createdProject.id,
        title: 'Panel B Inspection',
        location: 'Grid Station 2',
        items: const <InspectionCheckItem>[
          InspectionCheckItem(
            label: 'Insulated mats placed',
            result: InspectionResult.needsAction,
          ),
        ],
        correctiveAction: 'Replace worn rubber mat.',
      );
      expect(controller.inspections.first.overallResult,
          InspectionResult.needsAction);

      final hits = controller.globalSearch('Substation');
      expect(hits, isNotEmpty);
    });

    test('supports password recovery, profile update, subtasks, and exports', () {
      final resetBad = controller.resetPassword(
        email: 'missing@safora.app',
        newPassword: 'NewPassword1',
      );
      expect(resetBad.success, isFalse);

      final resetOk = controller.resetPassword(
        email: 'user@safora.app',
        newPassword: 'NewUser@123',
      );
      expect(resetOk.success, isTrue);

      final loginNew = controller.login(
        email: 'user@safora.app',
        password: 'NewUser@123',
      );
      expect(loginNew.success, isTrue);
      expect(controller.sessionStartedAt, isNotNull);

      controller.updateCurrentUserProfile(
        name: 'Arjun M.',
        department: 'Emergency Response',
        phone: '9876500000',
        avatarColorValue: 0xFF0284C7,
      );
      expect(controller.currentUser?.name, 'Arjun M.');
      expect(controller.currentUser?.initials, 'AM');

      final firstTask = controller.checklist.first;
      controller.addChecklistSubtask(
        checklistId: firstTask.id,
        title: 'Double-check laminated card',
      );
      expect(controller.checklist.first.subtasks.length, 1);

      final subId = controller.checklist.first.subtasks.first.id;
      controller.toggleChecklistSubtask(firstTask.id, subId);
      expect(controller.checklist.first.subtasks.first.completed, isTrue);

      expect(controller.complianceScorePercent, inInclusiveRange(0, 100));
      final csv = controller.exportCsvReport();
      expect(csv, contains('Type,Title,Project,Status/Severity'));
      final report = controller.exportProjectCompletionReport();
      expect(report, contains('SAFORA PROJECT & SAFETY COMPLIANCE REPORT'));
    });
  });
}
