# Feature status

Status describes the recovered engineering tree as inspected on 7 December 2026. “Present” means source implementation exists. It does not imply native Mac build or installed-app verification.

| Module | State | Evidence and remaining verification |
|---|---|---|
| Personal command center | Present in source | ClassPilot SwiftUI overview and navigation. Native build/runtime not checked here. |
| Academic and university management | Present | Courses, schedules, periods, sessions, profile and attendance records. Phase 08 projects periods read-only. Confirm live data/import behavior on Mac. |
| Discipline X | Adapted in rehearsal tree | Suite routines, checks and focus domain/UI exist. Cross-module completion behavior requires Mac integration test. |
| Lift X | Adapted in rehearsal tree | Workout, exercise, set, weight and nutrition code exists. Source level only. |
| Nutrition and food | Present | Food logs, intake, meal and nutrition records exist. Cross-app duplicate reconciliation is incomplete in legacy migration notes. |
| Productivity, habits and focus | Present with gaps | Routine and focus structures exist. Original status document lists timer pause/resume and recovery gaps. |
| Analytics and ranking | Partial | Analytics exist. Earlier project status records rank as a provisional view and lists missing coverage and policy snapshots. |
| Profile, settings and appearance | Present in source | Profile editor and shared glass/theme settings exist. Original install identity and settings migration are not verified. |
| Import/export and recovery | Partial | SQLite and profile backup paths plus staging helper exist. Full live-app data migration is not completed. |
| LOOKS X and grooming | Present in source | Routine, appearance and grooming records are present. Native macOS operation is untested. |
| STYLE X profile/body/fit | Implemented through earlier phases | Reports and captures are under `docs/STYLE_X_PHASE_01.md` through `07.md`. Native app still requires target Mac validation. |
| STYLE X Colour Intelligence | Implemented through Phase 04 | Offline analysis, profile, palette, draping and matcher source and browser fixture. |
| Digital Wardrobe | Implemented Phase 05 | Inventory, garment photos, outfits, wear history and care source. |
| Personal Stylist | Implemented Phase 06 | Rule-based offline advice, saved conversations/plans, optional reviewed provider integration. |
| Fashion Radar X | Implemented Phase 07 | Cited trend source records, local research feeds and moodboard. External feed outcomes vary by network and publisher. |
| Smart shopping, budgets and lifestyle calendar | In progress, Phase 08 | Local notebook and 16 WebKit workspace sections, shopping ledger, budget, comparisons, calendar, grooming and reports. Latest Linux fixture covers a broad workflow. Final phase report/archive absent. |
| Retail lookup | Optional and limited | Public product JSON endpoint reader probes retailers and verifies PKR. A single public Diners listing returned one variant during the earlier test. Do not infer support for every retailer or listing. |
| Intel release and DMG | Pending | No native linked build, installed-app launch, signed distribution build or final DMG in this handover. |

## Open test gaps

Tests cover portable logic, database transactions, fixture-based WebKit, source wiring and staging safety. The browser fixture runs on Linux and is not WKWebView. Direct work remains for actual macOS 13.7.8 compilation, rendering, notifications, theme/accessibility, file pickers, backup/restore and Intel performance. There is no verified access to the user's original Mac stores or installed apps.

The requested cybersecurity-learning-management label did not map to a standalone source module in the inspected Features tree. Course scheduling and university records exist, but a separate cybersecurity curriculum or LMS should be treated as unimplemented until verified elsewhere in the original project.
