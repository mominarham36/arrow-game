# Arrow Flow architecture

This document describes the implementation currently in the checkout. The source code, tests, and fresh command output take precedence over historical notes.

## Product and boundaries

Arrow Flow is a Flutter/Dart, single-player arrow-routing puzzle. It is offline-first and currently has no backend, account, database, analytics, ads SDK, payment gateway, or cloud sync. Android is the primary target; the code also supports Chrome and retains the standard iOS project. Gameplay rules are kept in Dart domain code and are not coupled to persistence, audio, haptics, or a network.

## Repository structure

```text
arrow_flow/
├─ android/                 Android host project and manifests
├─ ios/                     iOS host project retained for future support
├─ web/                     Flutter web host assets and manifest
├─ assets/sounds/           release.wav, blocked.wav, victory.wav
├─ lib/
│  ├─ main.dart             App bootstrap and MaterialApp/theme wiring
│  ├─ game/                 Domain model, engine, solver, generator, gameplay UI
│  ├─ screens/              Home, level selection, settings, result screens
│  ├─ services/             Progress, settings, and optional feedback adapters
│  └─ theme/                Shared palette and light/dark Material themes
├─ test/                    Unit, integration-style domain, service, and widget tests
├─ pubspec.yaml             SDK, package, and asset declarations
├─ README.md                Setup and product overview
├─ ROADMAP.md               Milestones and evidence log
├─ AGENTS.md                Repository operating rules
├─ ARCHITECTURE.md          This implementation map
└─ HANDOFF.md               Current status and resume instructions
```

## Source responsibilities

### App and presentation

- `lib/main.dart`: initializes Flutter bindings, loads `SettingsController`, and builds `ArrowFlowApp`. `ListenableBuilder` rebuilds `MaterialApp` when theme settings change.
- `lib/game/game_screen.dart`: stateful gameplay coordinator. It owns the current `GameEngine`, `LevelProvider`, progress and feedback services, hint state, loading/saving guards, move animation, pointer-to-cell conversion, HUD, and `BoardPainter`.
- `lib/game/game_screen.dart` / `BoardPainter`: a `CustomPainter` for the board grid, arrows, turn tiles, exit gates, active animated route, and hint styling. It reads the active `ArrowFlowPalette`; it does not decide puzzle validity.
- `lib/screens/home_screen.dart`: loads highest unlocked level and routes to continue, level selection, settings, or a new game.
- `lib/screens/level_selection_screen.dart`: displays the visible level range, locks levels above the supplied highest unlocked level, and opens a selected level.
- `lib/screens/game_result_screen.dart`: win/loss result presentation with navigation/retry/next-level callbacks supplied by gameplay.
- `lib/screens/settings_screen.dart`: persists sound, vibration, and dark-mode toggles through `SettingsController` and prevents overlapping saves while a toggle is being written.

### Domain/game engine

- `lib/game/game_engine.dart`: defines `Direction`, `ArrowColor`, the record type `Cell`, immutable `GameArrow` and `LevelConfig`, `MovePreview`, and mutable `GameEngine`.
- `GameEngine` starts each level with three lives, owns the remaining arrows and successful-move history, previews routes, applies turn tiles, checks collisions/circular routes/correct gates, removes successful arrows, decrements lives on invalid moves, and supports restart/load/undo. Undo only restores a successful arrow; it never restores lives. `isWon` means no arrows remain and `isLost` means zero lives.
- `lib/game/level_data.dart`: five handcrafted tutorial `LevelConfig` instances (`gameLevels`).
- `lib/game/level_provider.dart`: returns handcrafted levels 1–5 and delegates level 6+ to `LevelGenerator`; labels handcrafted levels `Tutorial`.

## Game engine and data flow

1. `main()` loads settings, then `ArrowFlowApp` opens `HomeScreen`.
2. Home/level selection chooses a level number. `GameScreen` asks `LevelProvider` for that level and restores the highest unlocked level from `ProgressService`; requested levels above the saved value are rejected.
3. A board tap is converted to a `(row, col)` cell. `GameEngine.previewMove` walks one cell at a time, changes direction at turn tiles, stops at a boundary exit, and returns success/failure plus the path.
4. `GameScreen` stores the preview in `_activeMove`, runs the move animation, then calls `releaseArrow` only after the animation completes. This keeps state changes out of the in-flight animation and blocks duplicate taps with `isAnimating`.
5. Completed, blocked, hint, and undo actions call `FeedbackService`; feedback failures are swallowed so gameplay continues.
6. A win calls `ProgressService.unlockLevel(current + 1)` without lowering saved progress. Result UI is shown while progress is being saved; navigation is guarded during the save.

## Solver and hints

