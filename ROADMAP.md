# Arrow Flow — implementation roadmap

Status: handoff from a manually developed prototype to Codex in VS Code. Update checkboxes only when evidence exists in the actual checkout. Historical reports below are not fresh test results.

## 0. Current baseline audit — do first

- [x] Inspect actual repository, git status, dependencies, persistence keys, level generation, UI and test files.
- [x] Run flutter pub get, flutter analyze, flutter test; document actual results and pre-existing failures.
- [x] Determine whether settings, feedback service and sound assets are partially implemented.
- [x] Establish a short prioritized plan; preserve all working behavior.

Reported working features:
- Core engine, arrow paths/turn tiles, collisions, matching gates, lives and level completion.
- Five handcrafted tutorial/demo levels; procedural generation beyond level 5.
- Deterministic generator and solver; 10,000 generated levels reported unique and solvable; very high level numbers supported.
- Home screen, level selection, locked/unlocked levels and replay; highest unlocked progress saved locally.
- Hints and undo; undo restores a successful arrow release without restoring lives; restart/new level clears undo history.
- Existing arrow move animations and manual victory/defeat result screens.
- Historical test results: 12 solver, 9 generator, 5 undo tests; analyzer clean before settings/audio changes.

Reported difficulty configuration (verify before treating as authoritative; the owner requested stronger progression from level 10):

| Level | Board | Target arrows | Turn tiles | Difficulty |
| --- | --- | ---: | ---: | --- |
| 1–5 | Handcrafted | Varies | Varies | Tutorial |
| 6–9 | 5x5 | 5 | 1 | Beginner |
| 10–19 | 5x5 | 12 | 2 | Easy |
| 20–35 | 6x6 | 16 | 3 | Medium |
| 36–60 | 7x7 | 21 | 4 | Challenging |
| 61–100 | 8x8 | 26 | 5 | Hard |
| 101–200 | 9x9 | 30 | 6 | Expert |
| 201+ | 10x10 | 35 | 7 | Master |

Do not retune automatically. Difficulty should later be play-tested for engagement, not merely measured by arrow count.

## 1. Complete settings, audio and haptics — current implementation priority

- [x] Verify persistent sound, vibration and light/dark preference settings; home settings entry.
- [x] Verify or implement feedback service with audioplayers and Flutter HapticFeedback; inspect actual APIs and dependencies.
- [x] Confirm bundled assets exist: assets/sounds/release.wav, blocked.wav, victory.wav; register in pubspec.yaml. The approved WAV pack is present and registered.
- [x] Wire feedback into existing handleTap, useHint and undoMove (or equivalent methods) only on real completed actions.
- [x] Successful release: soft release sound + light haptic. Blocked move: blocked sound + medium haptic. Win: victory cue + medium haptic. Loss: blocked cue + stronger haptic. Hint/undo: light haptic.
- [ ] Avoid double feedback on final winning/losing moves. Invalid/ignored taps do not trigger action feedback.
- [x] Audio and haptic toggles work independently. No gameplay delay or crash from platform failures. Chrome sound and physical haptics still require manual platform verification.
- [x] Add focused tests and run all existing checks. Feedback, widget, core and 10,000-level suites pass.

Acceptance: game behavior and animations unchanged; effects are controlled by settings; preferences survive restart.

## 2. Professional UI and accessibility

Direction: a distinct, modern, calm, premium-feeling logic puzzle. Build a coherent original visual system, not a clone of a reference screenshot. Use the approved working name Arrow Flow for now; branding, icon and app identifier can be finalized with the owner later.

- [x] Define shared color palette, typography, spacing, button/card styles, and theme configuration. Light and dark both supported, including painter colors.
- [x] Redesign home (clear primary Play/Continue action, progress, level selection, settings).
- [x] Redesign level selection with scalable pagination or lazy list, labels for difficulty, locked/unlocked state, and clear current level.
- [x] Redesign gameplay HUD (level, remaining arrows, lives, hint/undo/restart), board layout, turn tiles, gates, result screens, settings, and errors/loading.
- [ ] Preserve readability on small screens and especially dense 10x10 puzzles; check hit testing and touch target sizes, use symbols/direction in addition to color where useful.
- [ ] Verify no clipping/overflow across mobile portrait sizes, safe areas, Chrome and dark mode. Reserve layout space if later ads are added; never overlap the gameplay board.
- [x] Add widget tests for navigation and theme behavior where practical.

Acceptance: consistent original UI, clear game state, complete dark theme, no gameplay regression.

## 3. Animation and player experience

- [ ] Retain existing successful move animation and blocked return behavior. Improve easing, path motion, subtle feedback, hint highlight, success particles, and result transitions.
- [ ] Keep effects efficient on low-end Android devices; avoid heavy assets or animation frameworks unless justified.
- [ ] Prevent duplicate moves, life loss or wins during animation; verify fast taps, restart, back navigation and lifecycle transitions.
- [ ] Consider a concise contextual tutorial teaching gates, turns and blocking. Do not introduce new game rules without approval.
- [ ] Play-test early levels, including 10–20, for retention and challenge. Propose difficulty changes separately; preserve known puzzle generation and saved progress unless approved.

Acceptance: smooth, responsive interactions and stable game state. Actual device performance still needs Android testing.

## 4. Hybrid connectivity and AdMob test integration

