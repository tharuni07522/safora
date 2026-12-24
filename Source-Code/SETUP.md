# Safora — Setup & Run Guide

This folder holds the **Safora (Safety Progress & Disaster Management)** Flutter application.

## 1. Prerequisites

Install the following tools on your machine:

- **Flutter SDK** (3.24 or newer recommended, includes Dart): https://docs.flutter.dev/get-started/install
- **Android Studio** (with Android SDK & Command-line Tools) for Android builds/emulators
- **Google Chrome** for quick web previews

Verify your setup:

```powershell
flutter --version
flutter doctor
```

## 2. Generate Platform Runner Folders (First Time Only)

To keep the repository clean without missing binary Gradle/wrapper files, generate the `android/` and `web/` runner scaffolding right inside `Source-Code/`. This command preserves existing files in `lib/`, `test/`, and `pubspec.yaml`:

```powershell
cd Source-Code
flutter create . --project-name safora --org com.example --platforms=android,web
```

> **Tip:** Check `android/app/src/main/AndroidManifest.xml` afterwards and set `android:label="Safora"` so the installed app displays the proper name.

## 3. Install Dependencies & Verify

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
```

## 4. Run the App

### Preview in Chrome (recommended for beginners)
```powershell
flutter run -d chrome --web-port=8080
```

### Run on an Android Phone or Emulator
```powershell
flutter devices
flutter run
```

## 5. Build Release Artifacts (`apk/` folder)

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\safora-1.0.0.apk

flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\safora-1.0.0.aab
```

> **Note:** Release APKs use Flutter's debug signing config by default. Configure a release keystore before publishing to Google Play.

## 6. Project Structure (`lib/`)

| Path | Responsibility |
|---|---|
| `lib/main.dart` | App entry point and local storage initialization |
| `lib/app.dart` | `MaterialApp` wiring, light/dark themes, and tab shell |
| `lib/theme/app_theme.dart` | Material 3 light & dark color schemes and design tokens |
| `lib/models/safora_models.dart` | Data classes with JSON serialization |
| `lib/data/seed_data.dart` | Offline starter checklists, kit items, drills, guides, and demo alerts |
| `lib/services/safora_storage.dart` | Persistence interface (`SharedPreferences` + in-memory test store) |
| `lib/state/safora_controller.dart` | `ChangeNotifier` state controller and readiness score math |
| `lib/widgets/` | Reusable cards, progress ring, hazard badges, and responsive shell |
| `lib/screens/` | Home, Progress, Alerts, Guides, Guide Detail, SOS, and Settings |
| `test/` | Unit tests for `SaforaController` and widget smoke tests |
