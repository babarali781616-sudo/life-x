# STYLE X Phase 02

Open **LIFE X → STYLE X**. The workbench offers Profile, Body shape, Clothing fit, Tailor assistant and LOOKS X. The LOOKS X menu opens twelve screens. This package extends the Phase 01 Glass Studio rehearsal. Native build and visual acceptance on the 2017 Intel MacBook Pro are pending.

## What is included

| Area | What you can do |
| --- | --- |
| Body shape | Inspect five silhouettes and eight measurement guides. Record self-measured values in centimetres or inches, inspect history and select a manual correction. Chest, natural waist and full hip circumferences drive an offline clothing heuristic. The original Trapezoid entry remains provisional until enough data is entered. |
| Clothing fit | Compare nine shirt options, seven T-shirt options and ten trouser options. Select a seam, collar, sleeve, hem, rise, break or other fitting detail to see the relevant guide. The suggested cut uses body shape, clothing preferences, occasions and selected weather. Five seasonal settings cover hot summer, monsoon, mild or cold winter, and spring/autumn. Save a choice to clothing fit history. |
| Tailor assistant | Generate English and Urdu fitting instructions for eight garments. Enter finished-garment dimensions, compare like-for-like measurements with the personal profile, save a card, copy it, export text or print through the macOS print panel. Missing readings remain marked for fitting. |
| LOOKS X Dashboard | See personal priorities, selected styles, complexion, grooming habits, daily completion and milestones. Edit lifestyle, goals and budget preference, practise presentation habits, pause tracking, and manage backups. |
| Face Shape Analysis | Explore seven face shapes and their hair, beard, frame, collar and accessory suggestions. Optionally mark eight landmarks on a local front-facing image and describe jaw and chin shape. The result is a styling estimate. Accept it provisionally or use a manual correction. |
| Hairstyle Studio | Compare eleven cuts from front, side and back. Personalize the ordering using hairline, density, texture, length, maintenance, face shape and university lifestyle. Copy instructions for the barber or record a selection. |
| Beard Studio | Compare seven styles using natural growth patterns and preference. Inspect length, cheek line, neckline, sideburn blend and moustache trim. |
| Skin & Complexion | Reuse the Phase 01 complexion fields. Record tanning, hydration, oiliness, dryness, dark circles, exposure and sensitivities. See gentle AM/PM routines and seasonal adjustments. Manage owned products, costs and usage. |
| Eyewear Studio | Compare six silhouettes in four finishes. Diamond-face suggestions initially include soft rectangular and browline frames. Check bridge contact, width, lens depth, rim thickness and colour in daylight. |
| Physique & Posture | Record comfortable mobility or posture habits and sleep/recovery observations. Read existing LIFT X workouts, logged weights, recovery days and the LIFE X sleep check-in when available. The editable STYLE X goal stays independent of LIFT X preferences. |
| Hygiene & Grooming | Explore eleven care categories and illustrations. Choose a habit, add it to a daily, weekly or monthly checklist, or log it in the journal. |
| Fragrance Guide | Compare six settings across fresh, citrus, aquatic, woody, spicy and aromatic families. Save a preference, track an owned fragrance and record use. |
| Daily Routine | Add, rename, remove or reschedule morning, evening, weekly and monthly tasks. Weekly checks use Monday-based weeks. Link an available daily action to the original DISCIPLINE X task ID to share its check mark and schedule. Linked actions require an available Suite store. |
| Progress Journal | Save dated, categorized notes, milestones and optional front, side, back or detail photographs. Compare any two entries side by side using each history row’s Compare menu. Delete an entry together with its stored photo. |
| Personal Shopping List | Track planned or owned items in eight categories, priority, your PKR quote and budget, usage and replacement dates. Unknown prices stay blank and unpriced items are flagged in totals. |

The offline reference gallery uses the same vector shapes and library notes as the SwiftUI screens. Open [the interactive visual preview](STYLE_X_VISUAL_REFERENCES.html). It contains 300 reference variations, including garment inspection points. The preview illustrates the reference library. A running macOS application screenshot was unavailable.

## Local storage, export and recovery

The Phase 01 ZIP was checked against the working source before editing. A byte-identical copy is included at <code>checkpoint/LIFE-X-before-Phase-02.zip</code>. SHA-256 is <code>ee0742dd6c8d300df54c53587450493ad8429c25d2a50a29649ab06deb0b094b</code>.

The Phase 01 profile JSON gains two optional fields for the measurement history and automatic/manual body-shape preference. Older records load directly. Measurement snapshots are committed with the profile under its existing revision check and lock. The times are capture times. Across-back shoulder width is kept separate from girths. Empty measurements and unassessed skin tone and undertone stay empty. Profile saves retain the 256 KiB file limit and the history supports up to 500 snapshots. Export and trim older entries if the limit is reached.

A new local <code>LooksX.sqlite</code> in the verified rehearsal working folder holds notebook records and bounded JPEG blobs in separate tables. It uses an application identifier and schema version 1. Changes, revision checks and photograph inserts/deletions share a transaction. Codecs, guides and graphics run locally. Imported journal images are downsampled to at most 1080 pixels on the long edge and re-encoded without source EXIF or GPS metadata. The face assessment uses an in-memory copy. There is no external AI adapter or image upload path.