`lib/game/puzzle_solver.dart` creates a temporary `GameEngine`, optionally replaces its remaining arrows with the current board state, and repeatedly selects the first arrow whose preview succeeds. It records positions, removes them in the simulation, and reports solvability, move list, and remaining arrows. `findHint` returns the first move from that simulation and never mutates the player's engine. The solver is intentionally simple and deterministic because generated routes are validated against it.

## Level generation

`lib/game/level_generator.dart` uses `LevelGenerator.generatorVersion == 3` and `_StableRandom`, a seeded Park–Miller-style integer generator, with the level number as the seed. Procedural generation begins at level 6. It selects interior turn tiles, proposes non-overlapping arrow starts and routes, prefers cells on existing routes to create dependencies, assigns/reuses exit-gate colors, reverses the generated arrow list, and runs final solver validation. The same level number therefore produces the same puzzle for a fixed generator implementation. Do not change generator behavior or version without considering saved/replay compatibility and migration.

Current difficulty configuration:

| Levels | Board | Arrows | Turns | Label |
| --- | ---: | ---: | ---: | --- |
| 1–5 | handcrafted | varies | varies | Tutorial |
| 6–9 | 5×5 | 5 | 1 | Beginner |
| 10–19 | 5×5 | 12 | 2 | Easy |
| 20–35 | 6×6 | 16 | 3 | Medium |
| 36–60 | 7×7 | 21 | 4 | Challenging |
| 61–100 | 8×8 | 26 | 5 | Hard |
| 101–200 | 9×9 | 30 | 6 | Expert |
| 201+ | 10×10 | 35 | 7 | Master |

## State and persistence

`ProgressService` and `SettingsController` use `SharedPreferencesAsync`. Missing values use safe defaults. Existing progress is never lowered.

| Key | Owner | Type/default | Meaning |
| --- | --- | --- | --- |
| `highest_unlocked_level` | `ProgressService` | int / 1 | Highest level available for play/replay |
| `remaining_hints` | `ProgressService` | int / 3 | Persistent free-hint balance; clamped to non-negative on read |
| `sound_enabled` | `SettingsController` | bool / true | Enables bundled audio cues |
| `vibration_enabled` | `SettingsController` | bool / true | Enables system haptics |
| `dark_mode` | `SettingsController` | bool / false | Selects the dark Material theme |

`resetProgress` removes only `highest_unlocked_level`; it does not currently reset the hint balance. Treat these key names and semantics as a compatibility contract.

## Design system and themes

`lib/theme/app_theme.dart` defines `ArrowFlowPalette.light` and `.dark`, including canvas/surface/ink/outline colors, board/grid colors, turn-tile colors, blue/amber arrow colors, success/warning/danger, and hint color. `ArrowFlowTheme.light()` and `.dark()` build Material 3 themes with shared typography, rounded cards/buttons, 48px icon targets, and palette-aware foreground/background colors. `ArrowFlowPalette.of(context)` is used by gameplay painting and screens so dark mode changes board and UI colors together. The visual language is original, calm, vector-like, and uses no large image assets.

## Audio, haptics, animation

- `FeedbackService` is an injectable boundary over `AssetAudioCuePlayer` (`audioplayers` + `AssetSource`) and `SystemHapticFeedbackDriver` (`HapticFeedback`). It honors sound/vibration independently, catches platform/audio errors, and disposes the audio player without making navigation fail.
- Successful non-final release: `release.wav` + light impact. Final release: `victory.wav` + medium impact. Blocked move: `blocked.wav` + medium impact, or heavy impact when it loses the last life. Hint and undo use light impact only. Invalid/ignored taps do not call feedback.
- `GameScreen` owns one 300ms `AnimationController`. On each valid tap, duration is proportional to path length: successful moves use 100ms/step, blocked moves 180ms/step, clamped to 220–1800ms. `BoardPainter` renders the active path based on the controller value. The engine mutates only after `forward()` completes; ticker cancellation exits safely. `dispose` disposes the controller and asynchronously releases feedback audio.

## Dependencies and technical decisions

Declared runtime dependencies are Flutter, `cupertino_icons`, `shared_preferences`, and `audioplayers`. Development dependencies are `flutter_test`, `flutter_lints`, and `shared_preferences_platform_interface` for in-memory widget-test preferences. There is no state-management framework: small stateful widgets, `ChangeNotifier` for global settings, and service objects keep the project lightweight. Custom painting avoids heavy board assets; pure Dart domain logic makes solver/generator tests fast and platform-independent. Audio and haptics are optional side effects with injectable interfaces for tests.

## Invariants for future work

Keep three lives, deterministic generation, solver validation, valid-move hints, successful-move-only undo, progressive unlock/replay, and animation guards unchanged unless the owner explicitly approves a gameplay change. Keep persistence keys stable. Keep web/offline gameplay usable when native feedback or future ads are unavailable. Any approved architecture change must be reflected here and in `HANDOFF.md`.
