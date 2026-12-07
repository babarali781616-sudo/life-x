# Data migration report — NOT APPROVED

## Recovered schemas and data boundaries
| App | Source-level identity | Storage from source | Entities / payload |
|---|---|---|---|
| ClassPilot Pro | local.classpilot.pro | ~/Library/Application Support/ClassPilot Pro/ClassPilot.sqlite | Core Data `LocalRecord` rows: course (nested sessions, periods), meal, profile, intake, skip, settings; keys and order stable |
| Discipline X | com.babar.disciplinex | ~/Library/Application Support/BabarSuite/BabarSuite.sqlite | SQLite state row id=1, JSON AppData v1: tasks, checks, foods, foodLogs, workouts, sets, weights, focus, restDays, preferences |
| Lift X | com.babar.liftx | Same BabarSuite.sqlite | Same shared state; must not import twice |

ClassPilot creatine uses stable IDs for Baber and Ali Hassan, integer mg, integer paisa for food, local date strings and record IDs. BabarSuite uses ISO local dates, UUID/string identities, kg and grams, food snapshots; don't infer cross-store identity from name/date. Both have distinct preferences. Source archives checksummed and unzip-tested, but are not backups of actual installed bundles or stores. Unknown installed modifications remain unverified.

## Implemented staging procedure
`stage_databases.py` requires two explicit existing paths, a new destination, and confirmation the apps are closed. On macOS it checks database/WAL/SHM paths with lsof before and after staging. SQLite backup API reads source in read-only mode with a read transaction; backup copy and independent rehearsal working copy are inspected for integrity, foreign key check, expected schema, exact logical table digests, selected entity counts and aggregate totals. Unknown profile or schema blocks staging. Temporary staging removed on ordinary exceptions. Existing destination is rejected; duplicate source path rejected. A private manifest records source paths, SHA-256, logical digests, counts, UTC timestamp and `productionApproved:false`. Original database records never deliberately written by staging. SQLite read-only WAL access may require/create shared-memory support files; close apps first and inspect on target. This helper is database-only and does not back up source apps, preferences, external attachments or metadata outside SQLite. Full backup remains mandatory before production.

| Metric | Actual source | Actual backup | Actual staged destination |
|---|---|---|---|
| Course/session counts | Not accessible | Not run | Not run |
| Meals and exact paisa totals | Not accessible | Not run | Not run |
| Creatine mg per profile | Not accessible | Not run | Not run |
| Discipline checks/focus | Not accessible | Not run | Not run |
| Workouts, exercises, sets, weight history | Not accessible | Not run | Not run |

Synthetic tests: 7 passed; source SHA unchanged, rehearsal copy mutation isolated, corrupt second store rejected, unknown profile/schema rejected, confirmation required, duplicate path rejected, repeated output rejected. Synthetic Core Data-shaped tables do not prove Apple model compatibility. Baseline Swift suite SQLite tests passed, including transactions/rollback. Full schema-specific native validation and real count comparisons not run. No production data was copied, merged, changed or verified. No actual migration receipt exists.

## Remaining migration gate
On actual Mac: inspect installed apps and project differences; close all originals, verify stores not in use; private timestamped full backup including app bundles, signing metadata, preferences and relevant external files; check checksums and restore to a fresh isolated directory; read via exact original/native model APIs; compare IDs, relationships, counts and totals; implement source-provenance mapping and validated links rather than guessing; verify idempotence, interruption, low disk, permissions, restore/rollback and old-app divergence. Do not replace originals until all tests pass and product owner approves. Do not use the rehearsal branch as production data entry.
