# STYLE X Phase 06 · Personal stylist

Open **LIFE X → STYLE X → Personal stylist** in the rehearsal app. To continue a look already on the wardrobe rail, choose **Open advanced stylist** in the Phase 05 outfit builder. Editing the working look leaves the source garment records intact. Save a version to keep its colours, dimensions and layer order.

The offline stylist uses the current STYLE X profile, LOOKS X selections, weather settings and local wardrobe. It works without an account, model download or subscription. The optional provider integration reviews a small shortlist after per-request approval.

## Features

| Workspace | Behaviour |
| --- | --- |
| AI Stylist Dashboard | Shows the active profile and location, current season, wardrobe count, recent saved-state counts, profile controls and local backup actions. |
| Stylist Conversation | Accepts English, Urdu and Roman Urdu styling requests. Handles wardrobe anchors, outfit suggestions, fit, colour, tailoring, layering, grooming and purchases. Follow-ups reuse the conversation brief. A reference to “this outfit” can carry forward the preceding selection. Users can start, search, rename and delete conversations, choose a reply language and save a recommendation. |
| Daily Outfit Recommendations and Smart Outfit Generator | Rank distinct candidates from currently wearable garments. Seven modes cover university, summer, winter, Old Money, Eastern, formal, and gym/casual dressing. Users can set the occasion, humidity, temperature, rain, comfort, Eastern/Western direction, layers, spending limit and locked garments. Missing pieces and unsuitable locks are visible. A small wardrobe may yield a single candidate or an incomplete outfit. |
| Advanced Outfit Builder | Opens saved Phase 05 outfits or accepts a working draft. Replace pieces, lock multiple positions, regenerate, adjust colours, width and length, reorder layers and save an alternate. Saving to the wardrobe uses the Phase 05 outfit model and its actual garment IDs. Stylist favourites also preserve the illustrative colour and silhouette changes. |
| Outfit Analysis | Imports a clothing or outfit photo locally. Samples colour and pattern and estimates a visible outline when the subject separates from the background. Category, fit, layers and occasion remain editable observations. Save a corrected study, reopen it or delete its image and observations together. |
| Virtual Styling Studio | Compares flat lays, reference-photo collages, layered drawings and adjustable silhouettes. A personal photograph can be shown alongside the look for the current session. The local studio leaves that image untouched. |
| Personal Style Learning and Recommendation Preferences | Eleven explicit feedback choices influence future rankings or purchase suggestions. Review, edit, remove, pause or reset learning. Set eight factor weights, default style, comfort, purchase and grooming preferences. Glass intensity and blur use existing LIFE X controls. These edits are separate from the personal profile. |
| Saved Recommendations | Keeps structured outfit snapshots, factor explanations, grooming suggestions, colour palette and optional purchases. A recommendation remains readable if an original garment is later removed. The UI labels changes in availability. |
| Style Plans | Generates eight editable plan types, including seven-day university, 30-day rotation, summer, winter, special occasion, presentation, budget upgrade and weekly grooming. The planner uses recorded availability, a configurable rest interval for base garments and trousers, the LIFE X calendar date and the ClassPilot timetable. Weekly grooming actions can be added to LOOKS X routines. Existing DISCIPLINE X routine links are shown. A plan does not mark clothing as worn or tasks complete. |
| AI Provider Settings | Configure a compatible endpoint, model, optional credential, streaming and optional USD token rates. Test the exact configuration, enable it, return to offline mode or remove it. |

## How a recommendation is assembled

The engine starts with garment records from Phase 05, excludes incompatible availability and conditions, enforces selected locks, then searches a bounded set of alternatives. Each clothing score is a weighted mean of colour coordination, weather, fit, occasion, style, availability, comfort and budget. The card shows every factor value, weight and explanation. The values are styling heuristics. Missing measurements, prices, colours and uncertain undertones are identified.

Fit guidance reads the shared body profile. Personal colour evidence uses recorded swatches, colour-season observations and real-life feedback from the earlier colour studio. Fabric behaviour comes from the Phase 04 fabric library. LOOKS X selections take precedence for hair, beard and eyewear. The stylist also considers watch and accessory coordination, fragrance and routine grooming. The two new style directions are available on fresh profiles. Existing saved style selections continue to take precedence.

