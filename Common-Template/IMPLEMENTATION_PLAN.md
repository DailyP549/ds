# AgriSmart - Implementation Plan

## Goal

**App name:** AgriSmart (`agrismart`, application id `com.example.agrismart`)

**Statement:** AgriSmart is an offline-first farm companion that helps farmers keep track of their crops, daily field tasks, local market reference prices and farm finances in one simple mobile app.

**Outcome:** Opening the app shows a dashboard with a greeting, active crop and pending task counts, sample weather, quick actions and a farming tip. From the bottom navigation a farmer can add crops, check off tasks, browse reference market prices, open weather and crop-health guidance, and record income and expenses with a running net balance. Everything is stored locally on the device and works without an internet connection or login.

## Screens and bottom navigation

Bottom navigation items: **Home**, **Crops**, **Tasks**, **Market**, **More**.

| Navigation | Screen | What it does |
|---|---|---|
| Home | Dashboard (`home_screen.dart`) | Greeting hero card with live active-crop and pending-task counts, farm snapshot cards (sample weather and rain chance), quick actions, and a rotating-style farming tip. |
| Crops | Crops (`crops_screen.dart`) | Lists the farmer's crops with area, planting date and growth-stage chip; adds a crop through a validated dialog. |
| Tasks | Tasks (`tasks_screen.dart`) | Checklist with completion progress; tapping a checkbox or card toggles the task and updates dashboard counts. |
| Market | Market (`market_screen.dart`) | Illustrative commodity prices with a clear "not live mandi prices" disclaimer. |
| More | More hub (`more_screen.dart`) | Entry points to Weather, Disease (crop health guidance), Expenses and Settings. |
| More -> Weather | Weather (`weather_screen.dart`) | Sample weather card and metric cards (humidity, wind, rain probability), clearly labelled as demonstration values. |
| More -> Disease | Crop health assistant (`disease_screen.dart`) | Crop selector and symptom description; returns general, non-AI next-step guidance with a safety disclaimer. |
| More -> Expenses | Expenses (`expenses_screen.dart`) | Income, expense and net balance summary cards; list of transactions; dialog to add income or expense entries. |
| More -> Settings | Settings (`settings_screen.dart`) | Demo farmer profile, System/Light/Dark theme selector persisted on device, version and offline note. |

The app bar shows the AgriSmart brand and a profile button that opens Settings; secondary screens show a back button. There is no login because the app is a personal, offline-first companion.

## Data model and local persistence

All data is stored on-device with `shared_preferences`; there are no network calls and no account.

- `Crop`: `id`, `name`, `area`, `planted`, `stage` (default `Newly planted`). Seed data: Rice (2.5 acres, Vegetative) and Tomato (1 acre, Flowering).
- `FarmTask`: `id`, `title`, `detail`, `done`. Seed data: three pending tasks (irrigate rice field, inspect tomato plants, apply fertilizer).
- `FinanceEntry`: `id`, `title`, `amount` (whole rupees), `kind` (`income` / `expense`). Seed data: Seeds expense, Fertilizer expense and Vegetable sale income.
- `FarmData`: aggregate snapshot containing `crops`, `tasks`, `finances` and `themeMode` (`system` / `light` / `dark`).

`FarmStore` is the persistence boundary. `SharedPreferencesFarmStore` stores the whole `FarmData` snapshot as one JSON string under `agrismart.farm.v1`; a corrupt snapshot safely falls back to seed data. `MemoryFarmStore` provides a fast in-memory implementation for tests.

`FarmController` (`ChangeNotifier`) owns the in-memory state, validates and trims new input, computes pending/completed task counts and income/expense/net totals, writes through to the store after every mutation, and keeps working in memory if local storage fails. Data loads once at app start, falling back to the starter seed.

## Theme and `lib/` structure

Material 3 light and dark themes built from a farm-green palette (`AppTheme.light()` / `AppTheme.dark()`): forest green primary, leaf-green and warm amber accents, pale green-white light background and deep green-charcoal dark background. `AgriPalette` is a `ThemeExtension` adding income/expense colors, exposed through `context.colors` and `context.palette`. Components use rounded 12-16 px corners, outlined cards, a Material 3 `NavigationBar`, segmented buttons for choices and accessible contrast in both modes.

