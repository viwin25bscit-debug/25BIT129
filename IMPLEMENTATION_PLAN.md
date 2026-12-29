# IMPLEMENTATION_PLAN.md — Trevia

> **Status:** Draft — awaiting approval before writing any app code.
> **Working directory:** `Source-Code/` (Flutter project targeting Android & Web/Chrome).

---

## 1. Goal

- **App name:** Trevia (`trevia_app`)
- **Proposed package ID:** `com.example.trevia_app`
- **Statement** *(proposed — confirm or edit before M1)*: An offline-first travel & trip planner that helps solo travelers and small groups organize itineraries, daily activities, packing checklists, and trip budgets in one place — no account or internet required.
- **Outcome:** Opening Trevia shows a polished Material 3 home dashboard with upcoming trips, quick stats, and bottom navigation to browse trips, plan daily itineraries & packing lists, track expenses, and toggle app settings (including light/dark theme). All data persists locally on device and in the browser.

---

## 2. Core Features

1. **Trip Management** — Create, edit, delete, and mark trips as upcoming, active, or completed (destination, date range, cover color/icon, notes, budget target).
2. **Day-by-Day Itinerary** — Add, reorder/edit, toggle complete, and delete activities per trip day (time slot, title, location, category: stay/food/transport/sightseeing, optional notes).
3. **Packing Checklist** — Per-trip categorized packing list (Essentials, Clothing, Electronics, Toiletries, Misc) with progress bar, quick-add, and default starter templates.
4. **Budget & Expense Tracker** — Log trip expenses by category, view total spent vs. trip budget, remaining balance, and category breakdown chart.
5. **Search & Filtering** — Filter trips by status (`All`, `Upcoming`, `Past`) and search trips or itinerary items offline.
6. **Offline-First Local Persistence** — All state saved locally immediately on change; ships with curated sample trip data on first launch (with option to reset or clear data in Settings).
7. **Theme & Accessibility** — Material 3 light and dark themes (plus System default), clear contrast, semantic labels, and responsive layouts for phone and Chrome preview.

---

## 3. Screens & Bottom Navigation

### Bottom Navigation Items (4 tabs)
1. **Home** — Dashboard showing the next upcoming trip countdown, summary stats (trips, packed %, spend), and quick actions.
2. **Trips** — Searchable, filterable list of all trips with a floating action button (FAB) to create a new trip.
3. **Budget** — Cross-trip or selected-trip expense overview with category breakdown bars and quick expense entry.
4. **Settings** — Theme mode switcher (Light / Dark / System), currency symbol preference, sample data reset, and app info.

### All Screens (one line each)
- **Home Screen (`HomeScreen`)** — Displays active/next trip highlight card, quick stats row, and recent activity shortcuts.
- **Trips List Screen (`TripsScreen`)** — Searchable list of trips filterable by status with swipe/menu delete and "+ New Trip" FAB.
- **Create / Edit Trip Sheet (`TripFormSheet`)** — Modal form for trip title, destination, start/end dates, budget, and theme accent.
- **Trip Detail Screen (`TripDetailScreen`)** — Tabbed detail view for a selected trip containing Overview, Itinerary, Packing, and Expenses sub-tabs.
- **Itinerary Tab / View (`ItineraryView`)** — Day-grouped timeline of planned activities with status checkboxes and add/edit modal.
- **Packing Tab / View (`PackingView`)** — Categorized packing checklist with completion progress indicator and starter-list generator.
- **Budget Screen (`BudgetScreen`)** — Expense summary cards, category spending breakdown, and filterable expense log with add/delete.
- **Settings Screen (`SettingsScreen`)** — Theme mode toggle (System/Light/Dark), currency selector, reset/clear local data, and version info.

---

## 4. Architecture & Data Model

### Architecture (Offline-First, Clean & Lightweight)
- **State management:** Built-in Flutter `ChangeNotifier` + `ListenableBuilder` (zero heavy boilerplate, easy to test, compatible across Android & Web).
- **Persistence:** `shared_preferences` storing versioned JSON blobs behind a `StorageService` interface (works seamlessly on both Android and Chrome/Web with no native DB compilation issues).
- **Repository layer:** `TripRepository` owns CRUD operations, sample-data seeding, and automatic persistence on mutation.
- **Layering:** `Models` → `Services / Storage` → `Repositories / Controllers` → `Screens & Widgets`.

### Data Model
```text
Trip
├── id: String
├── title: String
├── destination: String
├── startDate: DateTime
├── endDate: DateTime
├── budget: double
├── colorIndex: int
├── notes: String
├── itinerary: List<ItineraryItem>
├── packingItems: List<PackingItem>
└── expenses: List<ExpenseItem>

ItineraryItem
├── id: String
├── dayIndex: int (1-based)
├── time: String (e.g., "09:30")
├── title: String
├── location: String
├── category: ActivityCategory (sightseeing | food | transport | stay | other)
├── isDone: bool
└── notes: String

PackingItem
├── id: String
├── name: String
├── category: PackingCategory (essentials | clothing | electronics | toiletries | misc)
└── isPacked: bool

ExpenseItem
├── id: String
├── title: String
├── amount: double
├── category: ExpenseCategory (stay | food | transport | activities | shopping | other)
└── date: DateTime

AppSettings
├── themeMode: ThemeMode (system | light | dark)
└── currencySymbol: String (default: "$")
```

### Key Dependencies (minimal)
- `flutter` (SDK)
- `shared_preferences` — local JSON persistence (Android + Web)
- `intl` — date and currency formatting
- `flutter_lints` & `flutter_test` (dev)

