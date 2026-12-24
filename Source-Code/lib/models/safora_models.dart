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
