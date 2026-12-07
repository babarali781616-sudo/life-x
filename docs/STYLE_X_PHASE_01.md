# STYLE X Phase 01 development report

This update integrates STYLE X into the native SwiftUI app in LIFE X Glass Studio Edition. Open **STYLE X → Edit profile** in the LIFE X sidebar. The source targets Intel macOS 13. Native build and visual acceptance on Ventura 13.7.8 are pending.

## What you can edit

The dashboard opens with Babar Ali’s profile. It shows Trapezoid body shape, Tanned complexion, Diamond face shape marked for reassessment, and his location and occupation. It also shows age 20, male, approximate height 5′ 7″ (170.18 cm), weight 60 kg and goal weight 65 kg.

The editor groups identity, appearance, optional measurements and preferences. Shoulders, chest, waist, hips, neck, upper arms, torso and leg length use centimetres. Styles and occasions support multiple selections. The clothing budget is a selectable PKR range per item. An empty skin tone or undertone displays as “Not yet determined.” Save applies the draft and Cancel discards it.

Completion starts at **11 of 16 fields (69%)**. The five open fields are natural skin tone, undertone, preferred styles, occasions and budget. Optional measurements do not affect the percentage. Season uses the local calendar month and the profile’s hemisphere. Punjab defaults to Northern. Someone who moves can change the hemisphere alongside their location.

The appearance control in the dashboard offers System, Light and Dark for STYLE X and the shared LIFE X glass intensity slider. The existing Glass Studio controls supply material quality, edge, radius and spring strength. The dashboard reflows its cards by available width. Buttons use the existing bounded press motion and respect Reduce Motion. The module adds no timer, network dependency or AI service.

## Integration and recovery

The uploaded app is a development rehearsal with a navigation enum, shared workspace model, independent ClassPilot Core Data and BabarSuite SQLite stores, and a LIFE X journal. STYLE X uses the same sidebar, editor-sheet dispatch, typography controls and glass surfaces. Profile calculations and file handling are independent of SwiftUI.

**Database schema changes: none.** On an older stage, opening STYLE X displays the seed in memory. The first save creates version 1 of `StyleXProfile.json` under the existing verified `LIFEX_STAGE_DIR`. Further changes use locked, revision-checked atomic file replacement. A stale editor, invalid profile, unreadable file or unsupported version raises an error. A changed saved profile’s previous revision is kept in `StyleXProfile.previous.json` before the replacement commits. The adjacent `.stylex.lock` coordinates writers.

Use **STYLE X → Profile backups → Export profile backup** for an independent JSON copy. **Restore profile backup** opens the selected copy in the editor for review. **Restore profile** applies it. For a corrupt current profile, quit the rehearsal, move the damaged JSON aside, and place a copy of a verified export or the previous revision at `working/StyleXProfile.json`. Preserve the damaged file for inspection. Profile backups contain personal data in plain text.

Existing ClassPilot and Suite backup formats and the database-only staging helper retain their original scope. Export the STYLE X profile separately or include its JSON files in a full rehearsal-folder backup. The only new appearance preference is `lifex.stylex.appearance` in the rehearsal’s defaults. Adjusting glass intensity deliberately changes the same shared value as Glass Studio.

**Source checkpoint.** The package includes the exact pre-edit upload in `checkpoint/LIFE-X-before-STYLE-X.zip`. Its verified SHA-256 is `9c0d8b5e48fecefcb0d843b037437f82fa47f0b4c21f6a38516d10e8ef5753a8`. To roll the source back, extract that ZIP to a separate folder and open its project. Export any edited STYLE X profile first if you want to keep a separate copy. The checkpoint contains source, not records from your Mac.

## Verification results

