# ClassPilot Pro

A private macOS workspace for university attendance, meal expenses in PKR, and separate creatine histories for **Baber** and **Ali Hassan**. Built with SwiftUI, AppKit and a local Core Data SQLite store.

## Apne Mac par chalayein

1. Updated ZIP extract karein aur **ClassPilotPro** folder ke andar **Install ClassPilot.command** par double-click karein.
2. Agar Apple ka Command Line Tools popup aaye, **Install** dabayein. Tools install ho jaane par isi file ko dobara kholein.
3. Installer app build karke **~/Applications/ClassPilot Pro.app** mein rakhta hai aur kholta hai. Agli dafa Spotlight mein **ClassPilot Pro** likh kar kholein. Aap ke records Mac ke Application Support folder mein save hote hain.

The installer checks the available Apple Swift compiler and macOS SDK. It can use the standalone [Apple Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) or the tools inside Xcode. To work on the project in Xcode, open **ClassPilotPro.xcodeproj**, select **My Mac**, then press **⌘R** to run or **⌘U** to test.

## Compatibility

The deployment target is **macOS 12.0**. The Release helper builds for the host CPU, including x86_64 on the 2017 Intel MacBook Pro. The project uses Xcode 13-format project files, Swift 5 language mode and the macOS 12 API baseline. Full Xcode 14.2 is the reference toolchain. There are no packages to resolve.

| Mac’s operating system | Toolchain to use |
| --- | --- |
| Monterey 12.5–12.x | Xcode 14.2 |
| Ventura 13.x | Xcode 14.3.1 |
| Monterey 12.0–12.4 | Update Monterey to at least 12.5 to use the documented Xcode 14.2 build route. The app’s runtime target remains 12.0. |

