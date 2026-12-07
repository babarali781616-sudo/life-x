# Known issues and limitations

## Release blockers

- No linked app build or runtime test was possible on the Linux engineering host. SwiftUI, AppKit, Core Data, WebKit, UserNotifications, codesign and Xcode project integration need testing on the target Mac.
- The source package is a rehearsal engineering tree. Its staging identity and guarded paths intentionally do not establish the installed production app's identity, signing, entitlements, preferences, data compatibility or migration safety.
- No live user databases, application preferences or installed app bundles were read. Counts, schema versions and backup restore have not been checked against the owner's actual records.
- Phase 08 source is still in progress. The release archive and completion report are outstanding. A Linux browser fixture and portable database tests pass, but do not prove the native feature works.
- A final installer and distribution signature/notarization are not available.

## Existing documented gaps

Earlier `docs/PROJECT_STATUS.md` and `docs/DATA_MIGRATION.md` describe incomplete production migration, separate food/Lift expense records, missing cross-module data links, partial analytics/ranking, incomplete focus timer pause/resume and recovery, and unverified legacy UI parity. Check those reports against current source before changing status.

## Phase 08 specifics

- Retailer lookup is optional and has a short allowlist of public Shopify product endpoints. Stores may block or alter those endpoints. Manual observations remain available. Network pricing and stock can change after checking.
- Weather and notification authorization depend on native macOS services. The offline fixture tests fallbacks, not actual delivery or permission flow.
- Calendar classes are read from the current LIFE X timetable. Daily class/session state, schedule changes and routines require target-app integration checks.
- Budget heuristics treat absent price as unknown. Only user-confirmed spending becomes an expense. Planning priority remains a rule-based estimate.
- Browser fixture screenshots use synthetic temporary records and illustrations, never user data.
