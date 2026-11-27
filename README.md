# CityFix — National Civic Grievance & Municipal Operations Portal

![CityFix Emblem](packages/cityfix_design_system/assets/brand/cityfix_emblem.png)

CityFix is a full-stack Pan-India civic infrastructure reporting and municipal operations platform built with **Flutter**, **Riverpod**, **GoRouter**, **Cloud Firestore**, **Firebase Authentication**, and **Firebase Cloud Messaging**. It connects residents reporting municipal issues across Indian PIN codes with municipal officials triaging, dispatching, and resolving grievances in real time.

---

## Live Portals

| Portal | Description | Live URL |
| --- | --- | --- |
| **Citizen Web & PWA** | Report civic issues, locate on India map, upvote, track timeline & receive alerts | https://cityfix-app.web.app |
| **Municipal Admin Dashboard** | Pan-India command center, priority intelligence, SLA triage, assignment & exports | https://cityfix-ops.web.app |

---

## Architecture & Repository Structure

```text
cityfix/
├── .github/
│   └── workflows/
│       ├── ci.yml                              # Automated Format, Analyze, Test & Web Build CI
│       └── deploy-firebase.yml                 # Optional Firebase Hosting & Android APK workflow
├── packages/
│   └── cityfix_design_system/                  # Shared GovTech light palette, Inter typography,
│                                               # custom charts, India geo-map engine & offline PIN lookup
├── apps/
│   ├── citizen_app/                            # Flutter Mobile (Android APK) + Web/PWA Citizen Portal (37 routes)
│   └── admin_dashboard/                        # Flutter Web Municipal Operations Command Center (19 routes)
├── firestore.rules                             # Hardened RBAC & field-validated Firestore Security Rules
├── firestore.indexes.json                      # Composite Firestore query indexes
├── storage.rules                               # Firebase Storage rules
├── firebase.json                               # Root Firebase CLI config
└── analysis_options.yaml                       # Strict shared Dart/Flutter lint configuration
```

---

## Core Capabilities

### 1. Citizen Application (`apps/citizen_app`)
- **Official GovTech Design & Animated Splash:** Sovereign Navy (`#0B2545` / `#0B3B75`), off-white institutional surfaces (`#F4F6F9`), crisp bordered cards, Indian tricolour governance strip, and animated emblem splash screen.
- **Pan-India Geolocation Engine:** Offline lookup covering **all 28 States & 8 Union Territories**, 70+ major municipal hubs, and 6-digit Indian PIN code validation (`6.4–37.2°N, 68.0–97.5°E`).
- **Multi-Step Issue Reporting (`37 routes`):** Category selection, severity triage, interactive map pin adjustment, and **Spark-plan friendly compressed inline photo attachments** (`<= 120 KB` JPEG payloads stored safely without requiring paid Cloud Storage).
- **Real-Time Tracking & Community Engagement:** Live timeline audit events, community issue discovery, upvotes, comments, and responsive **Web Desktop iPhone Device Preview Frame** (`WebMobilePreviewFrame`) paired with edge-to-edge native mobile rendering.
- **Multi-Channel Notifications:**
  - **Mobile Chrome / PWA & Desktop Web:** Dispatched via `ServiceWorkerRegistration.showNotification(...)` in `/firebase-messaging-sw.js` with deep-link click routing.
  - **Native Android APK:** Dedicated `cityfix_updates` high-priority `NotificationChannel` in `MainActivity.kt` with runtime `POST_NOTIFICATIONS` permission handling.
  - **In-App Foreground Alerts:** Root `notificationsProvider` listener triggering live floating `SnackBar` banners with direct **View** navigation.

### 2. Municipal Admin Command Center (`apps/admin_dashboard`)
- **Role-Gated Operations (`19 routes`):** Firebase Auth backed by `/users/{uid}` staff role enforcement (`admin`, `dispatcher`, `inspector`) in `firestore.rules`.
- **Priority Intelligence & Geospatial Maps:** Filter across State, City, Category, Severity, Status, Search Query, and multi-PIN tags on vector/satellite India maps with density clusters and heatmaps.
- **Audited Resolution Lifecycle:** Assign municipal departments, set SLA targets, update statuses (`Submitted` → `Triaged` → `In Progress` → `Resolved` / `Closed` / `Rejected`), attach official notes (each emitting citizen notifications), and export CSV/JSON operational reports.

### 3. Shared Design System (`packages/cityfix_design_system`)
- Bundled `Inter` static font family (`400`, `500`, `600`, `700`) with tabular figures for KPI telemetry.
- CustomPainter vector components (`CityFixLogoMark`, `CityFixBrandHeader`, `CityFixTricolourStrip`, `CityFixDonutChart`, `CityFixBarChart`, `CityFixTrendChart`, and interactive `CityFixMapView`).
- **Zero Mock Data Guarantee:** Every repository, KPI metric, chart, and map handles empty (`0` / `[]`) states cleanly with zero hardcoded sample data.