Owned-only generation has zero new clothing expenditure. When purchases are enabled, a separate card shows candidate additions, their checked combinations and actual owned companions. A PKR range is derived from comparable purchases in the local notebook when available. Unknown prices are identified explicitly. The wardrobe engine’s bounded combination count can undercount large collections.

## Online provider and privacy

The shipping adapter supports **OpenAI-compatible chat completions**. It can use an existing HTTPS endpoint or an HTTP loopback service the user already operates. Supply the service’s base URL, exact model and optional key under **AI Provider Settings**. A synthetic connection test must succeed before online review can be enabled. OpenAI, Gemini and Anthropic commercial accounts and vendor-specific endpoints were not exercised in this environment.

The macOS implementation stores a credential using Security.framework Keychain generic-password items scoped to the endpoint. Keys are entered in a native secure text field. Notebook backups exclude credentials and device connection settings. Native Keychain access and permission prompts still require testing on macOS.

Before a request, the native consent panel shows the destination, model and candidate data. The payload includes local candidate IDs, clothing positions, colours, style, occasion and factor values. It excludes the raw conversation, photos, measurements and garment names. The provider may return one of the supplied candidate IDs and a supported factor. Local code validates that selection before using it. Arbitrary response text is never rendered as instructions, HTML or an app action.

The adapter uses ephemeral networking, bounded input, timeouts and redirect rejection. It accepts JSON or server-sent events, reports transfer progress and validates a complete selection before displaying it. A failed review leaves the offline alternatives available. Token usage appears when the server supplies it. A monetary estimate requires both usage and user-entered prices. The local visual studio is the available try-on option in this delivery.

## Persistence, migration and recovery

Phase 06 adds an optional, Codable stylist book to the existing SQLite notebook payload. It contains recommendation cards, item snapshots and visual overrides, purchase evidence, weighted factors, conversations and turns, feedback, preferences, plan entries and a photo-study reference. The existing photo table stores the user-confirmed, compressed study image. Personal reference photos used for comparison remain session-only.

The existing database schema and user version suffice. An older notebook opens with an empty stylist projection. The revision check, photo-reference checks and SQLite transaction continue to cover saves. New cards must reference current, recognized and wearable owned garment IDs. Previously saved cards keep historical snapshots. Deleting a conversation releases cards that are no longer reachable from favourites, plans, feedback or related saved records. Only one saved photo study is kept at a time.

Use **Export notebook backup** for the LOOKS X notebook, wardrobe, stylist records and linked images. The existing STYLE X profile backup covers identity and measurements separately. For a Phase 05 rollback, use the source checkpoint with its matching pre-upgrade rehearsal data. Older software can drop newer optional fields when rewriting an upgraded notebook.

Before editing, all 183 source files matched the previous Phase 05 delivery. The package contains its byte-for-byte recovery copy in `checkpoint/LIFE-X-before-Phase-06.zip`. SHA-256 is `caff1bf26baca1615ff46058ff51c677ae46585cb7d6210b65e6d42043569d4a`. Development used temporary fixtures and the existing rehearsal architecture. No live user database or installed Mac application was opened.

## Verification

