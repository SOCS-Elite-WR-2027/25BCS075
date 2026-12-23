# ClockWise Kids

**Domain:** Children and Education
**Target Age Group:** Young children (ages 5–9) & parents
**Platform:** Flutter (Android & Web) — Offline-first
**Package ID:** `com.example.clockwise_kids` (v`1.0.0+1`)

---

## Problem Description & Solution

Learning to read an analogue clock and understand how time flows through the day can be challenging for young children when numbers and clock hands feel abstract.

**ClockWise Kids** solves this with a playful, **offline-first** Flutter app (no login, no ads, no internet required):
- An **interactive analogue clock** lets children drag the hour and minute hands to explore and practice **hours, half-hours, quarter-hours, 5-minute intervals, and exact minutes**.
- **Daily routine matching games** connect everyday activities (waking up, breakfast, school, homework, bedtime) to real clock times across Morning, Afternoon, Evening, and Night.
- **Short elapsed-time challenges** help kids figure out end times and durations across Easy, Medium, and Hard tiers with visual clock arcs and step-by-step explanations.
- **Parent-visible progress tracking** stores attempts, streaks, skill mastery, and session history locally behind a kid-safe **Grown-Ups Only** gate.

## Application Outcome / Use

Children master telling time hands-on with an interactive analogue clock and routine-matching games, while short elapsed-time challenges, milestone stickers, and parent-visible progress reports build practical real-world time skills.

---

## Key Features

### 1. Learn Tab (`LearnScreen`)
- **Custom Interactive Analogue Clock (`AnalogueClock`)**: Color-coded hour (indigo) and minute (orange) hands, optional 5-minute helper numerals (`00`–`55`), digital readout (`12-hour` or `24-hour`), and natural English time phrases (e.g., `"3 o'clock"`, `"half past 4"`, `"quarter to 6"`, `"10 past 7"`).
- **Explore Mode**: Free-play clock hand dragging where the hour hand moves proportionally with the minute hand and wraps across 12 o'clock.
- **Set the Clock Mode**: Guided target-time challenges filtered by skill chips (*O'Clock*, *Half Past*, *Quarter Past/To*, *5 Minutes*, *Every Minute*), complete with hints, instant feedback, and a **Time Tip** card.

### 2. Routines Tab (`RoutinesScreen`)
- **16 Seeded Daily Routines (`SeedRoutines`)**: Covers *Morning*, *Afternoon*, *Evening*, and *Night* activities, each with a target time and kid-friendly fun fact.
- **Two Game Modes (5-question rounds)**:
  - **Match the Clock**: Choose the matching analogue clock from 4 options.
  - **Set the Routine Time**: Drag the interactive clock hands to match the routine.

### 3. Challenge Tab (`ChallengeScreen`)
- **Elapsed-Time Puzzles (`ElapsedChallengeEngine`)**: 5-question rounds across **Easy**, **Medium**, and **Hard** levels.
- **Two Question Types**: Forward/backward end-time problems and elapsed-duration questions, illustrated with shaded elapsed-time arcs, side-by-side Start/End clocks, and expandable **"Show Me Why"** explanations.

### 4. Rewards & Sticker Book (`StickerBookSheet`)
- **11 Earnable Milestone Stickers (`SeedStickers`)**: Unlocks automatically as children practice (e.g., *First Try*, *High Five*, *Star Collector*, *On a Roll*, *Clock Hero*, *Routine Pro*, *Time Traveler*, *Minute Master*, *Half-Hour Hero*, *Goal Getter*, and *Week Winner*).

### 5. Parent Dashboard & Settings (`ParentsDashboardScreen`, `ParentGate`, `ParentSettingsScreen`)
- **Grown-Ups Only Gate**: Randomized multiplication check with an optional local 4-digit Parent PIN.
- **Progress Insights**: Overview KPIs (*Total Questions*, *Overall Accuracy*, *Day Streak*, *Stickers Earned*), per-skill mastery progress bars (*New* / *Practicing* / *Mastered*), a **7-Day Practice Activity** bar chart against the daily goal, and the 10 most recent practice sessions.
- **Settings & Profile**: Child display name and avatar picker, 12h/24h default, minute-helper default, daily question goal slider (5–30), default difficulty, Material 3 theme mode (*System* / *Light* / *Dark*), reduced-motion/haptics toggles, optional Parent PIN, and two-step **Reset All Progress**.

---

## Architecture & Tech Stack

- **Framework:** Flutter (Material 3, custom `CustomPainter` clock, `IndexedStack` + `NavigationBar`)
- **State Management:** `provider` (`ClockWiseController` extending `ChangeNotifier`)
- **Offline Storage:** `shared_preferences` via `ProgressRepository` (JSON-serialized local storage with safe fallback defaults; zero backend or account required)

### Repository Structure
```text
.
├── Source-Code/                   # Flutter application root (run Flutter commands here)
│   ├── lib/
│   │   ├── app.dart               # ClockWiseApp (Material 3 light/dark ThemeMode)
│   │   ├── main.dart              # Provider setup & initial repository load
│   │   ├── core/
│   │   │   ├── constants/         # AppConstants (labels, keys, routes)
│   │   │   ├── theme/             # AppColors & AppTheme (light + dark Material 3)
│   │   │   └── utils/             # ClockMath (radians, snapping, hand hit-testing)
│   │   ├── models/                # TimeValue, SkillTopic, RoutineItem, ElapsedQuestion, progress models
│   │   ├── data/                  # SeedRoutines, SeedStickers, RoutineGameEngine, ElapsedChallengeEngine
│   │   ├── services/              # ProgressRepository (shared_preferences JSON persistence)
│   │   ├── state/                 # ClockWiseController (actions, streaks, sticker unlocks)
│   │   ├── widgets/               # AnalogueClock, ParentGate, CelebrationOverlay
│   │   └── screens/               # MainShell, Learn, Routines, Challenge, StickerBook, Parents
│   ├── test/                      # 21 unit & widget tests across engines, models, and screens
│   ├── android/                   # Android platform project
│   └── web/                       # Web platform project
├── apk/                           # Release APK output location
├── assets/screenshots/            # App screenshots folder
├── setup/                         # Agent instructions, commit skill, and Windows keylogger helper
├── IMPLEMENTATION_PLAN.md         # Architecture & milestone plan
└── CHANGELOG.md                   # Commit-by-commit progression log
```

---

## Getting Started

Run all Flutter commands from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test --reporter expanded
```

### Run the App
```powershell
cd Source-Code
flutter run -d chrome --web-port=8080   # Web preview in Chrome
flutter run                             # Connected Android device or emulator
```

### Build Release Artifacts
```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

Copy outputs to `apk/` (for example, `apk/clockwise_kids-1.0.0.apk`).

---

## Verification & Build Status

- **Toolchain verified:** Flutter `3.50.4` (stable), Dart `3.14.4`
- **Static analysis (`flutter analyze`):** `No issues found!`
- **Automated tests (`flutter test`):** All 21 tests passing across unit tests (`time_value_test.dart`, `clock_math_test.dart`, `progress_repository_test.dart`, `routine_game_engine_test.dart`, `elapsed_challenge_engine_test.dart`) and widget tests (`navigation_test.dart`, `learn_screen_test.dart`, `routine_screen_test.dart`, `challenge_screen_test.dart`, `parent_dashboard_test.dart`)
- **Android release APK:** Built at `apk/clockwise_kids-1.0.0.apk` (`17.47 MB`, `android-arm64`)
- **Screenshots:** `assets/screenshots/` currently contains `.gitkeep` (screenshots not yet captured)
