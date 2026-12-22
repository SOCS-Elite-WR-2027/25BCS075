# ClockWise Kids

**ClockWise Kids** is an interactive, offline-first Flutter app for young children (ages 5–9) to learn telling time on an analogue clock.

## What it includes
- **Learn tab**: draggable analogue clock, Explore mode, and Set-the-Clock challenges (o'clock, half past, quarter past/to, 5-minute, every minute).
- **Routines tab**: daily routine matching game (Morning/Afternoon/Evening/Night) with 5-question rounds and score summary.
- **Challenge tab**: elapsed-time puzzles (easy/medium/hard), forward/backward/duration questions, and "Show Me Why" explanations.
- **Rewards**: sticker book + unlock notifications based on practice milestones.
- **Parents tab (gated)**: multiplication/PIN gate, KPI dashboard, skill mastery, 7-day activity chart, recent sessions, and settings (profile, theme, goals, PIN, reset).

## Offline-first
- No login, no backend.
- Progress/settings/stickers/sessions are stored locally with `shared_preferences` (JSON).

## Project structure
- `Source-Code/` — Flutter app source (run all Flutter commands here)
- `assets/screenshots/` — required app screenshots (to be captured when Flutter/Chrome are available)
- `apk/` — release artifacts output location (`.apk`/`.aab` are not committed)
- `setup/` — OpenCode/skill/keylogger setup

## Run (after Flutter is installed)
```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter analyze
flutter test --reporter expanded
```

## Build release artifacts
```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```
Then copy outputs to `../apk/` (do not commit binaries).

## Screenshots (required when runnable)
Save real captures to:
- `assets/screenshots/01-home-shell.png`
- `assets/screenshots/02-learn-clock.png`
- `assets/screenshots/03-routine-game.png`
- `assets/screenshots/04-elapsed-challenge.png`
- `assets/screenshots/05-parent-dashboard.png`
- `assets/screenshots/06-parent-settings.png`

## Environment status (this run)
- Flutter SDK was **not available** on PATH or at `C:\src\flutter\bin\flutter.bat` in this environment.
- Because of that, `flutter create/pub get/analyze/test/run/build` and Chrome screenshots could **not** be executed here.
- Code and tests were written manually; run the commands above after installing Flutter.