---

## Local Development Setup

### Prerequisites
- Flutter `3.x` (`stable`, Dart SDK `>= 3.12.1`)
- Firebase CLI (`npm install -g firebase-tools`) & FlutterFire CLI (optional for regenerating keys)
- Android SDK + Java 17 (for Android APK builds)

### 1. Configure Firebase Credentials (Not Committed to Git)
Secret and project-specific credential files are ignored by `.gitignore` and never stored in this repository:
- `**/firebase_options.dart`
- `**/firebase-messaging-sw.js`
- `**/google-services.json` / `**/GoogleService-Info.plist`
- `.firebaserc`, `.env*`, `*.keystore`, `*.jks`, `**/key.properties`

Before running against your own Firebase project, choose **either**:
- **Option A — Generate automatically with FlutterFire CLI:**
  ```bash
  cd apps/citizen_app && flutterfire configure
  cd ../admin_dashboard && flutterfire configure
  ```
- **Option B — Copy templates & fill your values:**
  ```bash
  cp apps/citizen_app/lib/firebase_options.example.dart apps/citizen_app/lib/firebase_options.dart
  cp apps/citizen_app/web/firebase-messaging-sw.example.js apps/citizen_app/web/firebase-messaging-sw.js
  cp apps/admin_dashboard/lib/firebase_options.example.dart apps/admin_dashboard/lib/firebase_options.dart
  cp apps/admin_dashboard/web/firebase-messaging-sw.example.js apps/admin_dashboard/web/firebase-messaging-sw.js
  ```
- **Option C — Run with `--dart-define` environment flags** (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_STORAGE_BUCKET`).

### 2. Run Format Check, Static Analysis & Full Test Suite
```bash
# 1. Shared Design System (24 tests)
cd packages/cityfix_design_system
flutter pub get && flutter analyze && flutter test

# 2. Citizen App (14 tests covering all 37 routes & workflows)
cd ../../apps/citizen_app
flutter pub get && flutter analyze && flutter test

# 3. Admin Dashboard (14 tests covering all 19 routes & layouts)
cd ../admin_dashboard
flutter pub get && flutter analyze && flutter test
```

### 3. Build & Deploy
```bash
# Citizen Web + Firebase Hosting
cd apps/citizen_app
flutter build web --release
firebase deploy --only hosting --project <YOUR_PROJECT_ID>

# Admin Web + Firebase Hosting
cd ../admin_dashboard
flutter build web --release
firebase deploy --only hosting --project <YOUR_PROJECT_ID>

# Citizen Android Release APK
cd ../citizen_app
flutter build apk --release

# Deploy Firestore Security Rules & Indexes (from repo root)
cd ../..
firebase deploy --only firestore:rules,firestore:indexes --project <YOUR_PROJECT_ID>
```

---

## GitHub Actions CI/CD & Secrets Management

- **`.github/workflows/ci.yml`** runs automatically on every push and pull request to `main` / `master`:
  - Validates formatting (`dart format --output=none --set-exit-if-changed`), `flutter analyze`, all **52 automated tests**, and release Web builds for both apps.
  - Uses `.example` templates as safe fallbacks when GitHub Secrets are omitted so open PRs and CI always run green without exposing credentials.

- **`.github/workflows/deploy-firebase.yml`** (`workflow_dispatch`) optionally automates Firebase Hosting deployments and signed Android APK builds when the following **GitHub Repository Secrets** (`Settings → Secrets and variables → Actions`) are configured:

| Secret Name | Purpose |
| --- | --- |
| `FIREBASE_PROJECT_ID` | Your Firebase Project ID |
| `FIREBASE_SERVICE_ACCOUNT` | Firebase Service Account JSON with Hosting + Rules deploy permissions |
| `CITIZEN_FIREBASE_OPTIONS_DART` | Full contents of `apps/citizen_app/lib/firebase_options.dart` |
| `CITIZEN_FIREBASE_SW_JS` | Full contents of `apps/citizen_app/web/firebase-messaging-sw.js` |
| `CITIZEN_GOOGLE_SERVICES_JSON` | Full contents of `apps/citizen_app/android/app/google-services.json` |
| `ADMIN_FIREBASE_OPTIONS_DART` | Full contents of `apps/admin_dashboard/lib/firebase_options.dart` |
| `ADMIN_FIREBASE_SW_JS` | Full contents of `apps/admin_dashboard/web/firebase-messaging-sw.js` |

---

## Firestore Security Rules (`firestore.rules`)

- Authenticated active-account enforcement across all collections.
- Staff-only (`admin` / `dispatcher` / `inspector`) guards on issue triage, department assignment, timeline updates, user directory modifications, and activity logs.
- India coordinate bounding (`6.4°–37.2°N`, `68.0°–97.5°E`), payload size limits on inline attachments (`<= 240,000` chars), and atomic transaction validation for upvotes.
