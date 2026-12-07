# STYLE X Phase 05 · Personal wardrobe

Open **LIFE X → STYLE X → Wardrobe** in the rehearsal app. The dashboard reads the same owned garments as the earlier colour and capsule planners. A fresh wardrobe starts empty. Each of the five starter garments opens an editable draft and enters the inventory when its owner confirms it.

This delivery contains the integrated macOS source, a recoverable Phase 04 checkpoint, automated tests and interface captures. The target is the Intel MacBook Pro running Ventura 13.7.8. Target-Mac build, launch and hardware measurements remain pending.

## Using the wardrobe

| Workspace | What you can do |
| --- | --- |
| Dashboard | See clothing, footwear, accessories, seasonal and dress-tradition counts, organization, favourites, recent additions, frequent and rare wear, laundry status, saved outfits and recorded expenditure in PKR. The campus recommendation names pieces available in your inventory. |
| All Clothing and the six category views | Search, filter, page through the gallery or list, add custom categories and tags, edit, duplicate, archive and delete garments. A name and category are sufficient. Optional fields cover colours, pattern, fit, measurements in cm, fabric, composition, GSM, temperature range, style, occasions, purchase details, condition, favourites, notes, alterations, reminders and photos. Each duplication creates independent garment and media IDs. |
| Collections | Use the 17 supplied collections or create your own. Set a name, icon or symbol, colour and cover garment. A garment can belong to multiple collections. |
| Outfit Builder and Saved Outfits | Drag garments to 11 positions or use the garment and position selectors. Replace pieces, remove them and change layer order. Name, annotate, favourite, duplicate and rename saved outfits. Compare two outfits or export a locally rendered JPEG collage. |
| Outfit Generator | Generate from owned, wearable items in ten modes. Lock a garment, adjust the occasion, season, humidity and temperature, inspect missing positions and take a result into the builder. Separate explanations cover colour, fit, temperature, fabric, layering, occasion, style and availability. The rules use recorded wear, personal colour choices, body measurements when comparable and preferred styles. |
| Virtual Fitting Studio | Compare flat lays, photographic collages, layer order and adjustable silhouettes. A personal reference photograph can be displayed alongside an outfit during the session. The photograph stays on the device. The drawings show proportions and colour relationships. Actual fit requires trying on the clothing. |
| Capsule Wardrobe | Choose 10, 15, 20, 30 or a custom 1–100 pieces. Generate for summer, winter, university, Eastern or formal dress. The planner starts with compatible owned pieces, adds useful layers and favours additions that complete more outfits. It explains inclusions and reports shortages. |
| Wardrobe Gap Analysis | Review seven candidate additions, grouped by purchase priority with a separate duplicate section. Inspect the proposed colour, fabric, fit, season, owned companions, checked new outfits and price estimate when comparable purchases exist. The spending guidance uses your shared budget and recorded PKR prices. |
| Clothing Usage History | Record a garment or saved outfit on a date and season. Inspect monthly or yearly frequency, repeated combinations, favourites, lifetime wear counts, last wear and cost per wear. An unknown price and an unworn item each have a separate display. |
| Laundry and Maintenance | Update several items together across nine statuses, add dated care notes, review hostel care guidance from Phase 04 and opt in to local maintenance reminders. Unavailable pieces are excluded from automatic outfits. |

## Photos and privacy

Import one or several JPEG, PNG or WebP files through the picker or drop area. Rotate, crop, sort or replace them in the garment editor. Local image processing produces a preview up to 960 pixels and a thumbnail up to 220 pixels. Edge-connected background removal works best with a plain, contrasting background. The processor uses a worker when available and has a local canvas fallback.

Photo suggestions are optional. The tool samples colours and visible pattern, then uses broad shape and filename cues for possible garment classifications. The owner reviews suggestions, applies them to a draft and can correct individual fields before saving. Fit and season can remain undetermined. Material composition, precise dimensions and quality require separate evidence.

Original retention is opt-in per import. The normal limit is 12 images per garment, 24 MiB per input and 6 MiB per retained original. Retained originals keep the source bytes, including any original metadata. Gallery views request thumbnails as they approach the viewport and keep at most 48 cached thumbnail results. Larger previews load on demand. Camera capture is offered when the WebKit runtime exposes the camera API and the user grants access. No external AI service, network key or account is required.

## Storage, backup and recovery

- Existing garment UUIDs, names, roles and HEX colours remain in the shared notebook. Phase 05 adds optional details and a ledger for collections, outfits, wear entries, reminders and historical references. Collection membership and outfit positions reference stable IDs.
- Opening a version 1 notebook leaves its schema version intact. The first wardrobe write uses one SQLite transaction to add the indexed `wardrobe_media` table and advance the LOOKS X schema to version 2. Thumbnail, compressed preview and optional original occupy separate columns. Metadata, media, deletion and revision updates commit together. Stale or invalid writes roll back.
- A referenced deleted garment retains its name and colour for wear history and saved outfits. Its image rows are removed. Deleting an outfit retains its recorded wear entries. Removing a collection clears its memberships. ClassPilot and BabarSuite keep their existing schemas.
- **Export LOOKS X backup** includes wardrobe, earlier notebook records and linked photos. **Restore LOOKS X backup** checks the records and media index, then atomically replaces the rehearsal notebook. The shared STYLE X identity and measurements continue to use the existing profile backup. Existing app settings use their previous store.
- The source checkpoint at `checkpoint/LIFE-X-before-Phase-05.zip` matches the preceding Phase 04 download byte for byte. SHA-256 is `a93e2da75bc319a72da8d78a04a207c1afc485bf49a4e4b11821dd2ca7a94d40`. For a Phase 04 rollback, use that checkpoint with a matching pre-upgrade rehearsal data copy. The older executable expects a version 1 LOOKS X database.
- Development and tests used temporary fixtures and the staged-data architecture. The user’s Mac and live databases were never accessed.

