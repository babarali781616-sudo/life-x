# STYLE X Phase 04

**Seasonal fashion, fabric intelligence and Pakistani menswear**  
LIFE X Glass Studio · development source · 6 December 2026

Open **STYLE X → Seasonal fashion**. The workspace picker opens the thirteen requested sections and a Fashion Education guide. Personal colour, owned garments, saved outfits and fitting cards use the same stores as earlier phases. The native Ventura build and on-device acceptance remain pending.

## What you can do

| Section | Implemented behaviour |
| --- | --- |
| Seasonal Fashion Dashboard | See the recommended outfit for your current conditions. Open the shared profile, colour preferences, weather settings and workbench sections. Adjust glass intensity and seasonal header blur. |
| Weather-Based Stylist | Enter temperature, humidity, wind, rain, activity, commute, indoor/outdoor setting, AC and personal tolerance. Edit the five temperature boundaries. The result distinguishes the entered temperature band from the dressing guidance and explains adjustments. It selects a base, insulating layer, outer layer and footwear. The morning-to-afternoon advice changes with the season. |
| Fabric Encyclopedia | Search and filter 32 fabric records with original illustrated weave samples. Inspect texture, relative breathability, warmth, drying speed, crease recovery, durability, GSM range, moisture behaviour, care, comfort, likely garments, relative cost, advantages, trade-offs and a shopping check. Separate wet-weather and indoor choices appear in the stylist. |
| Summer Fashion | Compare eight shirts, six tees/polos, seven trousers and seven footwear choices. Each item has a construction or fitting note. The screens connect shoulder and sleeve placement, chest ease, shirt hems, rise, ankle opening and footwear to a fabric and the shared colour profile. |
| Winter Fashion | Explore six shirts, nine sweaters, eight jackets and six coats/blazers. Compare shirt collars, knit necklines, Eastern layering, garment length, bulk and movement. The weather engine adjusts layers for the conditions actually entered. |
| Transitional Fashion | Explore lightweight knits, overshirts, cotton jackets, chinos, light trousers, a ventilated shell and wet-grip shoes. Spring, autumn and monsoon have distinct commute and layering advice. |
| Eastern Fashion | Combine six kameez cuts, six necklines, five waistcoat styles and five footwear choices. Set the occasion, season and neck proportions, compare fabric options and edit a complete outfit. Fitting notes cover the shoulder, chest, waist, hem, slits, sleeves, cuffs, placket, trouser rise and shalwar width. Provisional face shape stays visible in the collar guidance. |
| Style Collections | Twelve collections include a visual outfit, fabrics, palette, fit, shoes, accessories, seasonal adaptation, student-budget alternative and a common fitting mistake. Open an example in the outfit editor. |
| University Outfit Library | 60 distinct templates comprise 20 summer, 15 winter, 10 transitional, 10 Eastern and 5 presentation/interview outfits. Every template includes eight roles, material suggestions, colours, fit, occasion, season, approximate temperature range and styling notes. Replace a garment, fabric or colour individually and save a personal copy. Adaptation uses Phase 03 preferences, real-life colour results and owned pieces. |
| Clothing Shape Studio | Compare nine pairs of shirt, trouser, jacket, sweater, kameez and shalwar shapes. Independent sliders update front and side illustrations for each garment. The underlying body guide stays fixed. Indices express relative drawing dimensions. |
| Seasonal Tailor Assistant | Eleven purposes cover summer, winter and formal shirts, chinos, dress and linen trousers, shalwar kameez, kurta, waistcoats, blazers and coats. Choose cloth, thickness, cut and layers. Enter known finished-garment measurements in centimetres. Generate a bilingual card, save it to the existing Tailor Assistant, or use its native Print/PDF operation. Unknown dimensions remain marked for fitting. |
| Capsule Wardrobe Planner | Six seasonal and occasion contexts use garment count, shared preferred colours/style, owned inventory, laundry interval and PKR budget. Pieces are marked essential, optional or premium. Owned garments fill compatible roles first. A user-entered per-piece estimate determines which additions fit. Unpriced items request a local quote. |
| Garment Care Guide and Fashion Education | Ten label-first care topics cover washing through footwear care, including practical hostel drying and storage. Nine illustrated English/Urdu lessons offer a comparison, a concrete decision, feedback and a link to the relevant tool. |

A fresh profile adds Quiet Luxury to the five previous preferred styles. Existing saved styles and budgets take precedence. Identity, occupation, height, body/face shape and measurements remain editable in the shared profile. The seasonal notebook holds editable lifestyle and spending guidance. Skin undertone comes from Colour Intelligence and may remain unconfirmed.

## Offline use and optional weather

