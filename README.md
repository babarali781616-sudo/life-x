# LIFE X — engineering rehearsal package (NOT a release)

## STYLE X Phase 08

Open **STYLE X → Shopping & calendar** for PKR budgets, the shopping list, dated retailer observations, outfit planning, grooming, maintenance and spending reports. [Phase 08 report and screenshots](docs/STYLE_X_PHASE_08.md).

## STYLE X Phase 07

Open **STYLE X → Fashion Radar X** for local fashion research, seasonal planning and personal moodboards. [Phase 07 report, build results and screenshots](docs/STYLE_X_PHASE_07.md).

## STYLE X Phase 06

Open **STYLE X → Personal stylist** for offline consultations, ranked looks, outfit comparisons and editable style plans. [Phase 06 report, build information and screenshots](docs/STYLE_X_PHASE_06.md).

## STYLE X Phase 05

Open **STYLE X → Wardrobe** to manage owned clothing, photos, outfits, wear records and garment care. [Completion report, captures and Intel Mac build instructions](docs/STYLE_X_PHASE_05.md).

## STYLE X Phase 04

Open **STYLE X → Seasonal fashion** for weather-based dressing, the fabric encyclopedia, Eastern fashion, campus outfits, tailoring and capsule planning. [Completion report, screenshots and build instructions](docs/STYLE_X_PHASE_04.md).

## STYLE X Phase 03

Open **STYLE X → Colour studio** for the shared complexion profile, personal palettes, draping, outfit matcher and wardrobe planning. Build instructions, target-Mac verification status and screenshots are in the [Phase 03 completion report](docs/STYLE_X_PHASE_03.md).

## STYLE X Phase 02

Open **STYLE X** for body proportions, clothing fit, bilingual tailor cards and the LOOKS X workspace. [Completion report](docs/STYLE_X_PHASE_02.md) · [Offline visual reference preview](docs/STYLE_X_VISUAL_REFERENCES.html).

## STYLE X Phase 01

Open **STYLE X** in the rehearsal sidebar for the personal style dashboard and profile editor. The Phase 01 report includes build instructions, test results, Xcode preview locations and recovery steps. [Read the development report](docs/STYLE_X_PHASE_01.md).

This is incremental work derived from the recovered ClassPilot Pro and BabarSuite source archives, not an installed app. No production files were accessible or changed. The actual Mac is needed for real backup, build and migration verification. Read `docs/PROJECT_STATUS.md` and `docs/INSTALL_AND_ROLLBACK.md` first.

## Contents
- `NativeRehearsal/ClassPilotPro`: source-level adaptation of the existing native app with legacy module views and staging-only identity. `Build-Rehearsal.command` builds locally without installing or launching. The original source archives are separately retained in `original-source/`.
- `Sources/LifeXCore` and `Tests`: portable Swift 5-language-mode domain package and new tests.
- `BaselineTests`: recovered legacy portable tests; a Linux SQLite module shim and separate targets are the only harness adaptations. Core Data test excluded because Apple framework unavailable.
- `tools/stage_databases.py`: database-only rehearsal backup/staging utility; `test_stage.py` synthetic safety tests. Not full app backup or production migration.
- `tools/Discover-Mac.command`: read-only target inventory.
- `docs`: specification, status, architecture, migration report, tests and instructions.

## Reproduce tests
From the engineering package root, with compatible Swift installed:
```
swift test
cd BaselineTests && swift test && cd ..
cd tools && python3 -m unittest -v test_stage.py && cd ..
```

No release app is included. Do not copy the source or a rehearsal build over ClassPilot Pro. No credentials, real records or production databases are in the package.

## Glass Studio edition (2026-12-05)
Read [the Glass Studio update](docs/GLASS_EDITION.md) for the new appearance sliders, spring preview, compatibility notes and current verification limits.
