# LIFE X — project status / release gates

Date: 2026-11-26. Specification v4. Engineering build only, no production approval.

## Verified inventory
Environment: Linux x86_64; Swift 6.2.1, Swift 5 language mode; no Apple SDK, sw_vers, xcodebuild or local installed Mac apps. Original archives recovered from Library, extracted separately and checksummed (see SOURCE_ARCHIVE_VERIFICATION.txt). Exact installed versions, entitlements, sandbox state, live stores and runtime access have not been verified. Source settings: ClassPilotPro scheme, identifier `local.classpilot.pro`, 1.0, macOS 12 deployment target, manual ad-hoc signing; BabarSuite `DisciplineX` and `LiftX` schemes, `com.babar.disciplinex` and `com.babar.liftx`, 1.0, macOS 13, manual ad-hoc signing, sandbox disabled in project. These are source facts, not installed-app facts.

| Milestone | Status |
|---|---|
| A discovery | Source inventory complete for recovered archives; target inventory, baseline native build, real backup blocked. |
| B migration | Database-only staging and digest verification implemented and tested on synthetic schemas. Full backup, native model validation, actual counts, merge mapping and production migration remain blocked. |
| C native shell | Original ClassPilot views retained; recovered Discipline and Lift views adapted into existing project with stage-only storage and identity; syntax and portable model checks pass; native type check/build/launch unexecuted. |
| D timetable | Full v4 default timeline and overlap/reallocation domain implemented/tested; SwiftUI day display and manual sleep/self-study check-in source written. Template editor, historical versioning, week timeline, timer pause/resume, proof, reschedule and actual overlap checks incomplete. |
| E THM | Date-only subscription calculation, term history, manual study CRUD, days and longest streak, journal persistence implemented/tested at domain level. SwiftUI source written; reminders, exact timestamp mode, study calendar and renewal/cancel status incomplete. |
| F ranking | Nine-category normalized engine, boundaries, coverage, aggregate tests pass. UI uses only five connected measurements as a labelled provisional preview. Full eligibility, historical policy snapshots, XP ledger, links, complete analytics, notifications, accessibility and design polish incomplete. |
| G QA/release | 62 executed tests pass (30 new Swift, 25 portable legacy Swift, 7 Python staging); no native build, UI tests, target benchmarks or real-store rehearsal. Release blocked. |

## Other important gaps
Original food expense and Lift nutrition records are kept separate to avoid unverified deduplication; one-source-of-truth meal links are not implemented. Legacy routine history and XP remain visible as legacy features, not overall score. New timetable does not rewrite legacy routines; no historical completions fabricated. Original diet presets remain in archived source, but new Lift entry no longer auto-fills portions. Existing app data values have not been read. Rehearsal preserves original source-level functionality where possible but cannot claim full functional parity. Legacy focus timer changed to require manual confirmation at finish, but pause/resume and complete recovery behavior are not finished. Only a fixed Asia/Karachi time zone in new journal UI; adjustable zone and profile-specific journal not implemented. The original app icon remains temporarily; original LIFE X icon, complete light theme and all accessibility interactions are not verified. Native Xcode project changes and build script are not validated by Xcode here.

No production installer is provided. Production identity must be reconciled to the installed ClassPilot identifier, signing, storage access, preferences, and entitlements after rehearsal. No user approval sought until gates pass.