## Build and verification

| Check | Result |
| --- | --- |
| Swift package | 66 tests passed, including legacy records, version 1 restore, migration rollback, independent media columns, original recovery, stale revisions, history after deletion and a 3,000-item SQLite reopen. |
| Earlier database and staging tests | 25 baseline Swift tests and 7 Python staging tests passed. A separate staged integration check exercised Suite, DISCIPLINE, LIFT and a LOOKS X record with a JPEG, then compared the source and backup hashes. |
| Offline recommendation engines | 25 JavaScript tests passed across the colour, seasonal and wardrobe engines. Cases include invalid availability, a locked shirt, cross-piece compatibility, shalwar kameez coverage, capsule combinations, duplication warnings, real wear counts and missing prices. |
| Wardrobe interface | All 17 destinations opened. Chromium ran the shipped resources offline with a new Swift fixture process per persistence call. Checks covered edits, invalid measurements, collection membership, search, multi-photo import, original bytes, crop, sorting, replacement, photo duplication, drag-and-drop, keyboard placement, outfit relaunch, JPEG export, laundry exclusions, history, deletion, comparison, glass intensity, dark appearance, reduced motion and a 390-pixel layout. Zero external requests and zero uncaught page errors in the workflow. |
| Earlier interfaces | Both the Phase 03 colour and Phase 04 seasonal browser suites passed through the same local persistence fixture. |
| Native configuration | The Xcode and shell source sets agree on 56 Swift files, including 24 STYLE X files. The wardrobe resource directory and camera permission description are present. Swift syntax parsing passed for the Intel macOS 13 target. The native build script stopped at its macOS host check on Linux. |

**Performance observation.** In a Linux Node run with 3,000 simulated garments, indexing took roughly 65 ms, a search averaged 2.8 ms across 50 calls, and generating one outfit took 19 ms. This workload used repeated garment colours. It measures engine work separately from database access, image decode and rendering. Inventory pages show up to 24 items. The capsule and gap engines use bounded candidate sets and show up to 30 checked combinations. The counts describe verified examples and can undercount a large wardrobe.

**On-device checks still open.** Build, launch, camera permission, Finder panels, native notifications, SwiftUI/WebKit integration, scroll frame rate, memory pressure and visual smoothness on the 2017 MacBook Pro require an Intel Mac. The captures below come from the browser test harness. They use test garments and a local illustration as the photo fixture.

Use the existing verified rehearsal working folder and its manifest. On an Intel Mac with a macOS 13-compatible Swift toolchain, run this from the extracted `LifeX-Engineering` directory.

```sh
bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command
```

The script prints the path to the rehearsal app. The launch procedure and `LIFEX_STAGE_DIR` setting are in `docs/INSTALL_AND_ROLLBACK.md`. The app uses system SwiftUI, AppKit, WebKit and SQLite. Node, Python, Playwright and Chromium are development test dependencies.

## Captures

- [First use with no owned items](STYLE-X-Phase-05-Empty.png)
- [Dashboard with confirmed test items](STYLE-X-Phase-05-Dashboard.png)
- [Dark dashboard](STYLE-X-Phase-05-Dark.png)
- [Side-by-side outfit comparison](STYLE-X-Phase-05-Fitting.png)

## Changed files

### Modified

- `NativeRehearsal/ClassPilotPro/ClassPilotPro.xcodeproj/project.pbxproj`
- `NativeRehearsal/ClassPilotPro/ColourStudio/engine.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/seasonal.html`
- `NativeRehearsal/ClassPilotPro/ColourStudio/seasonalEngine.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/seasonalGuides.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/wardrobeViews.js`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/ColourWorkspace.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/ColourRecords.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/LooksRecords.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/LooksStore.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/SeasonalFashion.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/LooksSession.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/StyleWorkbench.swift`
- `NativeRehearsal/ClassPilotPro/InstallSupport/Info.plist`
- `README.md`
- `tools/ColourBrowserFixture.swift`

### Added

- `NativeRehearsal/ClassPilotPro/ColourStudio/fabricCare.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rack.css`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackActions.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackEngine.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackImageProcessing.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackInventory.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackOutfits.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackPhotos.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackPlanning.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackStudio.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/wardrobe.html`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/DigitalWardrobe.swift`
- `Tests/StyleXCoreTests/PhaseFiveTests.swift`
- `checkpoint/LIFE-X-before-Phase-05.zip`
- `docs/STYLE-X-Phase-05-Dark.png`
- `docs/STYLE-X-Phase-05-Dashboard.png`
- `docs/STYLE-X-Phase-05-Empty.png`
- `docs/STYLE-X-Phase-05-Fitting.png`
- `docs/STYLE_X_PHASE_05.md`
- `tools/test_wardrobe_engine.js`
- `tools/test_wardrobe_ui.py`

