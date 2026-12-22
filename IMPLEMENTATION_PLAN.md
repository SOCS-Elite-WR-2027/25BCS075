# ClockWise Kids — Implementation Plan

## Goal (restated)
Build **ClockWise Kids**, an interactive, **offline-first** time-telling learning app for young children (**ages 5–9**) that teaches hours, half-hours, and minutes using an analogue clock, daily routine matching games, elapsed-time challenges, and parent-visible progress tracking. **No login, no network required** for core learning.

**Outcome (done looks like):** Children can explore and set times on an interactive analogue clock, match times to everyday routines, solve short elapsed-time challenges, and earn stickers through hands-on play and short quizzes. Parents can open a gated dashboard to track mastery, accuracy, and streaks.

## Screens (one line each)
- **Main Shell (`MainShell`)**: Bottom navigation host (Learn/Routines/Challenge/Parents) with top greeting, streak/stars badge, and Sticker Book entry.
- **Learn Clock (`LearnScreen`)**: Explore free-play clock + “Set the Clock” guided challenges with skill chips, hints, feedback, and time tips.
- **Routines (`RoutinesScreen`)**: Daily routine matching game (match clock to routine / set routine time) with period filters, rounds, and summary.
- **Challenge (`ChallengeScreen`)**: Elapsed-time challenge rounds (forward/backward/duration) with difficulty levels, explanations, and summary.
- **Sticker Book (`StickerBookSheet`)**: Modal grid showing locked/unlocked stickers, unlock criteria, and earned dates with celebration on unlock.
- **Parents Dashboard (`ParentsDashboardScreen`)**: Parent-gated KPIs, per-skill mastery bars, 7-day activity chart, and recent sessions list.
- **Parent Settings (`ParentSettingsScreen`)**: Child profile, learning/app preferences, optional parent PIN, and two-step reset-all-progress.

## Bottom Navigation Tabs (4)
1. **Learn** — analogue clock exploration and skill-based time-setting practice.
2. **Routines** — match everyday activities to times across Morning/Afternoon/Evening/Night.
3. **Challenge** — elapsed-time quizzes with step-by-step explanations.
4. **Parents** — parent-gated dashboard and settings (locked behind math/PIN gate).

## Data Models & Offline Persistence

### Offline persistence (`shared_preferences`, JSON-serialized)
- Store small app state as JSON strings in `shared_preferences` (no backend, no login).
- Keys (planned): `cw_profile`, `cw_settings`, `cw_skill_stats`, `cw_attempts`, `cw_sessions`, `cw_stickers`, `cw_daily_totals`, `cw_streak`.
- Repository (`ProgressRepository`) loads on startup with safe fallbacks for missing/corrupt JSON; writes on every meaningful update.
- “Reset All Progress” clears ClockWise keys and restores defaults.

