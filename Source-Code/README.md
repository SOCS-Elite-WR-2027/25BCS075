# ClockWise Kids — Source Code

Flutter application source for **ClockWise Kids**, an offline-first time-telling learning app for young children (ages 5–9).

## Run & Test
```powershell
flutter pub get
flutter analyze
flutter test --reporter expanded
flutter run -d chrome --web-port=8080
flutter run                              # Android device / emulator
```

## Build Release APK / AAB
```powershell
flutter build apk --release --target-platform android-arm64
flutter build appbundle --release
```

## Code Layout
- `lib/core/` — Material 3 light/dark theme tokens (`app_colors.dart`, `app_theme.dart`), constants, and `clock_math.dart`
- `lib/models/` & `lib/data/` — Time/routine/challenge/progress models, seeded routines & stickers, and game/challenge engines
- `lib/services/` & `lib/state/` — Local `shared_preferences` JSON persistence (`ProgressRepository`) and `ClockWiseController`
- `lib/widgets/` & `lib/screens/` — Interactive `AnalogueClock`, `ParentGate`, `LearnScreen`, `RoutinesScreen`, `ChallengeScreen`, `StickerBookSheet`, `ParentsDashboardScreen`, and `ParentSettingsScreen`
- `test/` — Unit and widget tests (`21` passing)
