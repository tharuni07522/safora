# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [165ef9d] - 2026-12-28 12:56:28 IST

- **Progression**: `47ab1c0` --> `165ef9d`
- **Old Commit Hash**: `47ab1c0`
- **New Commit Hash**: `165ef9d`
- **Timestamp (IST)**: `2026-12-28 12:56:28 IST`
- **Commit Message**: `feat: add Flutter web runner scaffolding and lockfile`

### Progression Summary
Tracked the generated Flutter web runner files (`Source-Code/web/`), `Source-Code/.gitignore`, `Source-Code/.metadata`, and `Source-Code/pubspec.lock`.
All previously implemented Safora feature commits remain preserved cleanly on `main`.

---

## [6dffef7] - 2026-12-28 12:44:16 IST

- **Progression**: `632f47d` --> `ed6fe87` --> `489cbb5` --> `a228c37` --> `6dffef7`
- **Old Commit Hash**: `632f47d`
- **New Commit Hash**: `6dffef7`
- **Timestamp (IST)**: `2026-12-28 12:44:16 IST`
- **Commit Message**: `feat: project filtering, reports, CSV export, and tests`

### Progression Summary
Added password recovery (`resetPassword`), active session tracking (`sessionStartedAt`), editable user profiles, avatar accent colors, and optional profile photo URL support (`ed6fe87`).
Added collapsible extended desktop sidebar navigation (`ResponsiveShell`) and `SaforaLoadingOverlay` loading states (`489cbb5`).
Added interactive 5x5 Likelihood x Impact `RiskPriorityMatrix` and Safety Compliance Score monitoring dashboard (`a228c37`).
Added project status filtering, sorting, project completion report preview, CSV export, checklist subtasks model/controller, and unit tests (`6dffef7`). Verified 16/16 tests pass.

---

## [a18c10a] - 2026-12-26 14:11:37 IST

- **Progression**: `fadbae9` --> `a18c10a`
- **Old Commit Hash**: `fadbae9`
- **New Commit Hash**: `a18c10a`
- **Timestamp (IST)**: `2026-12-26 14:11:37 IST`
- **Commit Message**: `fix(safora): remove legacy initialActions, fix risk row overflow, and pass all tests`

### Progression Summary
Removed legacy `initialActions()` from `seed_data.dart` so `flutter analyze --no-fatal-infos` reports 0 issues.
Wrapped the risk metadata text in `Expanded` in `safety_ops_screen.dart` to eliminate horizontal `RenderFlex` overflow on narrow screens.
Updated `widget_test.dart` dashboard assertion and verified all 15 unit and widget tests pass locally with Flutter 3.27.4.

---

## [9f7f6df] - 2026-12-26 12:44:39 IST

- **Progression**: `d1f90a8` --> `9f7f6df`
- **Old Commit Hash**: `d1f90a8`
- **New Commit Hash**: `9f7f6df`
- **Timestamp (IST)**: `2026-12-26 12:44:39 IST`
- **Commit Message**: `ci(release): publish safora-release.apk to GitHub Releases`

### Progression Summary
Added `permissions: contents: write` and `softprops/action-gh-release@v2` to `.github/workflows/build-apk.yml` so every successful build publishes `safora-release.apk` directly on the GitHub Releases page (`v1.0.0-latest`).
Updated `README.md` repository URL and APK download instructions to point to `https://github.com/tharuni07522/safora/releases`.

---

## [9b017e7] - 2026-12-26 12:35:19 IST

- **Progression**: `ac9dc51` --> `9b017e7`
- **Old Commit Hash**: `ac9dc51`
- **New Commit Hash**: `9b017e7`
- **Timestamp (IST)**: `2026-12-26 12:35:19 IST`
- **Commit Message**: `fix(safora): remove duplicate ActionTask, make onOpenAdmin optional, and update controller tests`

### Progression Summary
Removed the duplicate legacy `ActionPriority` and `ActionTask` class from `safora_models.dart` that collided with the upgraded project task model.
Made `onOpenAdmin` optional on `SettingsScreen` so `app.dart` routes compile cleanly.
Updated `safora_controller_test.dart` to test `controller.tasks` and `ActionTask.effectiveStatus` instead of legacy `actions` / `ActionPriority`.

---

## [3e6cf6e] - 2026-12-26 12:24:29 IST

- **Progression**: `b30917a` --> `3e6cf6e`
- **Old Commit Hash**: `b30917a`
- **New Commit Hash**: `3e6cf6e`
- **Timestamp (IST)**: `2026-12-26 12:24:29 IST`
- **Commit Message**: `fix(ci): resolve prefer_final_locals lints and configure analyzer step`

### Progression Summary
Replaced non-reassigned `var` locals with `final` in `projects_screen.dart` and `safety_ops_screen.dart` to satisfy `prefer_final_locals`.
Updated `.github/workflows/build-apk.yml` to run `flutter analyze --no-fatal-infos` so info-level style hints do not block warning/error checks or APK builds.

---

## [5c1738a] - 2026-12-26 11:50:02 IST

- **Progression**: `b154f1b` --> `5c1738a`
- **Old Commit Hash**: `b154f1b`
- **New Commit Hash**: `5c1738a`
- **Timestamp (IST)**: `2026-12-26 11:50:02 IST`
- **Commit Message**: `feat(safora): complete safety management system, RBAC auth, charts, README, and APK workflow`

### Progression Summary
Implemented pure-Dart salted SHA-256 authentication (`auth_security.dart`), login/registration (`login_screen.dart`), and Admin/User RBAC.
Added Projects & Action Plans (`projects_screen.dart`), Safety Operations (`safety_ops_screen.dart` for hazards/risks, inspections, alerts, and incidents), Admin Console (`admin_screen.dart`), interactive charts (`safora_charts.dart`), and global search (`global_search_sheet.dart`).
Updated `README.md` with App Name, App ID (`com.safora.safety`), features, end-users, and technical flow, and added `.github/workflows/build-apk.yml` for automated APK builds.
Extended unit and widget tests (`safora_controller_test.dart`, `widget_test.dart`) to cover RBAC, CRUD, inspections, and navigation.

---

## [9711d89] - 2026-12-24 14:29:41 IST

- **Progression**: `dffaec9` --> `9711d89`
- **Old Commit Hash**: `dffaec9`
- **New Commit Hash**: `9711d89`
- **Timestamp (IST)**: `2026-12-24 14:29:41 IST`
- **Commit Message**: `feat(safora): build complete offline-first disaster management Flutter app`

### Progression Summary
Added `IMPLEMENTATION_PLAN.md`, `Source-Code/SETUP.md`, `pubspec.yaml`, and `analysis_options.yaml` aligned with the existing Flutter template.
Implemented the full Safora app under `Source-Code/lib/` with Material 3 light/dark themes, adaptive navigation, offline persistence, and `ChangeNotifier` state.
Built Home, Progress (Checklist, Kit, Drills), Alerts & Incident Reports, Offline Survival Guides, SOS & Contacts CRUD, and Settings screens.
Added unit tests (`safora_controller_test.dart`) and navigation smoke tests (`widget_test.dart`) while leaving all existing template files untouched.

### Keylogger Report
The newest file `setup/keylogger/Windows/logs/2026-12-24__14-19-02.log` is empty (0 bytes) at commit time.
The latest active session log `2026-12-24__13-00-30.log` (807 bytes) records VS Code activity entering the initial setup commit/push and the prompt to build Safora.
It matches the request to analyze the existing template first, keep existing files intact, and create a modern responsive mobile app.
Unrelated browser authentication input from that log is intentionally omitted.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
