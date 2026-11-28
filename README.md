# CityFix — National Civic Grievance & Municipal Operations Portal

![CityFix Emblem](packages/cityfix_design_system/assets/brand/cityfix_emblem.png)

[![CityFix CI](https://github.com/Anuragzha/cityfix/actions/workflows/ci.yml/badge.svg)](https://github.com/Anuragzha/cityfix/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Anuragzha/cityfix?label=release&color=0B2545)](https://github.com/Anuragzha/cityfix/releases/latest)

**CityFix** is a full-stack Pan-India civic infrastructure grievance reporting and municipal operations platform built with **Flutter**, **Riverpod**, **GoRouter**, **Cloud Firestore**, **Firebase Authentication**, and **Firebase Cloud Messaging**. It connects citizens across Indian PIN codes reporting local civic issues with municipal administrators managing priority triage, department dispatch, SLA tracking, and transparent resolution.

---

## Live Portals

| Portal | Platform & Experience | Live URL |
| --- | --- | --- |
| **Official Landing Page** | Product Overview, Live UI Showcase & Demo Access | https://cityfix-india.web.app |
| **Citizen Portal** | Android APK & Responsive Web/PWA (desktop iPhone device frame) — **37 routes** | https://cityfix-app.web.app |
| **Admin Operations Command Center** | Flutter Web Municipal Operations Dashboard — **19 routes** | https://cityfix-ops.web.app |

---

## Visual Showcase

### Citizen App & Web PWA (`https://cityfix-app.web.app`)

| Animated Splash Screen | Civic Welcome Portal | Create Citizen Account | Home Dashboard & Live Map |
| :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/citizen_splash.png" alt="Citizen Splash Screen" width="200"/> | <img src="assets/screenshots/citizen_welcome.png" alt="Citizen Welcome Screen" width="200"/> | <img src="assets/screenshots/citizen_signup.png" alt="Citizen Create Account" width="200"/> | <img src="assets/screenshots/citizen_home_dashboard.png" alt="Citizen Home Dashboard" width="200"/> |

| Issue Details & Photo Evidence | Audited Resolution Timeline & Map | Citizen Profile & Civic Score |
| :---: | :---: | :---: |
| <img src="assets/screenshots/citizen_issue_details.jpg" alt="Issue Details and Photos" width="230"/> | <img src="assets/screenshots/citizen_issue_timeline_map.png" alt="Resolution Timeline and Pinned Location" width="230"/> | <img src="assets/screenshots/citizen_profile.png" alt="Citizen Profile and Gamification" width="230"/> |

### Municipal Admin Command Center (`https://cityfix-ops.web.app`)

| Administrator Sign In | Pan-India Operations Dashboard |
| :---: | :---: |
| <img src="assets/screenshots/admin_login.png" alt="Admin Portal Login" width="440"/> | <img src="assets/screenshots/admin_dashboard_overview.jpg" alt="Admin Dashboard Overview" width="440"/> |

| Issue Triage & Assignment Queue | 6-Digit Indian PIN Code & Zone Filters |
| :---: | :---: |
| <img src="assets/screenshots/admin_issue_management.png" alt="Admin Issue Management" width="440"/> | <img src="assets/screenshots/admin_pin_filters.jpg" alt="Admin PIN Code Filters" width="440"/> |

---

## Complete Functionality Overview

### 1. Citizen App & Web Portal (`apps/citizen_app` — 37 Routes)

#### Onboarding, Authentication & Indian Geo-Setup
- **Animated Institutional Splash (`/splash`) & Feature Tour (`/welcome`, `/onboarding`):** Staggered animation revealing the tricolour governance strip, concentric civic seal, `CityFixLogoMark`, official title, and deterministic portal initialization progress bar.
- **Multi-Mode Firebase Authentication:** Supports Email/Password Sign In & Sign Up, Forgot Password reset emails, and Indian Mobile (`+91`) OTP verification.
- **Pan-India PIN Code & Location Resolution:** Offline location service covering all **28 States & 8 Union Territories** and **70+ major Indian cities**, validating civilian 6-digit Indian PIN codes (`^[1-8]\d{5}$`) with interactive India map confirmation and optional location permissions.

#### Dashboard, Interactive Maps & Issue Discovery
- **Home Dashboard (`/home`):** Real-time KPI summary cards (**Open**, **In Progress**, **Resolved**, **Total**), one-tap push permission prompt card, global issue search, live embedded India map with citizen beacon & status-coded pins, and quick 6-category shortcuts.
- **Full-Screen India Civic Map (`/map`, `/map/fullscreen`, `/map/filters`):** Switch between **Survey Vector** and **Satellite Terrain** map modes; toggle **Markers**, **Heatmap**, and **Severity Clusters**; filter by Category, Severity, Status, State/UT, PIN code, and Date Range; zoom/pan with collision-free Indian city labeling.
- **Community Feed, Upvotes & Comments (`/issues/nearby`, `/community/issues/:id`):** Discover nearby issues ranked by distance, inspect full issue details, upvote via atomic Firestore transactions (preventing duplicate votes), and post community comments in real time.

#### Multi-Step Grievance Reporting & Evidence
- **Report Creation (`/report`, `/report/category`, `/report/media`, `/report/location`, `/report/confirmation`):**
  - 6 Civic Categories: **Roads**, **Sanitation**, **Drainage**, **Electricity**, **Safety**, and **Others** (each mapped to its municipal department).
  - 4 Severity Tiers: **Low**, **Medium**, **High**, **Critical**.
  - **Camera & Gallery Photos (`<= 3` attachments):** Client-side JPEG resizing & compression (`<= 120 KB` inline payloads) stored directly in Firestore so image uploads work reliably on the free Firebase Spark plan without paid Cloud Storage billing.
  - **India-Bounded Pin Drop:** Adjust exact coordinates constrained strictly within Indian geographical bounds (`6.4°–37.2°N, 68.0°–97.5°E`) and receive an instant **`CF-XXXXXX`** tracking receipt.

#### Resolution Tracking, Gamification & Profile
- **My Reports (`/reports`, `/reports/pending`, `/reports/in-progress`, `/reports/resolved`):** Tabbed tracker with live status pills and instant drill-down.
- **Audited Resolution Timeline (`/reports/:id/timeline`, `/issues/:id`):** Step-by-step audit trail showing report submission, department routing, assigned staff operator, SLA hours, municipal notes, and resolution timestamps.
- **Citizen Profile & Settings (`/profile`, `/profile/edit`, `/settings`):** Displays citizen points (`+10` per submission, `+25` upon resolution), resolution rate, default map surface preference, location/notification toggles, and Web desktop **iPhone device bezel preview** (`WebMobilePreviewFrame`) paired with edge-to-edge native mobile rendering.

---

### 2. Real-Time & Push Notification Architecture

CityFix ensures every issue creator receives timely updates whenever municipal authorities act on their report:

- **What Triggers Notifications:**
  - Citizen confirmation when a new issue (`CF-XXXXXX`) is logged.
  - **Admin Department Assignment & SLA Target** (`assignIssue`).
  - **Every Admin Status Transition** — Triaged, In Progress, Resolved, Closed, and Rejected (`updateIssueStatus`), including the admin's optional note in the message body.
  - **Official Admin Notes & Updates** (`addAdminNote`).
- **3-Layer Cross-Platform Delivery:**
  1. **Mobile Chrome / Desktop Browser & PWA (`web_browser_notifier_web.dart` + `firebase-messaging-sw.js`):** Registers the Firebase Messaging Service Worker and dispatches system notifications via `ServiceWorkerRegistration.showNotification(...)` (required on Android Chrome, where `new Notification()` is blocked), with click handlers focusing the app or opening `/notifications`.
  2. **Native Android APK (`MainActivity.kt` MethodChannel):** Creates a dedicated high-priority `cityfix_updates` (`IMPORTANCE_HIGH`) `NotificationChannel`, handles runtime `POST_NOTIFICATIONS` permission prompts on Android 13+, and posts heads-up system tray alerts.
  3. **Persistent Root Listener & Foreground Alert Banner (`app.dart` + `app_providers.dart`):** Keeps `notificationsProvider` subscribed across every route, updates the unread **Alerts** badge live, suppresses stale (>15 min) alerts on cold start while delivering every live event via both system tray and an in-app floating `SnackBar` with a direct **View** action button.
- **Spark Plan Compatibility:** Firebase Cloud Messaging itself has **no message count limit** (\$0). On the free Firebase Spark plan (without Blaze Cloud Functions), live system tray notifications fire whenever the Citizen app/PWA/browser tab is open, background-active, or resumed. Upgrading to Blaze allows optional server-side Cloud Functions to deliver FCM wakes even when an app is force-closed.

---

### 3. Municipal Admin Operations Dashboard (`apps/admin_dashboard` — 19 Routes)

- **Role-Gated Access (`/login`):** Split Sovereign Navy hero + clean sign-in card restricted by `firestore.rules` to verified staff roles (`admin`, `dispatcher`, `inspector`).
- **Command Overview (`/dashboard`):** Live Open / Pending / In Progress / Resolved KPI telemetry, interactive India Issue Map, Category distribution Donut Chart, and Recent Activity audit feed.
- **Priority Intelligence & Geospatial Tools (`/intelligence`, `/map`, `/heatmap`):** Identify high-severity clusters, density hotspots, and regional workload breakdowns across India.
- **Multi-Dimensional Filtering (`/issues`, `/regions`, `/pin-codes`):** Combine Search Query, Priority chips (`Low`..`Critical`), All 28 States & 8 UTs, City selector, 6-digit PIN tags, **India Post Zone Prefixes (`1`–`8`)**, Category chips, Status filters, and Date Range presets.
- **Lifecycle Actions (`/issues/:id`, `/issues/:id/assign`, `/issues/:id/status`):** Assign departments, staff UIDs, and SLA target hours; move status through resolution; post audited notes; track operator audit logs.
- **Directory, Categories, Analytics & Exports (`/users`, `/users/:id`, `/categories`, `/analytics`, `/reports`, `/notifications`, `/settings`, `/profile`):** Manage citizen accounts & active/suspended status, configure category SLA defaults, inspect trend/bar/donut analytics, and export **CSV / JSON** operational reports.

---

## Architecture & Repository Structure

```text
cityfix/
├── .github/
│   └── workflows/
│       ├── ci.yml                              # Automated Format, Analyze, Test & Web Build CI
│       └── deploy-firebase.yml                 # Optional Firebase Hosting & Android APK workflow
├── assets/
│   └── screenshots/                            # Citizen & Admin screenshots displayed in README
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

## Shared Design System & Security (`packages/cityfix_design_system`, `firestore.rules`)

- **Official GovTech Palette & Typography:** Off-white `#F4F6F9` canvas, white `#FFFFFF` `1px` bordered cards, `#0B2545` / `#0B3B75` Sovereign Navy authority headers, tricolour governance strip, and bundled `Inter` static font (`400`, `500`, `600`, `700`) with tabular figures.
- **Zero Mock Data:** Every KPI, chart, list, and map renders clean `0` / empty states with zero hardcoded dummy complaints or fake profiles.
- **Hardened Security Rules (`firestore.rules`):** Active-account enforcement, staff-only guards on issue mutations & logs, India coordinate validation (`6.4°–37.2°N, 68.0°–97.5°E`), inline photo payload bounds, and atomic upvote array checks.

---

## Local Development Setup

### Prerequisites
- Flutter `3.44.1` (`stable`, Dart SDK `>= 3.12.1`)
- Firebase CLI (`npm install -g firebase-tools`) & FlutterFire CLI (optional for regenerating configs)
- Android SDK + Java 17 (for Android APK builds)

### 1. Configure Firebase Credentials (Never Committed to Git)
Secret and project-specific credential files are ignored by `.gitignore`:
- `**/firebase_options.dart`
- `**/firebase-messaging-sw.js`
- `**/google-services.json` / `**/GoogleService-Info.plist`
- `.firebaserc`, `.env*`, `*.keystore`, `*.jks`, `**/key.properties`

Configure locally using **any** option:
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
- **Option C — Pass `--dart-define` environment flags** (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_STORAGE_BUCKET`).

### 2. Run Format Check, Static Analysis & Tests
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
  - Validates formatting (`dart format --output=none --set-exit-if-changed`), `flutter analyze`, all **52 automated tests**, and Web release builds for both apps using safe `.example` templates when GitHub Secrets are omitted.
- **`.github/workflows/deploy-firebase.yml`** (`workflow_dispatch`) optionally deploys Firebase Hosting + Rules and builds signed/release Android APKs when these **GitHub Repository Secrets** (`Settings → Secrets and variables → Actions`) are configured:

| Secret Name | Purpose |
| --- | --- |
| `FIREBASE_PROJECT_ID` | Your Firebase Project ID |
| `FIREBASE_SERVICE_ACCOUNT` | Firebase Service Account JSON with Hosting & Rules deploy access |
| `CITIZEN_FIREBASE_OPTIONS_DART` | Contents of `apps/citizen_app/lib/firebase_options.dart` |
| `CITIZEN_FIREBASE_SW_JS` | Contents of `apps/citizen_app/web/firebase-messaging-sw.js` |
| `CITIZEN_GOOGLE_SERVICES_JSON` | Contents of `apps/citizen_app/android/app/google-services.json` |
| `ADMIN_FIREBASE_OPTIONS_DART` | Contents of `apps/admin_dashboard/lib/firebase_options.dart` |
| `ADMIN_FIREBASE_SW_JS` | Contents of `apps/admin_dashboard/web/firebase-messaging-sw.js` |

---

## Releases & Downloads

| Version | Date | Android APK | Release Notes |
| --- | --- | --- | --- |
| **v1.0.0** | Nov 28, 2026 | [CityFix-v1.0.0.apk](https://github.com/Anuragzha/cityfix/releases/download/v1.0.0/CityFix-v1.0.0.apk) *(58.3 MB)* | [View Release](https://github.com/Anuragzha/cityfix/releases/tag/v1.0.0) |

> **System Requirements (Android APK):** Android 6.0+ (API 23+), ~58 MB storage, Camera + GPS permissions for issue reporting, Internet for Firebase sync.

---

## Security & Credentials

All sensitive credentials are **excluded from this repository** via `.gitignore`:

| File / Pattern | Why Excluded |
| --- | --- |
| `**/firebase_options.dart` | Contains Firebase API keys, App IDs, Sender IDs |
| `**/firebase-messaging-sw.js` | Contains FCM Web push credentials |
| `**/google-services.json` | Android Firebase configuration |
| `.firebaserc` | Firebase project binding |
| `*.keystore`, `*.jks`, `**/key.properties` | Android release signing keystore |
| `.env`, `.env.*` | Environment variable overrides |

**Safe-to-commit example templates** are provided at:
- `apps/citizen_app/lib/firebase_options.example.dart`
- `apps/citizen_app/web/firebase-messaging-sw.example.js`
- `apps/admin_dashboard/lib/firebase_options.example.dart`
- `apps/admin_dashboard/web/firebase-messaging-sw.example.js`