Use **Profile → Profile backups** for measurements and **LOOKS X Dashboard → Private data → Export LOOKS X** for routines, saved tailor cards, notes, inventory and photos. Keep both exports to recover the complete STYLE X workspace. The notebook export contains personal photos and is unencrypted. Restore replaces the selected notebook in a transaction after confirmation. Erase controls are scoped separately to the profile and notebook. Exports and original images stay under the owner’s control. A DISCIPLINE X linked task retains its original owner and backup.

There are no migrations to the existing ClassPilot or Suite schemas. The only deliberate write to the Suite database from this feature is an explicit change to an existing linked task’s check mark. To revert the source, first export both STYLE X stores, then unpack the Phase 01 checkpoint in a separate folder. Keep Phase 02 profile backups because a subsequent save using the older Phase 01 editor can omit the new optional fields.

## Verification

| Check | Observed result |
| --- | --- |
| Before editing | Phase 01 source matched its delivered archive. All 41 original project Swift tests passed. |
| Updated portable Swift tests | 51 passed, including 10 new Phase 02 tests. Coverage includes all five body classes and seven face estimates, missing measurements, unit conversion, manual override, bilingual garment cards, local recommendation rules, illustration paths, calendar cadence, pause, old profile decoding, history, stale writes, backup, restore and deletion. |
| Recovered Suite/ClassPilot portable tests | 25 passed. |
| Existing database staging tests | 7 passed with synthetic databases. |
| DISCIPLINE X and LIFT X persistence | The actual Suite SQLite implementation stored a linked completion once across repeated writes. Clearing it in Suite cleared the shared result. Off-day updates were rejected. A fresh connection read the persisted workout and weight. |
| Fresh-process restart | One process recorded a routine and a synthetic JPEG in a real staged notebook and exited. A second recovered the check mark and identical image bytes. Existing source/staging databases, manifests, markers and backups retained their original hashes. |
| Build wiring and syntax | All 52 application Swift files resolve in the Xcode target and shell build, including all 20 STYLE X files. The Xcode project and Info.plist parsed. Application Swift syntax passed parsing for x86_64 macOS 13. |
| Browser preview | Both comparison panels, all nine gallery categories and their item/detail selectors ran in Chromium. Tested light and dark layouts down to 390 pixels. No external requests or browser runtime errors were observed. |
| Apple build and hardware | The supplied rehearsal build script exited at its macOS host check on Linux. Native Apple-framework compilation, application relaunch, actual notification delivery, printing, ImageIO privacy verification, accessibility interaction, frame timing and memory use on Intel Iris Plus 640 are unverified. The browser preview and process checks do not establish those results. |

The XCTest and Python suites total **83 passing tests**. The process, integration and preview checks ran separately. All tests used fixtures.

## Running the source

From the extracted <code>LifeX-Engineering</code> folder on the Intel Mac, use the existing build command.

<pre>bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command</pre>

Use the verified rehearsal working folder and launch procedure in [the existing build and recovery guide](INSTALL_AND_ROLLBACK.md). The Swift package tests can be run with <code>swift test</code> in the engineering folder. Use the same stage for relaunch tests. The application requires no online service for these features.

Enable notifications from Daily Routine if desired and grant macOS notification permission. Its daily time also applies to the next ten dated replacement reminders. Pausing tracking cancels LOOKS X reminders. Select a real DISCIPLINE X task to link a checklist action. For native acceptance, exercise every workbench screen on the target Mac, print a bilingual card, import and inspect a synthetic photo, check theme contrast and Reduce Motion, and measure scrolling with a representative journal. No installer is included.

## File inventory

Paths in the table marked “native” begin at <code>NativeRehearsal/ClassPilotPro/</code>.

| Files | Changes |
| --- | --- |
| Native <code>App/ClassPilotApp.swift</code>, <code>ClassPilotPro.xcodeproj/project.pbxproj</code> | Workbench route and Xcode source membership |
| Native <code>Features/StyleX/StyleDashboard.swift</code>, <code>StyleProfileEditor.swift</code> in the same folder | Existing profile shared across new screens, computed shape and backup/restore handling |
| Native <code>Features/StyleX/Core/StyleProfile.swift</code>, <code>StyleProfileFile.swift</code> | Backward-compatible optional data, atomic history and profile erasure |
| New native core files <code>Proportions.swift</code>, <code>FitLibrary.swift</code>, <code>LooksLibrary.swift</code>, <code>LooksRecords.swift</code>, <code>LooksStore.swift</code>, <code>StyleIllustrations.swift</code> | Rules, bilingual content, routines, SQLite transactions and vector references |
| New native STYLE X files <code>StyleWorkbench.swift</code>, <code>FitStudios.swift</code>, <code>AppearanceStudios.swift</code>, <code>CareStudios.swift</code>, <code>RoutineStudio.swift</code>, <code>ProgressShopping.swift</code>, <code>LooksOverview.swift</code>, <code>LooksSession.swift</code>, <code>ReferencePlate.swift</code>, <code>SuiteStyleLinks.swift</code> | Navigation, all screens, private media, notifications, drawing, printing and Suite integration |
| <code>Package.swift</code>, <code>Tests/StyleXCoreTests/PhaseTwoTests.swift</code> | SQLite module wiring and regression tests |
| <code>README.md</code>, <code>docs/STYLE_X_PHASE_02.md</code>, <code>docs/STYLE_X_VISUAL_REFERENCES.html</code> | Phase entry point, completion report and offline visual preview |
| <code>checkpoint/LIFE-X-before-Phase-02.zip</code> | Exact pre-change source checkpoint |