| Check | Observed result |
| --- | --- |
| Integrated Swift package | 70 tests passed, including unknown or unavailable garment rejection, immutable saved snapshots, factor bounds, historical references, study-image deletion, backup/restore and stale writes. |
| Earlier data and staging | 25 baseline Swift tests and 7 Python staging tests passed. A separate integration check exercised Suite, DISCIPLINE, LIFT and a LOOKS X JPEG, then compared source and backup hashes. |
| Recommendation engines | 30 Node tests passed across the colour, seasonal, wardrobe and stylist engines. Cases include multiple locks, empty and unavailable inventory, multilingual follow-ups, real feedback effects, bounded scores, unknown prices, colour evidence and uncertain photo outlines. |
| Optional provider | 15 adapter scenarios passed against a synthetic local HTTP service using the actual Swift network client. Coverage includes normal JSON, streamed events, reported usage, invalid credentials, rate limits, timeouts, redirects, service failure, malformed or oversized content and unknown response identifiers. |
| Browser workflows | The 12 stylist screens ran offline against the Swift persistence fixture. Checks covered chat context, renaming, deletion, favourites, malformed-provider fallback, photo save/reopen/delete, seven-day and 30-day plans, all eight plan types, timetable use, weekly routines, saved colour/width changes, comparisons, preferences, dark appearance, reduced motion and a narrow viewport. The browser fixture also transferred a Phase 05 builder draft into the advanced editor. The earlier colour, seasonal and wardrobe workflows passed. |
| Build configuration | Swift core and test executables built on Linux. Intel macOS 13 syntax parsing passed. The Xcode target and shell build inventory agree on 59 native Swift files, including 27 STYLE X files. The full app build script stopped at its macOS host check. |

In a Linux Node run, ranking a synthetic 3,000-item inventory with repeated colours took about 23 ms after indexing. A concurrent test run took about 93 ms. Those timings exclude image decode, native rendering, disk reads and network calls. The photo processor and thumbnail cache reuse Phase 05 limits. Card and history counts are bounded, the conversation view initially renders the latest 12 turns, and long plans yield between batches.

## Build and outstanding Mac checks

Use a compatible macOS 13 SDK and Swift toolchain on the Intel Mac. From the extracted `LifeX-Engineering` folder run

```sh
bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command
```

The script prints the rehearsal app path. Use the verified working-folder and launch instructions in `docs/INSTALL_AND_ROLLBACK.md`. An existing local model service is optional. The app does not download a model.

A native build and launch on Ventura 13.7.8, WKWebView interaction with AppKit panels, actual Keychain round trips, notification permissions and memory/frame-rate measurements on the 2017 MacBook Pro remain open. Offline conversation is a multilingual, rule-based styling interface with bounded vocabulary. Provider-assisted ranking operates on the device-generated shortlist. Photo-based estimates and silhouette previews require human review and a physical fitting.

## Screenshots

The captures show the shipped interface running in the offline browser fixture with synthetic wardrobe records.

- [Stylist dashboard](STYLE-X-Phase-06-Dashboard.png)
- [Conversation](STYLE-X-Phase-06-Conversation.png)
- [Virtual styling comparison](STYLE-X-Phase-06-Studio.png)
- [Dark dashboard](STYLE-X-Phase-06-Dark.png)

## Changed files

### Modified

- `NativeRehearsal/ClassPilotPro/ClassPilotPro.xcodeproj/project.pbxproj`
- `NativeRehearsal/ClassPilotPro/ColourStudio/rackOutfits.js`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/ColourWorkspace.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/ColourRecords.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/LooksRecords.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/LooksStore.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/StyleProfile.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/LooksSession.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/StyleWorkbench.swift`
- `README.md`
- `Tests/StyleXCoreTests/PhaseThreeTests.swift`
- `tools/ColourBrowserFixture.swift`

### Added

- `NativeRehearsal/ClassPilotPro/ColourStudio/stylist.css`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylist.html`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylistConsult.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylistEngine.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylistEvents.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylistFitting.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylistPlans.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylistStudio.js`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/StylistProvider.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/StylistRecords.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/StylistConnection.swift`
- `Tests/StyleXCoreTests/PhaseSixTests.swift`
- `checkpoint/LIFE-X-before-Phase-06.zip`
- `docs/STYLE-X-Phase-06-Conversation.png`
- `docs/STYLE-X-Phase-06-Dark.png`
- `docs/STYLE-X-Phase-06-Dashboard.png`
- `docs/STYLE-X-Phase-06-Studio.png`
- `docs/STYLE_X_PHASE_06.md`
- `tools/StylistProviderProbe.swift`
- `tools/test_stylist_engine.js`
- `tools/test_stylist_provider.py`
- `tools/test_stylist_ui.py`

