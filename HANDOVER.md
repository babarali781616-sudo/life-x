# LIFE X project handover

Prepared 7 December 2026 for continuation in Google Antigravity.

## Current checkpoint

Open the extracted folder `LifeX-Engineering` in Antigravity. The native project lives at `NativeRehearsal/ClassPilotPro`, and `Package.swift` at the root provides the portable domain test targets. Source backup `../LIFE-X-Handover-Backup.zip` contains the project folder as captured at handover time. SHA-256 and archive member verification are recorded in `HANDOVER-MANIFEST.txt`. The Phase 08 pre-change recovery point remains `checkpoint/LIFE-X-before-Phase-08.zip`.

Phase 08 is the active development checkpoint. Its shopping and calendar screens, persistence work and test fixtures are present in the tree. Its release report and final archive have not been created yet. Read `docs/STYLE_X_PHASE_08_PROGRESS.md` and the Phase 08 implementation in `NativeRehearsal/ClassPilotPro/Features/StyleX` and `ColourStudio` before editing.

No Git worktree was found at the project root, so there is no Git commit or branch to restore. The source ZIP and milestone checkpoints provide recovery.

## Architecture and modules

LIFE X is a SwiftUI macOS application based on recovered ClassPilot Pro source, with the Discipline X and Lift X code adapted into the same source tree. The native UI and local WebKit experiences use Swift 5 language mode, SQLite and Foundation-based domain models. See `ARCHITECTURE.md` and `DATABASE.md`.

The source includes command center, academics, attendance, Discipline X, Lift X, routines and habits, food and nutrition, workouts and weight, analytics, profile and settings, imports and exports, and modular STYLE X. STYLE X includes profile/body and fit work from early phases, Colour Intelligence, wardrobe records, grooming, personal styling, Fashion Radar, and the unfinished Phase 08 shopping and lifestyle planner. `FEATURE_STATUS.md` tracks their state.

The Glass Studio visual system is already present. Preserve its navigation, color palette, translucent panels, theme settings, reduced-motion controls and macOS-native surfaces. See `ARCHITECTURE.md`.

## Data and backups

The handover archive is a source-code archive, not a backup of a user's live databases or Mac preferences. No live user database was inspected or copied. The repository includes historical source archives and staging-only tooling. Do not describe the source checkpoint as a personal-data backup.

Use `tools/stage_databases.py` only for a private, separately verified rehearsal copy. Follow `docs/DATA_MIGRATION.md` and `docs/INSTALL_AND_ROLLBACK.md`. The staging app requires an explicit `LIFEX_STAGE_DIR`; it refuses implicit access to default live locations. Preserve original databases and their backups.

## Build and verification

The development host is Linux, so this handover did not produce a linked or launched macOS application. The available portable Swift and browser fixture suites passed at the recorded checkpoint. The native Intel app build, actual Ventura runtime, notifications, signing and DMG packaging remain unverified. Exact local commands are in `BUILD_GUIDE.md`.

## Next work

Finish the Phase 08 release report, final source archive, and any remaining checks. Then address the pending user milestones from `FEATURE_STATUS.md` and `ROADMAP.md` one at a time. A final Intel-compatible DMG belongs after those milestones and after a native Mac build, install, data backup/restore and runtime acceptance test.

For the continuation prompt, read `ANTIGRAVITY_START_PROMPT.md`.