- [ ] Keep core gameplay and local progress offline. No compulsory internet connection and no ads-only gate to standard levels.
- [ ] Handle offline, ad no-fill, timeout, dismissal, app backgrounding and network loss without blocking gameplay. Use a connectivity hint where useful, not as proof the internet works.
- [ ] Create a small ad service/interface with Android test implementation and unsupported-platform/web no-op. Use official current Google Mobile Ads Flutter docs and approved test IDs only.
- [ ] Rewarded ad proposal: optional additional hint(s) after free hints are exhausted; show reward amount upfront and grant only on the confirmed reward event, once. Respect offline and no-fill.
- [ ] Interstitial proposal: sparse, frequency-capped natural breaks after completed levels, never every move, never during a puzzle, never on app launch. Start conservatively; confirm cadence with the owner before release. Do not block Next Level if an ad is unavailable.
- [ ] No banners by default; evaluate later only if they do not interfere with play or cause accidental clicks. Do not require ad clicks.
- [ ] Design testable reward/grant handling and interstitial gating; avoid duplicate ads and duplicate rewards.
- [ ] Verify current AdMob/Google Play consent, ad placement, privacy and applicable data disclosure requirements before any real ads. No live IDs or release without owner approval.
- [ ] No payment processing or in-app purchases in v1; revisit store billing requirements separately if monetization evolves.

Acceptance: offline playable, ads testable on Android, no ad dependency in game engine, safe web behavior, no incorrect rewards.

## 5. Android device QA and release prep

- [ ] Run flutter analyze, flutter test; build a debug APK and record actual build path/result.
- [ ] Owner tests APK on real Android phone: cold start, offline/online transitions, rapid taps, settings persistence, sound, vibration, unlock/replay, hints, undo, restart, failure and win screens, late-level dense boards, ad test flows.
- [ ] Check app size, startup, memory/frame performance, storage and battery impact as feasible. Record device/OS and evidence rather than claiming unmeasured performance.
- [ ] Finalize app name, package ID, original app icon/splash and privacy policy/data safety content with owner. Verify current Play target SDK and testing/release requirements from official documentation.
- [ ] Prepare production signing and AAB only with owner's approval and secure local secret handling. Never commit signatures, private keys, keystores or credentials.
- [ ] Store listing screenshots, description, content rating, ads disclosure, release checklist and owner-approved publishing. Do not publish automatically.

## Deferred until after v1

- iOS release, paid ad removal or IAP, Razorpay/other gateways (subject to applicable store billing rules), backend/account/cloud sync, leaderboards, daily challenges, analytics, extra modes and themes.

## Milestone log

For every completed milestone, add the date, changed files, commands actually executed, test/build results, outstanding manual checks, deviations, and next milestone. Do not erase historical notes.

### 2026-12-26 — Milestone 0 audit and milestone 1 complete

- Inspected the actual Flutter project, persistence keys, game engine, generator/solver, screens and tests. Existing owner changes for settings were preserved.
- `flutter pub get`: passed with `audioplayers` resolved to 6.7.1. `flutter analyze`: no errors; existing `avoid_print` infos remain in generator/solver tests.
- Baseline `flutter test`: 26 tests passed; `test/widget_test.dart` failed to load because its `main` was commented out. The test was repaired to exercise the home screen with the official in-memory SharedPreferencesAsync test backend.
- Added `lib/services/feedback_service.dart` with injectable audio/haptic boundaries, `AssetSource` WAV playback, independent settings gates, platform-failure protection, audio cleanup and final-win feedback de-duplication. Wired real completed releases, blocked moves, hints and undo in `lib/game/game_screen.dart`.
- Registered `assets/sounds/release.wav`, `blocked.wav` and `victory.wav` in `pubspec.yaml`; verified all three files are present.
- Added `test/feedback_service_test.dart`; focused feedback, undo, solver and generator suites pass, including 10,000 generated unique/solvable levels.
- Removed a duplicate progress save after a win; unlock semantics are unchanged.
- Outstanding manual checks: Android haptic behavior, Chrome sound after user interaction, persistence across an app restart, and device behavior during rapid taps/backgrounding.
- Next milestone: milestone 2 UI and accessibility improvements.

### 2026-12-26 — Milestone 2 UI and accessibility implementation

- Added `lib/theme/app_theme.dart` with shared palette tokens, typography, button/card styles, surfaces, contrast-aware board colors and light/dark Material themes.
- Redesigned home, level selection, settings and result screens with responsive constrained layouts, themed surfaces, clearer hierarchy, larger controls and semantic labels.
- Updated gameplay HUD and `BoardPainter` to use the active palette in both themes; added a semantic puzzle-board description without changing hit testing or game mechanics.
- Removed the remaining analyzer informational notices by eliminating diagnostic `print` calls from tests while retaining the 10,000-level solvability and uniqueness assertions.
- Added widget coverage for app launch, home-to-level navigation and dark-theme switching in `test/widget_test.dart`.
- Verification: `dart format` passed; `flutter analyze` reports `No issues found`; `flutter test` passes all 32 tests including 10,000-level validation; `flutter build web` succeeded with `build/web` output; `git diff --check` passed.
- Outstanding manual checks: Chrome viewport inspection, small portrait layout/overflow checks and Android dark-mode/accessibility verification.
- Next milestone: animation and player-experience polish, beginning with manual fast-tap and lifecycle testing.