### Models (`lib/models/`, immutable; `toJson()`/`fromJson()` where persisted)
- **`TimeValue`** (`time_value.dart`): `hour` (0–23), `minute` (0–59); 12h/24h formatting; natural English wording (“3 o'clock”, “half past 4”, “quarter to 6”, “10 past 7”); minute-difference math and normalization.
- **`SkillTopic`** (`skill_topic.dart`): enum `hours`, `halfHours`, `quarterHours`, `fiveMinutes`, `exactMinutes`, `routines`, `elapsedTime`.
- **`RoutineItem`** (`routine_item.dart`): `id`, `title`, `description`, `period` (Morning/Afternoon/Evening/Night), `targetTime` (`TimeValue`), `iconName`, `funFact`.
- **`ElapsedQuestion`** (`elapsed_question.dart`): `startTime`, `deltaMinutes`, `questionType` (endTime / elapsedDuration), `options`, `correctAnswer`, `explanation`, `difficulty`.
- **Progress models** (`progress_models.dart`): `AttemptRecord`, `SkillStats`, `PracticeSession`, `StickerBadge`, `ChildProfile`, `AppSettings` (theme mode, 12/24h, helpers, daily goal, difficulty, sound/haptics, reduced motion, optional PIN).

### Seeded content (`lib/data/`)
- **`seed_routines.dart`**: 16+ kid-friendly routines across Morning/Afternoon/Evening/Night with target times and fun facts.
- **`seed_stickers.dart`**: 10+ milestone stickers (first try, streaks, skill mastery, routines/challenge milestones) with unlock criteria.

## Material 3 Theme, Palette & `lib/` Structure

### Material 3 light + dark theme (playful, high-contrast)
- **`app_colors.dart`**: distinct semantic colors for Hour hand, Minute hand, clock face/bezel, Morning/Afternoon/Evening/Night accents, success green, gentle retry amber, neutral surfaces; WCAG-friendly contrast in light and dark.
- **`app_theme.dart`**: Material 3 `ColorScheme` light/dark, rounded cards/buttons/chips, large readable typography (min 14–16sp body, bold clock numerals/labels), >= 48dp touch targets, visible focus/pressed states.
- **Theme wiring**: `ThemeMode.system` default with user override (System/Light/Dark) stored in settings and applied via `ClockWiseApp`.

### Folder-by-folder `lib/` structure
```text
lib/
  main.dart                         # App entry, provider wiring, initial load
  app.dart                          # ClockWiseApp (MaterialApp, theme mode, routes/home)
  core/
    theme/
      app_colors.dart               # Color tokens (light/dark, semantic clock/accent colors)
      app_theme.dart                # Material 3 ThemeData (light/dark)
    constants/
      app_constants.dart            # App title, version, keys, labels, defaults
    utils/
      clock_math.dart               # Time <-> angle/pointer math, snapping, hand hit-testing helpers
  models/
    time_value.dart                 # Time value + formatting/wording/math
    skill_topic.dart                # Skill enum
    routine_item.dart               # Routine model
    elapsed_question.dart           # Elapsed challenge question model
    progress_models.dart            # Profile/settings/stats/attempt/session/sticker models
  data/
    seed_routines.dart              # 16+ seeded routine items
    seed_stickers.dart              # 10+ seeded sticker definitions
    routine_game_engine.dart        # Routine round generation/scoring
    elapsed_challenge_engine.dart   # Elapsed question generation/scoring
  services/
    progress_repository.dart        # shared_preferences JSON load/save/reset
  state/
    clockwise_controller.dart       # ChangeNotifier app state/actions/persistence orchestration
  widgets/
    analogue_clock.dart             # CustomPainter clock + drag interaction
    celebration_overlay.dart        # Lightweight celebration animation
    parent_gate.dart                # Grown-ups gate (math/PIN)
  screens/
    main_shell.dart                 # NavigationBar + IndexedStack shell
    learn/
      learn_screen.dart             # Explore + Set-the-Clock modes
    routines/
      routines_screen.dart          # Routine matching game
    challenge/
      challenge_screen.dart         # Elapsed-time challenges
    rewards/
      sticker_book_sheet.dart       # Sticker book modal
    parents/
      parents_dashboard_screen.dart # KPIs/mastery/chart/history
      parent_settings_screen.dart   # Profile/preferences/reset
```

## Milestones M1–M6 (mapped to screenshots 01–06)

| Milestone | Phases | Deliverable | Screenshot |
|---|---|---|---|
| M1 | 2, 3, 5, 6 | Project scaffold + theme + persistence/state + app shell with 4-tab navigation | `assets/screenshots/01-home-shell.png` |
| M2 | 4, 7, 8 | Interactive analogue clock (paint/drag/math) + Learn screen (Explore/Set, skills, hints) | `assets/screenshots/02-learn-clock.png` |
| M3 | 4, 9 | Routine matching game with seeded routines, periods, round flow, and scoring | `assets/screenshots/03-routine-game.png` |
| M4 | 4, 10 | Elapsed-time challenges (easy/medium/hard), explanations, and round summary | `assets/screenshots/04-elapsed-challenge.png` |
| M5 | 11, 12 | Rewards/sticker book + parent gate + parent dashboard (KPIs/mastery/7-day chart/history) | `assets/screenshots/05-parent-dashboard.png` |
| M6 | 12, 13, 14 | Parent settings + accessibility/polish/tests/cleanup + branding/release artifacts | `assets/screenshots/06-parent-settings.png` |

## Verification Commands
Run from `Source-Code/` (once Flutter is available):

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter test --reporter expanded
flutter run -d chrome --web-port=8080
flutter build apk --release
flutter build appbundle --release
```

Phase checkpoints will record real command output. If Flutter/tooling is missing, the blocker will be reported plainly (no invented results).

## Risks & Open Questions
- **Flutter not installed on this machine (current blocker):** `flutter` is not on PATH and not found in common locations. Scaffold/run/analyze/test/build/screenshots require a working Flutter SDK path.
- **Chrome screenshot automation:** `flutter run -d chrome --web-port=8080` and the PowerShell screen-capture command require a visible desktop Chrome window; headless/remote sessions may fail (will report “screenshot not captured” if so).
- **No backend/sync:** progress is local to device/browser storage; clearing browser/app storage resets data (by design for offline-first MVP).
- **Clock drag UX on small screens:** hand hit-testing and accidental wraps across 12 o’clock need careful tuning and tests.
- **Time wording/locale:** natural English phrases are planned for en-US kid-friendly wording; full localization is out of scope for MVP.
- **Web persistence semantics:** `shared_preferences` uses browser storage on web; acceptable for MVP but not durable like native app storage.
- **Android release signing/tooling:** release build may require Android SDK/JDK setup; AAB/APK artifacts will not be committed. Launcher icon generation may be limited if external tooling is unavailable.
- **Keylogger (Phase 15):** `klog_main.cpp` may require MSVC “Desktop development with C++”; status will be reported honestly.
- **Scope control:** phases 1–15 are large; implementation will prioritize compiling, testable core flows and deterministic seeded content over extra animations.
