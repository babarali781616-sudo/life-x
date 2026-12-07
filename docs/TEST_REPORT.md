# Test report — 2026-11-26

**62 executed tests passed, 0 failures.** Environment Linux x86_64, Swift 6.2.1 (Swift 5 language mode), Python sqlite3. The 62 count comprises 30 new Swift XCTest, 25 recovered baseline Swift XCTest, and 7 Python unittest. The Swift Testing footer may display 0 tests for a separate runner; XCTest counts above are actual executed tests. No macOS SDK or installed original apps available.

| Test IDs / suite | Executed | Result |
|---|---:|---|
| PolicyTests | 19 | PASS: attendance exact thresholds, empty, unreachable, excused; ranking thresholds, normalization, coverage, capping, duplicates, aggregation; dates, leap year, streak, money |
| TimetableTests | 6 | PASS: exact weekday/weekend and weekly allocation, full-day coverage, gaps/overlaps, free-period reallocation and class-overlap rejection |
| JournalTests | 5 | PASS: add/edit/delete and reopen, dates/limits, term history, distinct overrides, corrupt store non-reset |
| Legacy ClassPilot portable tests | 19 | PASS: attendance, food precision, creatine identity, backup import formats and validation |
| Legacy BabarSuite portable tests | 6 | PASS: plan fixtures, shared SQLite persistence and rollback, nutrition snapshots, XP deduplication, workout volume |
| Python staging tests | 7 | PASS: database snapshot/restore fixture, original checksum preservation, repeated destination, corrupt store, unknown profile/schema, confirmation, duplicate source |

Original legacy source tests harness: Linux system-library SQLite3 module map; ClassPilot models compiled in separate module with @testable import. One Core Data persistent-store test omitted due unavailable framework. No original source behavior modified in baseline harness.

Static checks: Swift frontend parse of integrated native sources passed; Swift type check of portable subset of integrated source passed; Bash syntax of rehearsal build and discovery scripts passed. These checks are not equivalent to SwiftUI or Core Data compilation. Recovered archive integrity verified with unzip and SHA-256. See raw logs in this folder.

## Not executed / blockers
- Native Xcode build, Info.plist and signed executable architecture inspection, launch, all actual UI interaction/accessibility/theme/small window tests, notification delivery and denied permission.
- Original ClassPilot Core Data native persistent store test; real backups and native migration rehearsal; full mapping/idempotent import, low disk, interruption, permission, actual rollback; installation identity and real original store access.
- Final policy wiring, profile-specific journal, meal linking, score snapshots/XP corrections, full timers, analytics, performance benchmarks (launch <2s/log <200ms targets unmeasured).

Release decision: BLOCKED. No production bundle or installer produced.
