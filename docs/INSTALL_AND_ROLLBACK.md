# Safe target Mac instructions — rehearsal only

## Step 1: discovery
Extract the engineering ZIP into a new folder (not Applications or an original project folder). In Terminal, cd into the extracted `LifeX-Engineering` directory and run:
```
bash tools/Discover-Mac.command
```
This does not launch apps or open databases. Inspect output for toolchain, actual installed bundles and known store paths. Share only necessary build metadata, not personal records or backups. Verify original projects have not been modified since the archives were produced.

## Step 2: private copies (only after closing all 3 apps)
Close ClassPilot Pro, Discipline X and Lift X normally; confirm they are not running. Keep backups private on your Mac. Confirm Python 3 is available (`python3 --version`). If actual inventory matches source paths, run the database-only rehearsal helper from package root:
```
python3 tools/stage_databases.py \
  --classpilot "$HOME/Library/Application Support/ClassPilot Pro/ClassPilot.sqlite" \
  --suite "$HOME/Library/Application Support/BabarSuite/BabarSuite.sqlite" \
  --output "$HOME/Documents/LifeX-Rehearsal-01" \
  --confirm-closed
```
Use actual verified locations if different. Destination must not already exist. If helper fails, STOP; do not delete, repair or reset original files. The helper does not back up original installed bundles/preferences/attachments, so this is not full production backup. Inspect `manifest.json` locally. Before production, create and verify a timestamped full private backup of both stores, all related files, prefs, attachments and matching app bundles using actual inventory, permissions and native model validation.

## Step 3: build the isolated native source
From the extracted package root:
```
bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command
```
It checks Intel/macOS SDK, compiles through Apple's Swift compiler, signs a local development bundle, and checks x86_64. It writes only a new `rehearsal-build.*` folder in the extracted source; no installation or launch. No system changes or tool downloads. Build not executed on macOS in this session. If any compiler error occurs, stop and retain full error log. The included Xcode project is an alternative, unverified native route.

## Step 4: optional rehearsal launch AFTER successful build and verified copies
Only after confirming actual paths and staged manifest, replace `/actual/path` with the printed bundle location:
```
LIFEX_STAGE_DIR="$HOME/Documents/LifeX-Rehearsal-01/working" \
  "/actual/path/LIFE X Rehearsal.app/Contents/MacOS/LIFE X Rehearsal"
```
Do not launch original apps while rehearsing. Do not put the rehearsal bundle into Applications. It uses a separate identity and stage directory. Changes to stage copies are NOT synced back. Use it only to test, not to maintain real records. If any source validation or app build fails, stop and retain originals.

## Rollback
No production change occurred, so simply quit rehearsal and open the original apps as normal. Keep stage/backup folders until reviewed; do not delete the only valid backup. For any future approved production migration, archive post-upgrade records first, quit all apps, verify backup checksums and restore matching original app bundle + pre-migration store together (with related preferences/attachments), verify native integrity and counts, then launch. Do not downgrade against an incompatible migrated store. Exact production steps depend on verified actual inventory. Production installation requires passing all release gates and explicit user approval; no production installation command is included.
