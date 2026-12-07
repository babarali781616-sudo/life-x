# Architecture

## Application structure

The engineering tree starts from recovered ClassPilot Pro SwiftUI source. The principal target is `NativeRehearsal/ClassPilotPro/ClassPilotPro.xcodeproj`, with a macOS 13 deployment target and Swift 5 language mode. It combines the ClassPilot app with adapted Discipline X and Lift X source modules. `Build-Rehearsal.command` compiles a separate staged rehearsal app for x86_64.

- `App`, `DesignSystem`, `Models`, `Persistence`, `Services` contain the shell, appearance components, records, persistence and import/export services.
- `Features/Overview`, `Attendance`, `Creatine`, `Food`, `Analytics`, `Settings` supply command center and LIFE X modules.
- `Features/Suite` contains the adapted Discipline X and Lift X screens and domain model.
- `Features/StyleX` has profile, LOOKS X, Colour Intelligence, wardrobe, stylist, Fashion Radar and lifestyle planner implementations. `Features/StyleX/Core` contains local domain and persistence rules.
- `ColourStudio` hosts the offline WebKit UI, content security policy, CSS, JS view engines and local workflows.
- `Tests`, root `Tests/StyleXCoreTests`, `BaselineTests` and `tools/test_*.py` cover domain, SQLite, staging and offline browser fixtures.

`ColourWorkspace.swift` embeds a non-persistent WKWebView that loads bundled files. Its message bridge sends supported operations to Swift, which validates and persists records locally. The stylesheet and local scripts do not need network access for ordinary planning. Optional network actions are mediated by native Swift.

## Persistence and state

ClassPilot Pro uses Core Data source models and the original SQLite LocalRecord design. The adapted Suite uses its own SQLite file and JSON Codable records. LOOKS X uses a transactional SQLite store with encoded local records and photo tables. Phase 08 adds an optional LifestyleBook on the LOOKS X data model; absent optional records decode as absent, and the app initializes its planner lazily.

STYLE X also reads profile/preferences from the existing profile session and reads wardrobe, LOOKS routines and class timetable through current native stores. It stores currency as integer paisa. Purchase, expense and garment insertion are transactional. Calendar class periods are read-only projections. Existing backup/restore mechanisms are reused for the LOOKS X notebook.

See `DATABASE.md` and source `Persistence`, `Features/StyleX/Core`.

## UI and visual system

SwiftUI provides native navigation, settings, glass materials and accessibility environment values. The web studio uses a restrictive CSP, local CSS and module scripts, responsive grid and existing LIFE X color tokens. The bridge obtains native appearance, glass intensity, reduced transparency and Reduce Motion state. StyleX workspaces include light/dark themes and reduced-motion styles. Photo previews are local and bounded.

Keep the existing visual language. Do not add package dependencies or APIs requiring later macOS than the declared deployment without a compatibility fallback. Use x86_64 for the requested Intel Mac.

## Source entry points

- `App/ClassPilotApp.swift`, `App/WorkspaceView.swift`: app entry and navigation
- `Persistence/`: Core Data and storage
- `Features/Suite/Models.swift`, `Store.swift`: adapted Suite records and store
- `Features/StyleX/StyleWorkbench.swift`: STYLE X navigation
- `Features/StyleX/ColourWorkspace.swift`: WKWebView and native bridge
- `Features/StyleX/ColourRecords.swift`: view-state projection
- `Features/StyleX/LooksSession.swift`, `Core/LooksStore.swift`: LOOKS X session, SQLite transactions and backups
- `Core/LifestyleBook.swift`, `Core/RetailReader.swift`: Phase 08 local data and bounded optional retailer reader
- `ColourStudio/shopping.html`, `shoppingViews.js`, `lifestyleEngine.js`, `lifestyleCalendar.js`: Phase 08 UI and rules

This describes source intent. A linked Apple-framework build and running target-Mac app remain unverified.
