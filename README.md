# Safora — Safety Management & Readiness System

- **App Name:** Safora
- **App ID:** `com.safora.safety`
- **Repository:** <https://github.com/tharuni07522/safora.git>

---

## App Features

1. **Authentication & Role-Based Access Control (RBAC)**
   - Email & password Sign In, User Registration, and Logout backed by salted SHA-256 password hashing (`AuthSecurity`) without heavy external dependencies.
   - **Admin** and **User** roles with access control: Admins manage users, roles, account status, and project governance; Users track assigned tasks, readiness, inspections, and incidents.
   - Built-in quick demo accounts:
     - **Admin:** `admin@safora.app` / `Admin@123`
     - **User:** `user@safora.app` / `User@123`

2. **Modern Responsive Dashboard & Interactive Charts**
   - Adaptive `NavigationBar` (mobile) and `NavigationRail` (tablet/desktop/web).
   - Live System Safety Status banner (`Nominal`, `Monitor Closely`, `Action Required`).
   - Interactive Project Completion bar chart (`SaforaBarChart`) and Task Lifecycle stacked distribution (`TaskDistributionBar`: Pending, Ongoing, Overdue, Completed).

3. **Project Management & Action Plans**
   - Create/edit/delete Safety Projects with target dates, milestones, team assignments, and automatic percentage completion.
   - Action Plan & Task Management with priorities (`Low`, `Medium`, `High`, `Critical`), assignees, deadlines, automatic overdue detection, filtering, and sorting.

4. **Safety Operations (Hazards, Risks, Inspections, Alerts & Incidents)**
   - **Hazard Identification & Risk Assessment:** Likelihood × Impact scoring (1–25), severity & priority levels, mitigation tracking, and resolution toggle.
   - **Safety Inspection Forms:** Interactive pass/needs-action/fail checklists and corrective action tracking.
   - **Alerts & Incident Reporting:** Risk notifications, bookmarking, and full CRUD incident lifecycle (`Open` → `Monitoring` → `Resolved`).

5. **Readiness Module, Offline Survival Guides & SOS**
   - Weighted Readiness Score (`Checklist 30%`, `Emergency Kit 25%`, `Safety Drills 20%`, `Guides 15%`, `Contacts 10%`) with tier badges.
   - Offline Before/During/After survival guides and Emergency SOS / "I'm Safe" check-in hub.

6. **Global Search & Persistent Offline CRUD Storage**
   - Unified global search, category filtering, and A–Z sorting across Projects, Tasks, Risks, Inspections, Incidents, Alerts, and Guides.
   - Offline-first JSON persistence via `shared_preferences` (`safora_state_v1`).

---

## End-Users

- **Safety Administrators / Site Managers:** Govern projects, assign teams, manage user roles, review inspection corrective actions, and export executive reports.
- **Field Engineers & Operations Staff:** Execute assigned safety tasks, submit inspection forms, assess hazards, and log incidents offline.
- **Individuals & Families:** Track emergency preparedness checklists, go-bag kits, drills, survival guides, and SOS contacts.

---

## Technical Flow

```text
App Launch (main.dart)
  └── Initialize SaforaStorage (SharedPreferencesStorage -> InMemory fallback)
       └── SaforaController.load() restores users, projects, tasks, risks, inspections, readiness
            └── SplashScreen (Animated Logo)
                 ├── Unauthenticated -> LoginScreen (Sign In / Register + Salted SHA-256)
                 └── Authenticated   -> ResponsiveShell (Mobile NavigationBar / Desktop NavigationRail)
                                         ├── Dashboard (HomeScreen + Interactive Charts + KPIs)
                                         ├── Projects (Milestones, Team Assignment, Action Tasks)
                                         ├── Safety Ops (Hazards/Risks, Inspections, Alerts/Incidents)
                                         ├── Readiness (Checklist, Go-Bag Kit, Drills)
                                         ├── Guides (Offline Survival Library)
                                         ├── SOS (Helplines, Contacts CRUD, I'm Safe Check-In)
                                         └── Admin (Admin-only User & Project Governance)
```

---

## Downloadable APK (GitHub Releases & Actions)

Every push to `main` (or manual `workflow_dispatch`) triggers [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml), which:
1. Generates Android platform scaffolding (`com.safora.safety`).
2. Runs `flutter pub get`, `flutter analyze --no-fatal-infos`, and `flutter test`.
3. Builds `app-release.apk` (`flutter build apk --release`).
4. Publishes **`safora-release.apk`** directly on the **GitHub Releases** page (and also uploads `safora-release-apk` as a workflow artifact).

**To download the APK:**
1. Open <https://github.com/tharuni07522/safora/releases>
2. Click the latest **Safora Release APK (Latest)** release and download **`safora-release.apk`** under **Assets**.
