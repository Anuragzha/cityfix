# Changelog

All notable changes to CityFix are documented in this file.

Format: [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) — [Semantic Versioning](https://semver.org/spec/v2.0.0.html)

---

## [v1.0.0] — 2026-11-28 🎉 First Public Release

### ✨ Added — Citizen App (`apps/citizen_app`, 37 Routes)

**Onboarding & Authentication**
- Animated institutional splash screen (`/splash`) with tricolour governance strip, concentric civic seal, and deterministic portal initialization progress bar
- Multi-step feature tour (`/welcome`, `/onboarding`)
- Firebase Auth: Email/Password Sign Up & Sign In, Forgot Password reset, Indian Mobile (+91) OTP verification
- Pan-India PIN Code & Location resolver — 28 States & 8 UTs, 70+ major cities, `^[1-8]\d{5}$` validation with interactive India map confirmation

**Dashboard & Discovery**
- Home dashboard (`/home`) with real-time KPI cards (Open / In Progress / Resolved / Total), live India map with status-coded pins, push permission prompt card, search bar, and 6-category shortcuts
- Full-screen India civic map (`/map`, `/map/fullscreen`, `/map/filters`) — Survey Vector & Satellite Terrain modes, Markers / Heatmap / Severity Cluster toggles, 7-dimension filter panel

**Grievance Reporting**
- 5-step report creation flow (`/report` → category → media → location → confirmation)
- 6 civic categories: Roads, Sanitation, Drainage, Electricity, Safety, Others
- 4 severity tiers: Low, Medium, High, Critical
- Camera & gallery photo attachments (≤3 per report) with client-side JPEG resizing (≤120 KB inline Firestore payload)
- India-bounded GPS pin drop (6.4°–37.2°N, 68.0°–97.5°E) with instant `CF-XXXXXX` tracking receipt

**Tracking & Gamification**
- My Reports tracker (`/reports`, `/reports/pending`, `/reports/in-progress`, `/reports/resolved`) with live status pills
- Audited resolution timeline (`/reports/:id/timeline`) — submission, routing, SLA, notes, resolution timestamps
- Citizen profile with gamification points (+10 submission, +25 resolution), resolution rate, Web iPhone device bezel preview frame
- Community feed (`/issues/nearby`) with atomic upvotes and real-time comments

**Push Notifications (3-Layer Architecture)**
- **Layer 1 — Browser/PWA:** Firebase Messaging Service Worker + `ServiceWorkerRegistration.showNotification()` (Android Chrome compatible)
- **Layer 2 — Native Android:** `cityfix_updates` high-priority `NotificationChannel`, Android 13+ `POST_NOTIFICATIONS` runtime permission
- **Layer 3 — Foreground:** Persistent `notificationsProvider` root listener, unread Alerts badge, in-app `SnackBar` with View action

### ✨ Added — Admin Operations Dashboard (`apps/admin_dashboard`, 19 Routes)

- Role-gated Firebase Auth (`admin`, `dispatcher`, `inspector`) at `/login`
- Pan-India command overview (`/dashboard`) — Live KPIs, India Issue Map, Category donut chart, Recent Activity audit feed
- Priority Intelligence (`/intelligence`), India Map (`/map`), Heatmap Studio (`/heatmap`)
- Multi-dimensional issue filtering — 28 States & 8 UTs, cities, 6-digit PINs, India Post Zone Prefixes (1–8), categories, priority chips, status, date range
- Issue lifecycle: assign department + staff UID + SLA hours; status transitions (Triaged → In Progress → Resolved → Closed / Rejected); audited admin notes
- 6-digit PIN Code Filters page with India Post Zone Prefix shortcuts and live PIN Zone Map Preview
- User directory, category SLA config, analytics (trend / bar / donut), CSV / JSON export, notifications center

### ✨ Added — Shared Design System (`packages/cityfix_design_system`)

- Official GovTech palette — Off-white `#F4F6F9` canvas, Sovereign Navy `#0B2545`/`#0B3B75`, tricolour governance strip
- Bundled Inter static font (400/500/600/700) with tabular figures
- `CityFixLogoMark`, `CityFixEmblem`, civic category icon set
- Offline India geo-map engine with all States, UTs, and major cities
- Shared chart widgets (donut, bar, trend line)
- Zero mock data — all widgets render clean empty/zero states

### ✨ Added — Infrastructure & CI/CD

- **GitHub Actions CI** (`.github/workflows/ci.yml`): `dart format`, `flutter analyze`, 52 automated tests, Web release builds — Flutter 3.44.1 pinned
- **Firebase Deploy workflow** (`.github/workflows/deploy-firebase.yml`): `workflow_dispatch`-triggered Firebase Hosting + Firestore Rules + Android APK build with 7-secret GitHub Secrets pattern
- **Hardened Firestore Security Rules** (`firestore.rules`): Active-account enforcement, staff-only issue mutations, India coordinate validation, photo payload bounds, atomic upvote guards
- **Firebase Hosting:** Citizen app → `cityfix-app` site; Admin dashboard → `cityfix-ops` site
- **Android Release APK:** `CityFix-v1.0.0.apk` (58.3 MB) — `flutter build apk --release`

### 🌐 Live Deployments

| Portal | URL |
| --- | --- |
| Citizen App (Web/PWA) | https://cityfix-app.web.app |
| Admin Operations Dashboard | https://cityfix-ops.web.app |
| GitHub Repository | https://github.com/Anuragzha/cityfix |

### 🔒 Security Audit — v1.0.0

**Status: ✅ CLEAN — No credentials leaked**

| Check | Result |
| --- | --- |
| `firebase_options.dart` in git history | ❌ Not tracked — excluded by `.gitignore` |
| `google-services.json` in git history | ❌ Not tracked — excluded by `.gitignore` |
| `firebase-messaging-sw.js` (real) in git | ❌ Not tracked — excluded by `.gitignore` |
| `.firebaserc` in git | ❌ Not tracked — excluded by `.gitignore` |
| `AIza*` Firebase API Key in any commit | ✅ Not found across full git history |
| Hardcoded `apiKey` values in tracked files | ✅ Only `String.fromEnvironment()` calls and `YOUR_*` placeholders |
| `*.keystore` / `*.jks` signing files | ✅ Not tracked |
| `.env` files | ✅ Not tracked |
| Example templates committed | ✅ `firebase_options.example.dart` + `firebase-messaging-sw.example.js` (placeholder values only) |

---

[v1.0.0]: https://github.com/Anuragzha/cityfix/releases/tag/v1.0.0
