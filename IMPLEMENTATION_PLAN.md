# Implementation Plan — Safora (Safety Progress & Disaster Management App)

## 1. Goal

**App name:** Safora — Safety Progress & Disaster Management App  
**Statement:** An offline-first Flutter mobile application that helps individuals and families track their disaster preparedness progress, review step-by-step survival guides, monitor/report local hazards, and reach emergency contacts quickly.  
**Outcome:** Opening the app displays a modern, responsive Material 3 dashboard with a live Safety Progress score, actionable preparedness checklists and emergency kit builders, offline hazard guides, alert/incident tracking, and a quick SOS & "I'm Safe" hub—all persisted locally without requiring login.

## 2. Technology & Template Alignment

- Uses the repository's existing template structure (`Source-Code/`, `apk/`, `assets/`, `setup/`).
- Built with **Flutter** and **Material 3** (light + dark + system theme support).
- Offline-first local persistence via `shared_preferences` behind a clean `SaforaStorage` abstraction (`InMemorySaforaStorage` for tests and graceful fallback).
- Built-in `ChangeNotifier` + `ListenableBuilder` state management (zero heavy third-party frameworks, beginner-friendly).
- Existing template files (`README.md`, `PROMPT.md`, `CHANGELOG.md`, `opencode.json`, `setup/`, `apk/README.md`, `assets/README.md`, `Source-Code/README.md`) remain untouched.

## 3. Screens & Navigation

Adaptive navigation shell: `NavigationBar` on phones (`width < 700`), `NavigationRail` on tablets/desktop (`width >= 700`).

1. **Home** — Readiness score ring, tier & badges summary, quick actions (SOS, I'm Safe, Report Hazard, Alerts), active advisory preview, and category progress bars.
2. **Progress** — Segmented hub for Preparedness Checklist (Before/During/After + custom tasks), Emergency Kit Builder (essential & custom items), and interactive Safety Drills.
3. **Alerts** — Searchable & filterable disaster advisories (clearly labeled demo/offline data) with bookmarking/read tracking, plus local Community Incident Reporting (add, update status, delete).
4. **Guides** — Searchable offline survival library covering Earthquake, Flood, Fire & Smoke, Cyclone & Storm, Extreme Heatwave, and Medical & First Aid, with detailed Before/During/After & Do/Don't screens (`GuideDetailScreen`).
5. **SOS** — Emergency SOS activation modal with copyable emergency message, "I'm Safe" check-in with history, emergency helpline numbers, and personal Emergency Contacts CRUD.
6. **Settings** — Opened from the top bar; manages display name, home area, theme mode (System/Light/Dark), and reset confirmation.

## 4. Data Model & Offline Persistence

- `UserProfile` (name, homeArea, themeMode, sosActive, lastCheckInAt)
- `ChecklistItem` (id, title, description, hazard, phase, completed, isCustom)
- `KitItem` (id, name, category, quantityHint, essential, packed, isCustom)
- `SafetyDrill` (id, title, hazard, durationMinutes, summary, steps, completed)
- `DisasterAlert` (id, title, hazard, severity, area, issuedAtLabel, summary, actions, isRead, isBookmarked, isDemo)
- `IncidentReport` (id, title, hazard, severity, location, description, status, createdAt)
- `EmergencyContact` (id, name, relation, phone, isPrimary)
- `SafetyGuide` (id, title, hazard, subtitle, beforeSteps, duringSteps, afterSteps, dos, donts)
- `CheckInRecord` (id, message, location, timestamp)

All user changes serialize as JSON to `shared_preferences` under a single versioned key (`safora_state_v1`).

## 5. Folder Structure (`Source-Code/`)

```text
Source-Code/
├── README.md                  (existing)
├── SETUP.md                   (beginner setup & run guide)
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── theme/app_theme.dart
│   ├── models/safora_models.dart
│   ├── data/seed_data.dart
│   ├── services/safora_storage.dart
│   ├── state/safora_controller.dart
│   ├── widgets/
│   │   ├── hazard_badge.dart
│   │   ├── progress_ring.dart
│   │   ├── responsive_shell.dart
│   │   └── safora_card.dart
│   └── screens/
│       ├── home_screen.dart
│       ├── progress_screen.dart
│       ├── alerts_screen.dart
│       ├── guides_screen.dart
│       ├── guide_detail_screen.dart
│       ├── sos_screen.dart
│       └── settings_screen.dart
└── test/
    ├── safora_controller_test.dart
    └── widget_test.dart
```

## 6. Milestones

| Milestone | Delivers | Verification / Screenshot |
|---|---|---|
| M1 | Project config, Material 3 theme, responsive shell, models & seed data | `flutter analyze` |
| M2 | Offline storage abstraction, `SaforaController`, and live score calculations | Unit tests (`safora_controller_test.dart`) |
| M3 | Home dashboard with progress ring, quick actions, and alert preview | `assets/screenshots/01-home.png` |
| M4 | Progress hub (Checklist, Emergency Kit, Drills) with custom items | `assets/screenshots/02-progress.png` |
| M5 | Alerts, Incident Reporting, and offline Survival Guides + Detail screen | `assets/screenshots/03-alerts.png`, `04-guides.png` |
| M6 | SOS Hub, I'm Safe check-in, Contacts CRUD, Settings, and widget tests | `assets/screenshots/05-sos.png`, `flutter test` |

## 7. Risks & Current Environment Notes

- **Tooling gap detected:** On the current machine, `flutter`, `dart`, `python`, and `adb` are not installed or not on `PATH` (only `git`, `node`, `npm`, and `java` were found). Platform runner folders (`android/`, `web/`) and APK/AAB builds cannot be generated until Flutter SDK and Android SDK are installed.
- **No fake live feeds:** Sample advisories are clearly tagged as offline/demo data until connected to an official API (e.g., NDMA/IMD/USGS/NWS).
- **Direct phone calls / GPS:** Kept dependency-light for beginner reliability; SOS and check-in messages copy cleanly to the clipboard and can later be upgraded with `url_launcher`, `geolocator`, and `flutter_local_notifications`.
- **Git commits:** Per `setup/AGENTS.md`, no commits or pushes are made without user approval and commit message.
