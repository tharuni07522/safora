# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

## Safora

Safora is an offline-first safety and preparedness manager. Its dashboard
summarizes readiness progress and upcoming actions; the app also includes
preparedness checklists, an emergency kit tracker, drills, hazard advisories
and local incident reports, dated priority actions, survival guides, and SOS
contacts/check-ins. The Management workspace in Settings reviews readiness
tasks and incident reports and links to action-plan management.

Advisories are bundled sample data, not live emergency notifications. Data is
stored on the device; the Management workspace is not a protected multi-user
admin service.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
flutter test
```

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

