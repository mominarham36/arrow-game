# Arrow Flow

An original, lightweight, single-player arrow-routing logic puzzle for Android, built with Flutter and Dart. iOS is a future target.

The goal is to build a polished, replayable game with at least 1,000 levels and an effectively endless, deterministic level generator. Version 1 will be free to play with optional rewarded ads and occasional interstitial ads; gameplay works offline.

## Gameplay

- Tap an arrow to send it along its direction and through fixed turn tiles.
- Release arrows through their matching exit gates. Other arrows can block the route.
- A valid move removes an arrow; an invalid move costs a life and returns the arrow.
- Clear all arrows to win; lose all three lives to fail.
- Hints identify a valid move; undo restores a successful move without refunding lost lives.
- Levels unlock progressively and previously unlocked levels can be replayed.

This is an original game. Do not copy other games' levels, artwork, branding, sounds or exact interface.

## Development environment

The current development machine is Windows. The owner reported Flutter 3.41.9, Dart 3.11.5, Android SDK 35, and Git installed. Confirm actual versions rather than pinning to these reports.

Chrome is the preferred quick development target. Android APK testing is performed on a real phone; a working emulator is not required. Visual Studio for Windows desktop is not needed for this Android-first workflow.

From the repository root in PowerShell:

```powershell
flutter --version
flutter doctor
flutter pub get
flutter run -d chrome
```

Quality checks:

```powershell
flutter analyze
flutter test
```

Individual existing test suites (verify filenames in the checkout):

```powershell
flutter test test/puzzle_solver_test.dart --reporter expanded
flutter test test/level_generator_test.dart --reporter expanded
flutter test test/game_engine_undo_test.dart --reporter expanded
```

Build an APK for phone testing once the Android setup and checks are ready:

```powershell
flutter build apk --debug
```

Expected default debug APK: `build/app/outputs/flutter-apk/app-debug.apk`. Production builds, signing and store release are separate milestones.

## Architecture (expected, verify against source)

```text
arrow_flow/
  android/
  ios/
  web/
  assets/
    sounds/
      release.wav
      blocked.wav
      victory.wav
  lib/
    main.dart
    game/                 # puzzle models, engine, solver, generation and game screen
    screens/              # home, level selection, result, settings
    services/             # local progress/settings and feedback
    theme/                # shared light/dark palette and Material theme
  test/
  pubspec.yaml
  README.md
  AGENTS.md
  ROADMAP.md
```

The actual checkout is authoritative. Do not create duplicate directories or replacement files simply to match this diagram.

- Game engine, solver and generator: pure Dart domain logic where practical; independent of ads, platform effects and UI.
- Presentation: Flutter widgets, shared light/dark theme tokens, CustomPainter and existing animation controller.
- Persistence: SharedPreferencesAsync or the existing equivalent. Preserve existing keys and saved progress.
- Feedback: bundled WAV assets played through audioplayers; Flutter native haptics.
- Monetization: later, isolated behind an ads service with a safe web/offline implementation.

No backend, remote database, login, account, subscription or payment gateway is required for v1.

## Historical progress

The owner reported passing 12 solver tests, 9 generator tests (including 10,000 generated unique and solvable levels), and 5 undo tests. Existing home, level selection, progress saving, hints, undo, animations and result screens have been reported working. The analyzer reported zero issues before the latest settings/audio work.

These are historical results, not a guarantee about the current checkout. Re-run checks after reading the latest source.

Settings and sound integration were the latest work item; verify which pieces actually exist before completing them.

See [ROADMAP.md](ROADMAP.md) for the remaining work and [AGENTS.md](AGENTS.md) for coding instructions.