| Check | Result |
| --- | --- |
| Portable Swift build and XCTest on x86-64 Linux, Swift 6.0.3 in Swift 5 language mode | 41 passed, including 11 new STYLE X tests and all 30 LIFE X tests |
| Recovered ClassPilot and BabarSuite portable tests | 25 passed |
| Existing Python database-staging tests | 7 passed on synthetic stores |
| Process restart | A writer process saved an edited name, style and shoulder measurement, exited, and a fresh reader process recovered the exact values |
| Concurrent first save | Eight real processes attempted creation. One saved, seven reported a conflict, and the resulting profile decoded |
| Integration with the existing staging path | Two processes used the app’s real StagePaths resolver and profile store. All original and staged database files, staging backups and manifest kept identical SHA-256 hashes |
| Xcode and shell build inputs | All 36 application Swift files matched the two build routes. The project and Info.plist parsed. All app Swift sources passed syntax parsing for the Intel macOS 13 target |
| Native application build | The existing build script exited at its “macOS required” check on this Linux host. Apple-framework type checking, linking, signing and application launch are unverified |
| Native UI and performance | Sidebar navigation, editing controls, macOS app relaunch, theme contrast, Reduce Motion, actual memory use and frame timing still require the Mac. No runtime screenshots were captured |

The 73 automated tests include seed values, editing and clearing measurements, preferences, completion, season boundaries, validation, backup round trips, stale revisions, unsupported data, linked files, write failures and isolation from existing data. The process checks above ran separately. Production personal data was never used in testing.

## Build and preview on the Mac

Extract the ZIP into a new folder. Open `NativeRehearsal/ClassPilotPro/ClassPilotPro.xcodeproj` in Xcode, or run the existing native build command from the extracted `LifeX-Engineering` directory.

```bash
bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command
```

The existing launcher procedure and staging instructions are in `docs/INSTALL_AND_ROLLBACK.md`. Use the **same verified working folder** when relaunching to check persistence. The build command creates a development app in the extracted project and prints its path. A production install or DMG is outside this phase.

For the included SwiftUI previews, select `Features/StyleX/StyleDashboard.swift` in the Xcode project and open the Canvas using the Debug configuration. The light and dark previews use the real dashboard layout with the seed profile. They do not open any databases. These previews have not been rendered on this host.

On the target Mac, open STYLE X, edit a preference and a measurement, save, quit and reopen. Check a cancelled edit, both themes, Reduce Motion, scrolling and the glass slider. Export the test profile, change it and restore the export. Open the existing modules using staged copies to verify their UI on Ventura.

## Files changed

Paths below are relative to `LifeX-Engineering`. Native paths are relative to `NativeRehearsal/ClassPilotPro/`.

| Changed or added file | Purpose |
| --- | --- |
| Native `App/ClassPilotApp.swift` | Shared profile session, dashboard route, editor routing, responsive shell and theme selection |
| Native `App/WorkspaceModel.swift` | Sidebar entry, icon and editor state |
| Native `DesignSystem/Controls.swift` | Light counterparts for the existing dark palette and theme support for editor sheets |
| Native `Features/Settings/SettingsView.swift` | Clarifies which backup action covers STYLE X |
| Native `ClassPilotPro.xcodeproj/project.pbxproj` | Includes the four module files in the application target and enables Debug previews |
| Native `Features/StyleX/Core/StyleProfile.swift` | Profile, editing draft, validation, completion and season |
| Native `Features/StyleX/Core/StyleProfileFile.swift` | Versioned persistence, export format, revision checks and recovery |
| Native `Features/StyleX/StyleDashboard.swift` | Dashboard, session, appearance, backups and Xcode previews |
| Native `Features/StyleX/StyleProfileEditor.swift` | Editable four-section profile |
| `Package.swift` | Builds the actual native module’s portable core in the test package |
| `Tests/StyleXCoreTests/StyleProfileTests.swift` | Phase 01 regression tests |
| `README.md` and `docs/STYLE_X_PHASE_01.md` | Entry point and completion report |
| `checkpoint/LIFE-X-before-STYLE-X.zip` | Verified pre-edit source archive |
