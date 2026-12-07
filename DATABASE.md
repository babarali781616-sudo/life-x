# Database and storage

## Stores found in source

Source configuration and historical documentation identify these original locations. The owner’s actual Mac inventory and live files have not been inspected.

| Application | Source-described storage | Source structure |
|---|---|---|
| ClassPilot Pro | `~/Library/Application Support/ClassPilot Pro/ClassPilot.sqlite` | Core Data `LocalRecord` rows, with key, kind, order and binary JSON payload. |
| Discipline X / Lift X | `~/Library/Application Support/BabarSuite/BabarSuite.sqlite` | Suite SQLite database storing Codable records for routines, checks, food, workouts, weight, focus and preferences. |
| LOOKS X / STYLE X | Determined by `LooksStore` and `StyleProfileFile` | Transactional SQLite notebook and separate profile storage. LOOKS X photo records use local photo/media tables. STYLE X profile backup and LOOKS notebook backup have separate paths. |
| Phase rehearsal | Explicit `LIFEX_STAGE_DIR` | Isolated copied stores and staging metadata. Stage path must have the generated marker and non-production manifest. |

Read `docs/DATA_MIGRATION.md` and `Persistence/StagePaths.swift` before touching store paths.

## Phase 08 data

`LooksData.lifestylePlanner` is optional and backward-compatible at decode time. A first-open initializer only derives expenses from wardrobe items with both a dated purchase and a numeric price. Planned estimates do not become expenses. Monetary storage uses integer paisa. The planner stores budgets by effective month, shopping items and collections, retailer observations, expenses, grooming products, outfit calendar entries, rotation plans, occasions, care tasks and reminder settings.

The existing SQLite notebook transaction/revision mechanism validates links and appends price observations. Purchase confirmation creates the expense and, where appropriate, the Digital Wardrobe garment as one transaction. Stable IDs guard retries. Direct garment purchases reconcile into the ledger. Photos use existing media backup tables with bounded JPEG thumbnails. Dates, amounts, IDs, status and cross-record references are validated.

## Safe backup and migration

1. Do not point rehearsal at a default production path. The staging binary requires explicit `LIFEX_STAGE_DIR`.
2. Close the original apps before copying their stores. Include related SQLite WAL/SHM files as required by the native backup procedure.
3. Use `tools/stage_databases.py` only with paths verified on the actual Mac. It creates a separate rehearsal folder and refuses an existing output destination.
4. Validate checksums and open only a copy. Compare schema/model version and source-level counts through native APIs.
5. Test backup restore into a fresh isolated destination. Keep the originals and pre-migration backup until the owner verifies the result.
6. Do not merge ClassPilot, Suite and LOOKS records by name or assumptions. Their stores are separate and cross-store changes are not atomic.

The source archive and Phase checkpoints protect code only. They do not contain live user records, Mac preferences, sign-in secrets, or current personal photographs.