---

## 5. Theme & Folder Structure

### Theme (Material 3, Light + Dark)
- Seed color: Deep Teal (`#0F766E`) with warm amber accent (`#D97706`) via `ColorScheme.fromSeed`.
- Consistent 16 dp screen padding, 16 dp card corner radius, subtle elevation (0–1) with outlined/tonal M3 surfaces.
- Full support for `ThemeData.light` and `ThemeData.dark` driven by `AppSettings.themeMode`.

### `Source-Code/lib/` Folder Structure
```text
lib/
├── main.dart                         # App entry point, MaterialApp, theme wiring
├── core/
│   ├── theme/
│   │   └── app_theme.dart            # Material 3 light & dark ThemeData + tokens
│   ├── constants/
│   │   └── sample_data.dart          # Curated initial trips for first launch
│   └── utils/
│       └── formatters.dart           # Date range, countdown & currency helpers
├── models/
│   ├── trip.dart                     # Trip model + JSON serialization
│   ├── itinerary_item.dart           # ItineraryItem + ActivityCategory enum
│   ├── packing_item.dart             # PackingItem + PackingCategory enum
│   ├── expense_item.dart             # ExpenseItem + ExpenseCategory enum
│   └── app_settings.dart             # ThemeMode & currency settings model
├── services/
│   └── storage_service.dart          # shared_preferences JSON read/write wrapper
├── state/
│   ├── trip_controller.dart          # ChangeNotifier managing trips & persistence
│   └── settings_controller.dart      # ChangeNotifier managing theme & currency
├── widgets/
│   ├── app_shell.dart                # Bottom NavigationBar shell (4 tabs)
│   ├── trip_card.dart                # Reusable trip summary card
│   ├── stat_tile.dart                # Compact KPI metric tile
│   └── empty_state.dart              # Friendly empty-state placeholder widget
└── screens/
    ├── home_screen.dart              # Dashboard tab
    ├── trips_screen.dart             # Trips list tab + search/filter
    ├── trip_form_sheet.dart          # Create / edit trip modal bottom sheet
    ├── trip_detail_screen.dart       # Tabbed trip detail container
    ├── itinerary_view.dart           # Day-grouped itinerary tab
    ├── packing_view.dart             # Categorized packing checklist tab
    ├── budget_screen.dart            # Expenses & category breakdown tab
    └── settings_screen.dart          # Theme, currency, data reset & about tab
```

---

## 6. Milestones (M1 – M6)

Each milestone is a working, compiling, commit-ready increment verified with `flutter analyze` and `flutter test`.

| Milestone | Deliverable | Screenshot |
|---|---|---|
| **M1 — Foundation & Shell** | Initialize Flutter project in `Source-Code/`, add M3 light/dark `app_theme.dart`, data models, `StorageService`, and 4-tab `AppShell` navigation skeleton | `assets/screenshots/01-app-shell.png` |
| **M2 — Home Dashboard & Trips List** | Sample data seeding, `TripController` persistence, `HomeScreen` (next trip card + KPI stats), `TripsScreen` (search + status filter), and `TripFormSheet` (create/edit/delete trips) | `assets/screenshots/02-home-trips.png` |
| **M3 — Trip Detail & Itinerary** | `TripDetailScreen` with tabs and `ItineraryView` (day-grouped activities, add/edit/delete, completion toggle, category icons) | `assets/screenshots/03-itinerary.png` |
| **M4 — Packing Checklist** | `PackingView` with categorized checklist, progress bar, quick-add, toggle packed, delete, and starter template generator | `assets/screenshots/04-packing.png` |
| **M5 — Budget & Expense Tracker** | `BudgetScreen` and trip Expenses tab with total/remaining summary, category breakdown bars, add/delete expenses, and currency formatting | `assets/screenshots/05-budget.png` |
| **M6 — Settings, Dark Mode & Polish** | `SettingsScreen` (Light/Dark/System toggle, currency picker, reset sample data, clear all data), empty states, UI polish, and comprehensive unit/widget tests | `assets/screenshots/06-settings-dark.png` |

### Verification per Milestone
1. `flutter analyze` → **0 errors** (clean lint output).
2. `flutter test` → **all unit & widget tests passing**.
3. Run app (`flutter run -d chrome --web-port=8080`) and capture screenshot to `assets/screenshots/NN-short-name.png`.
4. List changed files and confirm commit before staging/committing/pushing.

---

## 7. Risks & Open Questions

1. **App concept confirmation:** The plan assumes **Trevia** is an offline-first travel & trip planner. Confirm or provide your own `Statement` / `Outcome` before M1.
2. **Repository layout:** Currently the template lives inside `Common-Template/` (a nested git repo) while `25BIT129` is at the root. Confirm whether `Source-Code/`, `assets/`, `apk/`, and `setup/` should be created at the root of `25BIT129` or inside `Common-Template/`.
3. **Keylogger / Changelog tooling:** `python` is not currently installed (needed by `Common-Template/setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`), and PowerShell execution policy blocks `.ps1` scripts. Confirm whether to install Python or update `CHANGELOG.md` manually.
4. **Android device testing:** `adb` is installed under `ANDROID_HOME` (not on `PATH`) with no device attached; web/Chrome previews will be used for screenshots unless an emulator or device is connected.
5. **Local keylogger artifacts:** `Common-Template/.gitignore` is missing `*.exe` and `*.log` rules, causing `klog_main.exe` and `logs/2026-12-29__11-06-08.log` to show as untracked. Confirm whether to add those ignore rules.
