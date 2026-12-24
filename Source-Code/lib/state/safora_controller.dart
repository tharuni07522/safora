import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/safora_models.dart';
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

/// Single source of truth for Safora's offline-first state and safety progress.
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
        _incidents = <IncidentReport>[],
        _contacts = <EmergencyContact>[],
        _checkIns = <CheckInRecord>[];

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
  bool _initialized = false;

  // ---------------------------------------------------------------------------
  // Read-only state getters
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

  int get unreadAlertsCount => _alerts.where((item) => !item.isRead).length;
  int get completedChecklistCount =>
      _checklist.where((item) => item.completed).length;
  int get packedKitCount => _kitItems.where((item) => item.packed).length;
  int get completedDrillsCount =>
      _drills.where((item) => item.completed).length;
  int get reviewedGuidesCount => _reviewedGuideIds.length;

  // ---------------------------------------------------------------------------
  // Safety Progress Metrics (0.0 to 1.0)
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

  String get nextStepHint {
    if (_contacts.isEmpty) {
      return 'Add at least 1 emergency contact in the SOS tab.';
    }
    if (kitProgress < 0.5) {
      return 'Pack essential supplies in your Emergency Kit.';
    }
    if (completedDrillsCount < 2) {
      return 'Complete another guided Safety Drill in Progress.';
    }
    if (reviewedGuidesCount < 2) {
      return 'Review an offline survival guide in the Guides tab.';
    }
    if (checklistProgress < 1.0) {
      return 'Finish your remaining preparedness checklist tasks.';
    }
    return 'Great work! Keep your kit and contacts reviewed monthly.';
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
    _incidents = <IncidentReport>[];
    _contacts = <EmergencyContact>[];
    _checkIns = <CheckInRecord>[];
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