Garment rules, fabric data, illustrations and templates ship inside the application. Weather entry works offline. **Fetch city weather** is an explicit request to Open-Meteo using public city-centre coordinates for Lahore, Faisalabad, Multan or Rawalpindi. The request returns four current-condition fields for review. **Save conditions** commits the result. The request does not include profile or wardrobe records. [Weather provider](https://open-meteo.com/)

Climate bands and GSM ranges are approximate styling guides. Individual fabric construction, finishing and fibre blends affect performance. Care labels take priority. Clothing prices are supplied by the user. The application requires no AI service, key, subscription or downloaded catalogue.

## Storage, backup and recovery

| Existing component | Phase 04 change |
| --- | --- |
| STYLE X profile JSON | Adds Quiet Luxury as a valid choice and fresh-profile default. Previously saved values decode as stored. |
| LOOKS X SQLite notebook payload | Adds optional seasonal settings, optional seasonal metadata on saved outfits and an optional laundry interval on the shared capsule settings. Missing values use read-time defaults. No new SQLite tables, columns or migration statements. |
| Shared records | A saved seasonal outfit appears in Phase 03 Saved Colour Combinations. The seasonal planner uses the same owned garments and budget as the earlier planner. Fitting cards use the existing Phase 02 card type, list and print path. Writes retain the existing revision and transaction checks. |
| Existing ClassPilot, LIFT X and DISCIPLINE X stores | Their schemas and persistence paths are unchanged. Staging tests compared fixture hashes after the integration checks. |

The existing STYLE X JSON export covers identity and profile choices. The existing LOOKS X SQLite export covers seasonal settings, outfits, inventory, fitting cards and kept photos. Deleting the colour notebook removes its shared seasonal outfits and capsule inventory. Seasonal weather settings and saved tailor cards have separate records. Preserve these private data exports separately from the development source. An earlier app version may discard unknown fields or reject newer style values. Use matching data copies when rolling back.

Before source edits, all 141 Phase 03 package members matched the delivered archive byte for byte. A verified **source checkpoint** is included at `checkpoint/LIFE-X-before-Phase-04.zip`. Its SHA-256 is `51d1f655ce516fef9924839b3b3b9f0961a1c2fb8c0a423ef29e593665ebe98a`. Testing used disposable data. The user's installed application and personal records were outside this workspace.

## Screenshots

These are captures of the shipped interface resources in offline Chromium, using the Swift persistence fixture. The native macOS window chrome and print panel are outside the captures.

[Dashboard](STYLE-X-Phase-04-Dashboard.png) · [Fabric encyclopedia](STYLE-X-Phase-04-Fabrics.png) · [Clothing shapes](STYLE-X-Phase-04-Shapes.png) · [Dark appearance](STYLE-X-Phase-04-Dark.png)

## Build and test results

| Check | Observed result |
| --- | --- |
| Pre-change baseline | 56 integrated Swift tests, 12 colour-engine tests and the Phase 03 offline UI exercise passed before implementation. |
| Integrated Swift XCTest | 60 passed. Coverage includes older records without seasonal fields, preserved profile choices, bounded weather inputs, all eleven bilingual tailoring purposes, saved measurements, stale revisions, invalid-record rollback and SQLite export/restore. |
| Recovered ClassPilot and Suite XCTest | 25 passed. |
| Database staging tests | 7 passed. |
| Offline JavaScript engines | 19 passed across Phase 03 colour and Phase 04 fashion. Covered the 60-template split, all fabric records, adjustable climate boundaries, humidity, wind, clothing contexts, capsule ownership, laundry and budget. |
| Production interface against Swift persistence | All 13 seasonal sections and the education guide rendered with networking disabled. Browser interactions exercised changed weather, failed live lookup, fabric search, garment selection, all collections, saved substitutions, independent shape controls, shared tailor-card saves, shared inventory, budget/laundry, education and care. A reopened page recovered the saved name, fabric and temperature edits. Store operations used a fresh Swift fixture process. |
| Existing modules | The Phase 03 offline UI exercise passed again. Suite integration checks read persisted LIFT X workout/weight records, verified bidirectional DISCIPLINE X task completion and recovered the earlier LOOKS X routine and exact JPEG across processes. |
| Appearance and responsive layout | Light/dark and 390-pixel layouts, glass, blur preference and reduced-motion state were exercised. The final seasonal browser run reported zero external page requests and zero uncaught page errors. |
| Optional weather | A real request for the public Rawalpindi coordinates returned the requested four fields. The production Swift parser accepted the response. Offline UI tests also verified that failed fetches preserve manual conditions. |
| Native build wiring | All 55 application Swift files resolve in the shell and Xcode source sets, including 23 STYLE X files. The Xcode resource folder includes the seasonal HTML, CSS and JS. Project and Info.plist parsing, shell syntax and Swift syntax parsing for x86_64 macOS 13 passed. |
| Hardware and native UI | The build command exited at its macOS host check on Linux. Apple SDK type checking, signed application launch/relaunch, native WebKit, print/PDF, OS accessibility, GPU frame times and memory use on the specified Intel Mac remain unverified. |

**111 automated tests passed** across the two Swift suites, staging suite and JavaScript engine suites. The browser and cross-process integration checks ran separately. The deliverable is a development source package.

Illustrations are local SVG paths and tiled patterns. The fabric index renders eight swatches per page, and the outfit library renders five templates per page. Inventory colour distances are calculated from cached per-plan colour values. In a headless Linux Node benchmark over 120 runs, ranking 60 templates took 0.23 ms median and 0.70 ms at the 95th percentile. Planning 60 slots against 1,000 owned garments took 1.97 ms median and 4.32 ms at the 95th percentile. These timings cover rule execution. Native window rendering and memory require the target Mac.

## Build configuration and native acceptance

Use the existing verified rehearsal stage, Intel Mac and macOS 13-compatible Xcode/Command Line Tools. From the extracted `LifeX-Engineering` directory run

```sh
bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command
```

The command prints the rehearsal app bundle path. Launch that bundle with the same `LIFEX_STAGE_DIR` and working-folder manifest described in `docs/INSTALL_AND_ROLLBACK.md`. The app uses Apple's system SwiftUI, AppKit and WebKit frameworks. Python, Node, Playwright and Chromium are test dependencies only.

For on-device acceptance, save a seasonal outfit, a known-measurement tailor card and a capsule with a spending cap. Relaunch using the same stage, check the records from the older workbenches and print the bilingual card to PDF. Exercise blur and Reduce Motion, and measure scrolling and memory on the 2017 Intel Mac with its actual display settings.

## File inventory

Native paths start at `NativeRehearsal/ClassPilotPro/`. Test and documentation paths start at the package root.

| Files | Change |
| --- | --- |
| `ClassPilotPro.xcodeproj/project.pbxproj`, `Features/StyleX/StyleWorkbench.swift`, `Features/StyleX/ColourWorkspace.swift` | Native route, shared local WebKit host, scoped weather request, persistence and tailoring actions. |
| `Features/StyleX/FitStudios.swift`, `Features/StyleX/Core/SeasonalFashion.swift` | Reusable native print operation, validated seasonal records, eleven bilingual fitting contexts and weather decoding. |
| `Features/StyleX/Core/StyleProfile.swift`, `LooksRecords.swift`, `ColourRecords.swift` in that core folder | Shared defaults and optional storage extensions. |
| `ColourStudio/studio.js`, `wardrobeViews.js` | Host appearance integration and preservation of seasonal capsule settings from the earlier planner. |
| `ColourStudio/seasonal.html`, `seasonal.css`, `seasonalArt.js` | Local entry point, responsive surfaces, textile illustrations, outfit drawings and side/front silhouette geometry. |
| `ColourStudio/seasonalFabrics.js`, `seasonalCatalogue.js`, `seasonalTemplates.js`, `seasonalEngine.js` | Textile and garment records, style collections, campus templates, ranking, weather, Eastern rules and capsule planning. |
| `ColourStudio/seasonalViews.js`, `seasonalWardrobe.js`, `seasonalGuides.js`, `seasonalActions.js` | Sections, functional editors, care, bilingual education and interaction handling. |
| `Tests/StyleXCoreTests/PhaseFourTests.swift`, `PhaseThreeTests.swift`, `tools/ColourBrowserFixture.swift`, `tools/test_seasonal_engine.js`, `tools/test_seasonal_ui.py` | Persistence and domain tests, updated fresh-profile default, and UI verification against Swift. |
| `README.md`, `docs/STYLE_X_PHASE_04.md`, four `docs/STYLE-X-Phase-04-*.png` screenshots, `checkpoint/LIFE-X-before-Phase-04.zip` | Entry point, report, screenshots and recoverable source. |

To reproduce the engine checks, run `node --test tools/test_colour_engine.js tools/test_seasonal_engine.js`. Run `swift test` in the package root and in `BaselineTests`. Run `python3 -m unittest -v test_stage.py` inside `tools`. To exercise both interfaces, compile `tools/ColourBrowserFixture.swift` with the core sources using the command in `docs/STYLE_X_PHASE_03.md`. Pass the resulting executable and a temporary screenshot directory to `tools/test_colour_ui.py` and `tools/test_seasonal_ui.py` separately.