Apple publishes the host requirements in the [Xcode 14.2 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-14_2-release-notes) and [Xcode 14.3.1 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-14_3_1-release-notes). Older tools are available in [Apple Developer Downloads](https://developer.apple.com/download/all/).

## Terminal build and tests

Open Terminal in the extracted ClassPilotPro folder. These commands show the Mac’s actual tools.

~~~bash
sw_vers
xcodebuild -version
xcodebuild -showsdks
xcrun swiftc --version
~~~

If xcodebuild reports that the active developer directory is CommandLineTools, set the path for this Terminal session. Adjust it if you gave Xcode a different name.

~~~bash
export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
~~~

To open the project or run the developer Release helper from Terminal, use either command. With full Xcode selected, Build-and-Run.command opens the release build in the build folder. If xcodebuild is unavailable, it runs the user installer.

~~~bash
open ClassPilotPro.xcodeproj
~~~

~~~bash
bash Build-and-Run.command
~~~

To run the unit tests and build explicitly, use the shared scheme.

~~~bash
xcodebuild -project ClassPilotPro.xcodeproj -scheme ClassPilotPro \
  -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath "$PWD/build" test

xcodebuild -project ClassPilotPro.xcodeproj -scheme ClassPilotPro \
  -configuration Release -destination 'platform=macOS' \
  -derivedDataPath "$PWD/build" ARCHS="$(uname -m)" ONLY_ACTIVE_ARCH=YES build

open "$PWD/build/Build/Products/Release/ClassPilot Pro.app"
~~~

The test bundle uses the same Swift model, migration and persistence source files as the app. It uses temporary databases. The release bundle uses local ad hoc signing.

## Using the workspace

| Screen | Actions |
| --- | --- |
| Overview | See today’s timetable when weekly periods are configured, course health, recorded food spend this month and a separate intake card for each person. |
| Class Attendance | Add, edit, archive or delete courses. Each course supports a target, optional semester total, multiple weekly periods and multiple sessions on one date. Log Present or Missed in one click. Open Details to change session dates, notes or status. |
| Food Tracker | Choose a meal, Eaten or Skipped, source, price and optional vendor, time, description and note. A second main meal on one date needs confirmation. Snacks and Other can repeat. A last-used source price is applied only when selected. |
| Creatine Tracker | Choose a person, log individual doses or explicitly mark a day skipped. Use the calendar or daily history to inspect and edit records. Review period totals, averages, streaks and 7/30-day bars. |
| Analytics | View separate attendance, food and person-specific intake reports. Food’s monthly chart covers six calendar months through the selected end date. |
| Settings | Change the default attendance target, PKR display and either person’s optional gram goal. Export, preview and import JSON, open safety backups, or clear a selected module or profile. |

**⌘N** opens the current section’s entry form. **⌘,** opens Settings. In an editor, **Return** saves and **Esc** cancels. Buttons, fields, calendar cells and menus support keyboard navigation through the Mac’s keyboard navigation setting. The app respects Reduce Motion.

## Records and calculations

- **Attendance.** Percentage targets use integer hundredths of one percent. The current percentage uses all held sessions. The safe-miss count assumes the next sessions are missed consecutively. The semester allowance assumes the planned total is held. These are separate figures. No held sessions displays “--”. An absent or outdated planned total suppresses the semester forecast. A missed class makes a 100% target unreachable. A 0% target has no minimum attendance requirement.
- **Meals.** Prices use integer paisa. Every eaten meal has a Mess or Outside source, including a free meal. Skipped meals have zero cost and Not Applicable as their source. Averages divide by eaten meals and round to the nearest paisa. Source-specific filters exclude skipped meals. Weekly totals start on Monday. The ledger records amounts entered per meal. Prepaid settlements are outside its scope.
- **Creatine.** Doses and optional goals use integer milligrams and display in grams to three decimal places. New profiles have no goal. A large numeric entry prompts a unit check. The logger makes no dosing recommendations. Multiple doses on one date count as one Taken day. Replacing doses with a Skipped marker lists the affected person, day and number of doses for confirmation.
- **Calendar.** Saved dates are local Gregorian day keys in YYYY-MM-DD format. Optional clock times use local 24-hour HH:mm. Traveling to another time zone preserves stored dates. Day arithmetic uses calendar keys and inclusive ranges. Reports end no later than today. An unrecorded today leaves a streak through yesterday visible. An explicitly skipped today yields zero. An unrecorded past day breaks the streak.
- **Storage.** The database is at **~/Library/Application Support/ClassPilot Pro/ClassPilot.sqlite**. Leave SQLite sidecar files with it. A programmatic Core Data model keeps distinct, keyed rows for courses, meals, profiles, intakes, skipped markers and preferences. A course owns its ordered sessions and periods. Only changed rows are written. Edits publish after a successful transaction. A local writer lock prevents two processes from changing the same database at once.

## Import and recovery

Export the old browser app’s JSON using its Backup feature. Choose **Settings → Import JSON** in the Mac app.

| Format | Import behavior |
| --- | --- |
| ClassPilot v1 | Loads courses and sessions. Merge preserves current meal and creatine records. |
| ClassPilot v2 | Preserves course, session and meal IDs, including older non-UUID strings. Eaten legacy meals map to Mess. Skipped meals map to Not Applicable. |
| Native v3 | Loads attendance and food, including Mess or Outside and recorded prices. Recognizes integer paisa fields or a decimal rupee amount. Adds the two empty profiles when replacing the workspace. |
| Native v4 | Exports a flat JSON object with app, version, exportedAt, settings, courses, meals, profiles, intakes and skips. It includes notes, optional times, prices, dose amounts, goals and UUID relationships. |

**Merge** updates matching IDs and keeps other local records. Matching courses retain local sessions absent from the backup. A duplicate ID, invalid date, unknown person or a conflict between Taken and Skipped stops the import. The two profile UUIDs are stable across installations.

**Replace all** displays current and incoming counts, then requests separate confirmation. Restoring a legacy file this way clears the existing creatine histories and goals. Before any import or clear, the app writes a full JSON copy to **~/Library/Application Support/ClassPilot Pro/Safety Backups/**. To undo an import, choose the previous backup and select Replace all. Opening a backup preview alone does not change stored data.

## Verification and handoff

The preparation host was x86_64 Linux. sw_vers, xcodebuild and swiftc were unavailable. The Mac’s installed OS and Xcode could not be detected here. The package contains source and a shared Xcode scheme. A compiled app, native UI run, XCTest result and performance measurement on the Intel Mac are pending.

The revised installer passed six simulated control-flow checks on Linux, including the missing-tools prompt and cleanup on build failure. The Swift executable and macOS launch still require a native Mac build.

The package check resolved all 92 project objects, verified both targets’ source membership and the shared test scheme, decoded the three embedded legacy JSON fixtures, and checked all 10 icon sizes. A separate exact-rational calculation matched 89,667 attendance and semester-plan cases. These checks ran on Linux.

The suite contains **20 XCTest methods** across three files. Coverage includes attendance boundaries and impossible forecasts, zero-cost food and duplicate-serving rules, both independent profiles on November 23–24, 2026, skip conflicts, streaks, backfilled local dates, precise decimal input, all backup versions, repeated merge, and SQLite store reopen and rejected writes. Use ⌘U to get the native results.

## Project tree

~~~text
ClassPilotPro/
  ClassPilotPro.xcodeproj/
    project.pbxproj
    xcshareddata/xcschemes/ClassPilotPro.xcscheme
  Install ClassPilot.command
  InstallSupport/Info.plist
  InstallSupport/AppIcon.icns
  Build-and-Run.command
  README.md
  App/
    ClassPilotApp.swift
    WorkspaceModel.swift
  DesignSystem/
    Controls.swift
    DesktopInputs.swift
  Models/
    CalendarDay.swift
    Records.swift
    Reports.swift
    Validation.swift
  Persistence/
    LocalStore.swift
  Services/ImportExport/
    Backup.swift
  Features/
    Overview/OverviewView.swift
    Attendance/AttendanceView.swift
    Attendance/CourseForm.swift
    Food/FoodView.swift
    Food/MealForm.swift
    Creatine/CreatineView.swift
    Creatine/IntakeForm.swift
    Analytics/AnalyticsView.swift
    Settings/SettingsView.swift
    Settings/ImportView.swift
  Assets.xcassets/
    Contents.json
    AppIcon.appiconset/   (manifest and 10 macOS PNG renditions)
  Tests/
    AttendanceFoodTests.swift
    CreatineTests.swift
    BackupStoreTests.swift
~~~
