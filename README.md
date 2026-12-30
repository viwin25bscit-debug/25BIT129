# TREVIA — Community Tree-Planting & Eco-Tracking App

> **App ID:** `271`  
> **App Name:** `TREVIA`  
> **Package ID:** `com.example.trevia`  
> **Version:** `1.0.0+1`  
> **Platforms:** Android & Web  
> **Repository:** `25BIT129`

---

## Overview

**TREVIA** is an offline-first mobile and web application built with **Flutter** and **Material 3** (Forest Green `#1B4332` & Leaf Green `#52B788`). It helps individuals, volunteers, and local greening chapters catalogue tree species, plan sapling quantities, log plantation drives, track tree health, manage community events, and export reports — with no account login or internet connection required.

---

## Features

- **Branded Splash & Onboarding** — Forest-to-Leaf gradient splash screen and a 3-page introduction explaining planting drives, growth monitoring, and community collaboration.
- **Home Dashboard** — Community impact hero card with annual goal progress bar, 2×2 planting statistics (`Trees Planted`, `CO₂ Offset`, `Active Members`, `Upcoming Events`), upcoming drives with live RSVP toggle, active member strip, and recent eco-activities.
- **5-Tab Bottom Navigation** — Persistent `IndexedStack` shell with **Home**, **Trees**, **Events**, **Community**, and **Profile** tabs.
- **Searchable Tree Catalogue** — Offline botanical cards for 8 curated species with search (common/scientific name), category filters (`Shade`, `Flowering`, `Fruit`, `Medicinal`, `Native`), growth-rate filter, sorting, and full **Tree Details** pages (care specs, benefits, and step-by-step planting instructions).
- **Favourites & Planting List** — Locally persisted favourite species and sapling quantity manager (`+ / −` steppers, remove, clear all, and estimated annual CO₂ offset).
- **Plantation Records & History** — Validated form to log, search, filter, sort, edit, and safely delete (with confirmation dialog and Undo) planting sessions including species, quantity, date, location, height (cm), growth status, and notes.
- **5-Status Tree Growth Tracking** — Dedicated overview and one-tap status updates across **Planned**, **Newly Planted**, **Growing**, **Healthy**, and **Needs Attention**.
- **Plantation Events & Participation** — Create, edit, delete, search, and filter `Upcoming`, `Ongoing`, and `Completed` events with persisted **Register / Withdraw** flows and strict duplicate-registration prevention.
- **Offline Community Feed** — Publish announcements and planting updates offline, filter by post type, like posts, and view the Top Planters leaderboard.
- **Statistics & Charts** — Live KPI totals, stacked and horizontal **Tree Health Breakdown**, 6-month **Monthly Progress** bar chart, and **Top Species Planted** ranking computed directly from saved records.
- **Editable Profile & Achievements** — Customizable display name, role, chapter, and bio with live participation totals and 5 dynamic unlockable eco-badges.
- **Settings & About** — Persisted theme switcher (`Light` / `Dark` / `System`), notification preferences, language selection (`English`, `Hindi`, `Tamil`, `Spanish`, `French`), privacy controls, onboarding replay, and app info.
- **Export & Local Backup** — RFC-4180 **CSV** export, pure-Dart **PDF 1.4** summary report generation, and schema-validated local **JSON backup & restore**.
- **Accessibility & Responsiveness** — Semantic labels, constrained wide-screen desktop layout (`ResponsiveContent`), global `ErrorWidget.builder` fallback, and startup error boundary.

---

## End Users

- **Eco Volunteers & Planters** — Log tree plantings, track sapling survival/health, and join local drives.
- **Community & Chapter Coordinators** — Create and manage plantation events, post announcements, and monitor participation and milestones.
- **Students, Campus Clubs & NGOs** — Organize campus greening initiatives, browse native tree care guides, and export CSV/PDF reports for documentation.
- **Home Gardeners & Nature Enthusiasts** — Bookmark favourite species, review planting instructions, and plan personal sapling lists offline.

---

## Technical Workflow

### Architecture

```text
UI Screens & Reusable Widgets (Material 3, Forest & Leaf Green)
        │
        ▼  ListenableBuilder
State Layer (ChangeNotifier Controllers)
  ├── SettingsController            (theme, notifications, language, privacy, profile, onboarding)
  ├── FavouritesController          (saved favourite species IDs)
  ├── PlantingListController        (species → sapling quantities)
  ├── PlantationRecordsController   (CRUD + 5-stage growth tracking)
  ├── EventsController              (event CRUD + duplicate-guarded registrations)
  └── CommunityFeedController       (offline posts, pinning, likes)
        │
        ▼  JSON Serialization
Persistence & Services Layer
  ├── StorageService                (abstract interface)
  │     ├── SharedPreferencesStorageService  (Android & Web offline storage)
  │     └── InMemoryStorageService           (unit & widget testing)
  └── ExportBackupService           (CSV export, pure-Dart PDF 1.4, validated JSON backup/restore)
```

### Runtime Flow

1. **Startup (`main.dart`)** — Initializes Flutter bindings, registers a global `ErrorWidget.builder` fallback, creates `SharedPreferencesStorageService`, and loads all controllers concurrently inside a `try/catch` startup boundary.
2. **Entry Gate (`_AppEntryGate`)** — Shows the animated `SplashScreen` → routes first-time users to `OnboardingScreen` → enters the 5-tab `AppShell`.
3. **Offline Data Flow** — Every create, edit, delete, RSVP, like, or preference update mutates controller state, serializes to versioned JSON via `StorageService`, and notifies subscribed `ListenableBuilder` widgets immediately.
4. **Export & Backup Flow** — `ExportBackupService` transforms in-memory controller state into escaped CSV text, a single-page PDF 1.4 byte payload, or a versioned JSON snapshot (`app: "TREVIA"`, `schemaVersion: 1`) validated before any restore overwrites local keys.

### Tech Stack & Key Packages

| Component | Details |
|---|---|
| **Framework** | Flutter `3.50.3` (stable) / Dart `3.14.3` |
| **UI System** | `material_ui` (Material 3, Light & Dark themes) |
| **Persistence** | `shared_preferences: ^2.5.6` |
| **Formatting** | `intl: ^0.20.3` |
| **Build Targets** | Android (`APK` / `AAB`) & Web (`build/web`) |

### Project Structure

```text
trevia-app/
├── README.md
├── IMPLEMENTATION_PLAN.md
├── apk/
│   ├── trevia-1.0.0.apk              # Release APK (50.03 MB)
│   └── trevia-1.0.0.aab              # Release AAB (49.51 MB)
├── assets/screenshots/               # Captured app screenshots
└── Source-Code/
    ├── pubspec.yaml
    ├── lib/
    │   ├── main.dart
    │   ├── core/                     # Theme, sample data, formatters
    │   ├── models/                   # Data models & JSON serialization
    │   ├── services/                 # StorageService & ExportBackupService
    │   ├── state/                    # ChangeNotifier controllers
    │   ├── widgets/                  # AppShell, StatTile, EmptyState, ResponsiveContent
    │   └── screens/                  # All feature screens
    └── test/                         # Widget & unit tests
```

### Build & Run

```powershell
cd Source-Code
flutter pub get
flutter analyze                       # Static analysis (0 issues)
flutter run -d chrome --web-port=8080 # Run on Chrome
flutter build web                     # Production web bundle
flutter build apk --release           # Release Android APK
flutter build appbundle --release     # Release Android App Bundle
```