```text
lib/
  main.dart                    app entry point
  app.dart                     AgriSmartApp, AppShell, app bar, bottom navigation
  theme/
    app_theme.dart             M3 light/dark themes, AgriPalette, context helpers
  models/
    crop.dart                  Crop model + seed
    farm_task.dart             FarmTask model + seed
    finance_entry.dart         EntryKind + FinanceEntry model + seed
    farm_data.dart             versioned aggregate snapshot + JSON
  data/
    farm_store.dart            FarmStore, SharedPreferencesFarmStore, MemoryFarmStore
  state/
    farm_controller.dart       ChangeNotifier state, totals, validation, persistence
  navigation/
    app_destination.dart       enum of tabs and secondary screens
  utils/
    formatters.dart            rupee and signed-rupee formatters
  widgets/
    section_title.dart         section heading
    info_card.dart             dashboard snapshot cards
    mini_stat.dart             hero-card stat
    action_tile.dart           quick-action tile
    feature_card.dart          More hub tile
    finance_summary_card.dart  income/expense summary card
    weather_metric_card.dart   weather metric tile
    empty_state.dart           reusable empty state
    add_crop_dialog.dart       validated dialog for adding a crop
    add_expense_dialog.dart    validated dialog for adding income/expense
  screens/
    home_screen.dart           Home dashboard
    crops_screen.dart          Crops list
    tasks_screen.dart          Tasks checklist
    market_screen.dart         Market reference prices
    more_screen.dart           More tools hub
    weather_screen.dart        Sample weather
    disease_screen.dart        Crop health assistant
    expenses_screen.dart       Finance summary + transactions
    settings_screen.dart       Profile + theme selector
test/
  formatters_test.dart         currency formatting tests
  models_test.dart             JSON round-trip and seed tests
  farm_store_test.dart         SharedPreferences/Memory store tests
  farm_controller_test.dart    validation, totals, persistence tests
  widget_test.dart             navigation, dialogs, persistence, theme UI tests
```

## Milestones, screenshots and verification

Each milestone is a small working increment. Every milestone runs:

- `flutter analyze` -> 0 issues
- `flutter test` -> all tests pass (real output pasted into the report; see Risks for the local test-runner restriction)
- one real Chrome screenshot captured into `assets/screenshots/` using the prompt's PowerShell screen-capture script.

| Milestone | What it delivers | Screenshot | Commit unit |
|---|---|---|---|
| M1 | Project scaffold, Material 3 light/dark theme, `FarmData`/`FarmStore`/`FarmController` persistence, app shell with 5-item bottom navigation and Home dashboard. | `assets/screenshots/01-home-dashboard.png` | feat(ui): add dashboard and app shell |
| M2 | Crops screen with seeded crop cards, stage chips and validated Add crop dialog persisted locally. | `assets/screenshots/02-crops.png` | feat(crops): add crop list and add-crop dialog |
| M3 | Tasks screen with checklist, completion progress, tap-to-toggle and dashboard count sync. | `assets/screenshots/03-tasks.png` | feat(tasks): add task checklist with persisted completion |
| M4 | Market reference prices screen and More tools hub. | `assets/screenshots/04-market.png` | feat(market): add market reference prices and more hub |
| M5 | Weather screen with sample conditions and Crop health assistant with crop selector, symptom input and general guidance. | `assets/screenshots/05-weather.png` | feat(tools): add weather and crop health guidance screens |
| M6 | Expenses summary, net balance, transaction list and Add transaction dialog; Settings profile and persisted System/Light/Dark theme selector; final polish and tests. | `assets/screenshots/06-expenses.png` | feat(finance): add expenses tracking and settings |

Screenshots are whole-primary-screen captures taken from the running app in Chrome at `assets/screenshots/NN-short-name.png`. If a capture fails, the report says "screenshot not captured" instead of reusing or fabricating an image.

## Commit checkpoints

Commits are gated on explicit user approval. When approved, each checkpoint goes through the commit agent:

1. primary commit with the agreed message, then
2. `docs(changelog): record progression for <hash>` updating `CHANGELOG.md`, then push to `origin`.

Planned checkpoints: Step 1 audit, Step 2 plan, Step 3 structure, M1-M6, Step 5 final state (target 20 commits, or fewer if milestones are combined honestly rather than padded).

## Risks / open questions

- **Commits/push blocked:** `PROMPT.md` and `AGENTS.md` require an explicit user reply at every commit checkpoint. No staging, commit or push is done without it. The original `PROMPT.md` modification and untracked `Source-Code/AgriSmart/` reference folder are left untouched.
- **Local test runner blocked by Windows policy:** this machine's Smart App Control policy blocks Flutter's `flutter_tester.exe` host binary. `dart analyze` / `flutter analyze` run clean; tests are executed through an alternate real runner if available (Chrome web platform / integration test), and any runner that remains blocked is reported plainly rather than inventing a pass.
- **Android release build environment:** release APK/AAB builds need a working JDK, Android SDK platforms/build-tools and downloadable Gradle/Maven dependencies. If any required component is unavailable, the artifact is reported as not built.
- **Sample data only:** weather, market prices and the farmer profile are clearly labelled demo data, not live services or an AI diagnosis engine. Adding live APIs or an on-device database would be future work.
- **v1 editing scope:** crops, tasks and transactions can be added or toggled/completed; editing and deleting existing records is not part of the starter scope.
- **Application id:** `com.example.agrismart` is the template default and should be replaced with a publisher-owned id before store submission.
