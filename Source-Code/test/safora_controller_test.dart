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
  });
}
