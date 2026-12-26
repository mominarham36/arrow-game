# Arrow Flow — repository instructions

## Mission and boundaries

Build an original, polished Flutter arrow-routing puzzle for Android first, with potential iOS support later. Keep the app lightweight and playable without a backend, account or internet connection. Do not recreate a specific existing game or copy its levels, UI, art, audio, name or other assets.

Version 1 is ads-only. No payment gateway, purchases, server, login, database, analytics SDK, or cloud sync unless separately approved. Local storage is allowed. Never add live ad identifiers, credentials, signing secrets, tracking or store publication without explicit authorization. Use official test ads during development.

## Before editing

1. Read README.md and ROADMAP.md and inspect the actual repository (including pubspec.yaml, lib/, test/, and relevant Android configuration).
2. Run git status --short. Preserve the owner's uncommitted changes. Do not revert, overwrite or delete unrelated work. Never reset/clean the repository or commit/push unless requested.
3. Read existing implementations and nearby tests before modifying them. Names and paths in documentation are illustrative until confirmed.
4. Run baseline checks when practical: flutter pub get, flutter analyze, flutter test. Record pre-existing failures instead of silently attributing them to your edits.
5. Identify the first unfinished milestone in ROADMAP.md; work in order unless the owner requests otherwise. Do not regenerate the starter app or rewrite the whole project.

## Documentation continuity

- Before editing any source, every agent must read all project documentation that exists at the repository root: `AGENTS.md`, `README.md`, `ROADMAP.md`, `ARCHITECTURE.md`, and `HANDOFF.md`. If a document is missing, create or repair it as part of the documentation work before relying on its claims.
- Treat the actual source code and fresh command output as authoritative when documentation conflicts with implementation or historical notes. Do not copy an earlier agent's assumptions without verifying them.
- Preserve the architecture, persistence keys, gameplay invariants, design standards, and verification expectations documented in `ARCHITECTURE.md` unless the owner explicitly approves a change.
- After every significant implementation, behavior change, dependency change, or milestone, update `ARCHITECTURE.md` and/or `HANDOFF.md` with the actual responsibilities, decisions, commands, results, known issues, and next step. Update `ROADMAP.md` milestone evidence when milestone status changes.
- A handoff is incomplete if it only describes intended work: record what was actually inspected, run, changed, and left for manual verification so another agent can resume without this conversation.

## Engineering conventions

- Follow the existing Dart/Flutter style; use null safety, const where appropriate, clear naming and small focused methods. Format changed Dart files.
- Preserve the current game mechanics, three-life behavior, deterministic level generation, solver, valid-move hints, undo semantics, unlock/replay rules, and animation behavior unless a change is explicitly approved.
- Keep game domain logic independent of UI, persistence, networking, ads, and device feedback. Use small injectable services or interfaces when useful.
- Preserve persisted progress and hint balances; never lower an existing highest unlocked level. Inspect stored keys before changing persistence. If a schema or generator algorithm needs migration, document the plan and obtain approval before breaking existing saves or changing previously generated levels.
- Do not make UI changes that silently alter gameplay rules, difficulty, or puzzle data.
- Do not introduce unnecessary dependencies. Prefer existing packages and Flutter APIs. For a necessary new package, check its official documentation, supported platforms, license, compatibility, and size implications. Explain why it is needed.
- Support Chrome for quick development and Android for the real release. Guard native-only APIs and ad SDK calls so web tests/builds and gameplay remain usable. Do not assume an emulator or Windows desktop tooling is available.
- Keep sound/haptics optional and failures non-fatal. Do not block gameplay on audio, ad, or network requests. Avoid duplicate feedback and repeated taps during animation.
- Handle async lifecycle, mounted checks, loading states, failure cases, double taps, navigation, and controller disposal correctly. No indefinitely blocked loading state.
- Maintain accessible contrast, readable text, adequate touch targets, portrait-friendly responsive layout, and theme-aware colors in light and dark modes. Use an original visual identity; prefer simple vector-like puzzle visuals and efficient Flutter painting where appropriate, not large unnecessary assets.
- All puzzle gameplay remains available offline. Network availability is advisory, not an access gate. If ads are unavailable, continue the game naturally. Rewarded ads grant a reward only after the SDK confirms it, at most once per earned reward, and never require ad clicks. Handle privacy/consent and current platform policies before release.
- Do not fabricate successful test, build, device, or monetization results. Record what actually ran and what remains to be verified.

## Verification and handoff

For each milestone:

1. Add or update regression tests for changed functionality (unit/widget/service as appropriate; mock platform/ad integration).
2. Run dart format on changed Dart files, flutter analyze, and flutter test. Run relevant focused suites first if useful.
3. Keep the existing solver, generator, and undo tests passing. Retain the 10,000-level validation unless the owner specifically agrees to replace it.
4. Check git diff and review for regressions, redundant code, accidental assets, and unnecessary changes.
5. Verify Chrome behavior when possible; report Android-only checks needing a real device.
6. Update ROADMAP.md with actual evidence and README.md if setup or architecture changed. Summarize files changed, commands and results, tradeoffs, unresolved issues, and the next milestone.

## Approval checkpoints

Plan and implement incremental changes; stop for decisions requiring the owner, including:
- Material changes to game rules, difficulty balance, existing generated levels or monetization.
- New external services, paid resources, live ad IDs, consent/legal decisions, credentials or signing.
- Release/publishing, deployment, destructive changes, or Git commits/pushes.
- Missing source or audio assets that cannot be safely recovered.

Do not claim a milestone done merely because code was written. Keep the project runnable between milestones.
