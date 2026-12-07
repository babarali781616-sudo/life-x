# LIFE X · STYLE X Phase 07

**Fashion Radar X is integrated in the existing Intel Mac rehearsal source.** Open **STYLE X → Fashion Radar X**. The first visit creates a local research library in the existing LOOKS X notebook. The library opens offline with 12 reviewed records and 14 citations across eight publisher domains. Sidebar navigation stays within STYLE X.

## What you can use

| Workspace | Behaviour |
| --- | --- |
| Dashboard and research sections | Browse current, emerging, forecast, international, Pakistani and saved records. Filter evidence by year, season, category, region, publisher, confidence and personal relevance. Select a year through 2200. Open a citation to inspect publication date, presentation date when known, collection season or forecast period, verification date and uncertainty. |
| Shape, colour, fabric and grooming | Compare front and side silhouettes in the existing Shape Studio. Use the personal palette and local fabric encyclopedia. A colour record can store a publisher-specified HEX. Unknown source colours stay unassigned. Grooming suggestions use LOOKS X observations, including provisional face shape, natural texture, hairline and beard preferences. |
| Timeless and trending | Inspect a dated qualitative timeline, the evidence classification, 11 weighted suitability factors, similar owned garments, usable coordinating pieces, maintenance and recorded cost per wear when both purchase price and wear count exist. The editable planning mix starts at 70% timeless, 20% contemporary and 10% experimental. |
| Summer 2027 and Winter 2027–2028 | Explore nine summer and twelve winter garment types with fit checks, fabrics, colours, outfit examples and purchase priorities. Save local plans with owned garment identifiers and relevant evidence identifiers. Generic outfit examples and future planning advice are labelled separately from published findings. |
| Moodboards | Start from ten named boards or create and rename a custom board. Add local photos, link owned garments and their photos, save trends, edit palettes, notes and tags, compare two references, turn an inspiration into an outfit plan, and export a self-contained HTML board. |
| Research sources and settings | Review feed leads, add a verified original citation, attach independent reporting to the same trend, mark a citation rechecked and inspect history. Configure location, weights, planning percentages, glass, blur, opacity, research cadence and notification preferences. |
| Phase 06 stylist | Ask about an emerging cut, a colour forecast, a season, local Eastern wear or an owned alternative. Radar answers use stored evidence IDs, dates and original URLs when reporting findings. An unsupported question can receive personal styling advice and an explicit evidence gap. |

All six classifications are represented in the starter library. The documented decline in ties applies to financial offices in a **2024** report. It cannot establish present-day adoption in Punjab. A runway collection shown in **June 2026** appears under **Spring/Summer 2027**. The Luminous Blue entry records a publisher’s forecast. The source supplies no verified sRGB HEX in this library. The planners can still recommend personal wardrobe options for years without research evidence.

## Sources and update behaviour

Manual refresh is the default. Both feeds use fixed HTTPS endpoints and retain only the headline, article URL and publication date. A reader reviews the original article and records a short observation before any lead enters trend counts. Other publishers and brand collections accept manually reviewed original URLs. No subscription, research account, AI service or API key is required.

| Source | Integration and scope |
| --- | --- |
| The Guardian | Live menswear RSS, headline discovery and qualitative historical reporting. [Menswear feed](https://www.theguardian.com/fashion/mens-fashion/rss) · [RSS terms for personal use](https://www.theguardian.com/help/feeds) |
| Dawn Images | Live public RSS filtered locally for style and clothing headlines. The starter evidence includes specific celebrity Eid appearances and editorial styling advice. [RSS](https://images.dawn.com/feeds/latest-news) · [Eid looks](https://images.dawn.com/news/1193462) · [2026 menswear guide](https://images.dawn.com/news/1195014) |
| Gul Ahmed Ideas | The brand describes its own kurta, shalwar kameez, waistcoat and chappal collaboration. Branch availability, prices and regional adoption remain unknown. [Official collection story](https://www.gulahmedshop.com/blogs/news/irfan-junejo-gulahmed-ideas) |
| Vogue, Reuters and Associated Press | Manually reviewed Milan menswear coverage. Independent observations can share one trend and retain their own dates and URLs. [Vogue](https://www.vogue.com/fashion-shows/spring-2027-menswear/prada) · [Reuters](https://www.reuters.com/lifestyle/prada-pares-back-essentials-milan-menswear-show-2026-06-21/) · [Associated Press](https://apnews.com/article/ccd72aac37b3ac069862e3616cf830d0) |
| WGSN × Coloro and GQ | A publisher’s 2027 colour forecast and a separate editorial grooming guide. [Original forecast](https://www.wgsn.com/en/wgsn/press/press-releases/wgsn-and-coloro-reveal-colour-year-2027-luminous-blue-and-s/s-27-key) · [Short-hair guide](https://www.gq.com/story/best-short-haircuts-for-men-2026) |

Weekly, fortnightly, monthly and seasonal schedules check on opening or returning to a visible Radar workspace and periodically while it stays visible. Monthly and seasonal intervals use 30 and 90 days. User cancellation stops remaining requests. Each publisher has its own history entry, so partial results remain useful. A valid issue with zero matching headlines is recorded as checked. A publisher failure retains cached findings and the last successful research timestamp. Verification over 180 days old receives a review flag.

The digest defaults to off. Users can choose seven categories and daily, weekly or monthly frequency. Pending categories coalesce locally. macOS permission is needed for delivery. Planning reminders depend on having a saved plan and a foreground opportunity.

## Persistence and recovery

- The checkpoint inside the source package is an exact copy of the Phase 06 delivery. Its SHA-256 is `0a283d9f2ed7b25ca5267d2c886a7944f4862cc58ee133bdf0840338f1fed11e`. All 205 Phase 06 archive members were present before editing.
- An optional `fashionRadar` field extends the existing Codable LOOKS X snapshot. It is absent in older databases and initializes on first Radar use. The SQLite schema, existing table names and shared user defaults are preserved. There are no new SQL tables or required data conversions.
- `FashionRadar` owns trend records, evidence, source metadata, bounded feed leads and research history. Each `RadarEvidence` records its type, classification, dates, regional context through its parent trend, verification and caveat. Confidence and eleven-factor compatibility are derived from that evidence and the current user profile.
- `RadarJournal` stores bookmarks, configuration, `FashionMoodboard`, `MoodboardItem` and `SeasonalWardrobePlan` records. Existing revision checks guard concurrent edits. Newly selected wardrobe references must exist. Previously saved historical references survive garment removal.
- Imported personal photos are resized locally and saved as JPEGs in the existing notebook photo table. Garment references reuse wardrobe thumbnails. The existing notebook export and restore path includes Radar records and photos. Research HTTP requests contain no profile values, prompts, measurements, API credentials or photos.
- **Recovery.** the source checkpoint is `checkpoint/LIFE-X-before-Phase-07.zip`. For personal data, use **Trend Settings → Back up local notebook** before installing any older build. Use the corresponding backup with the older build. The source checkpoint contains application code; personal data backups are separate.

## Verification

| Check | Result |
| --- | --- |
| Swift core and data integrity | 76 tests passed. Phase 07 coverage includes pre-Radar data, stale revision rejection, another store reopening the database, exact photo backup/restore, dates, duplicate URLs, malformed feeds, invalid references, preference limits, digest coalescing and citation rechecks. |
| Existing app and staging | 25 baseline tests and 7 database staging tests passed. The process smoke test verified linked routine checks, workout and weight persistence, a journal JPEG, and unchanged source, backup and staging hashes. All writes used isolated fixtures. |
| JavaScript engines | 35 tests passed, including period filtering, conflicting publishers, independent evidence, uncertainty, changing factor weights, wardrobe ownership, seasonal planning and evidence-cited answers. |
| Offline interaction | The shipped Radar page rendered all 17 routes in Chromium using the Swift SQLite fixture. The suite exercised filters, a timeline, bookmarks, saved local photos, export, comparison, editing, reopening, both planners, manual research, failed refresh, glass, dark theme, reduced motion and narrow layouts. An actual Phase 06 chat turn saved a WGSN citation and its evidence identifier. No external page request or uncaught browser error occurred in this suite. |
| Previous STYLE X workspaces | Colour, Seasonal, Wardrobe and Stylist browser suites passed. The existing provider probe passed 15 synthetic adapter scenarios, including malformed structured responses, refusal, rate limiting and offline failure. |
| Actual research transport | The final Swift transfer read both public feeds. Guardian yielded 20 distinct dated article URLs. Dawn returned a valid issue with zero matching fashion headlines. Replaying the captured feed added zero duplicates. These are development probe results; each user's local last-refresh timestamp starts empty. |
| Intel target | Swift syntax parsed for `x86_64-apple-macosx13.0`. All 61 Swift files matched the Xcode target, including 29 STYLE X files, and the project includes the bundled web resources. Linux compiled the Swift core and fixture. |

## Performance and remaining verification

The feed reader uses a reusable ephemeral connection pool, one publisher at a time, 12-second request and 25-second resource timeouts, a 1.5 MB per-response limit, a 250-headline inbox and bounded history. A preliminary Linux probe crashed during disposal of consecutive network sessions. The final shared-pool implementation completed both publisher reads and duplicate replay. Board images load as they enter view. No local model or continuous background service is installed.

With the 12 stored starter records and an empty wardrobe, the warm Chromium fixture took a median of 8.1 ms to render and lay out the dashboard across 15 iterations. This measures the Linux fixture. Intel GPU frame pacing, native process memory and thermal behaviour have not been measured.

The development host runs Linux. A linked macOS app build, native WKWebView interaction, macOS notification delivery and animation performance on the 2017 MacBook Pro with Ventura 13.7.8 still require that hardware or a comparable Mac. The rehearsal build entry point remains `NativeRehearsal/ClassPilotPro/Build-Rehearsal.command`, and requires a compatible macOS SDK. The delivery contains the source, tests and rollback checkpoint.

The starter library is deliberately small. Coverage for 2028 onward, store stock in Gujrat or Gujranwala and population-level adoption require additional research. A named publisher and a second domain are useful provenance signals; corroboration still needs human judgment when articles may be syndicated. Suitability scores are editable local heuristics. They do not predict purchases or estimate appearance. Closing the app defers refreshes and digests until the next supported opportunity.

## Screenshots

These captures show the shipped local interface with a temporary test database. The illustrated shirt in the moodboard is a generated test fixture. No personal photo was used.

[Dashboard](STYLE-X-Phase-07-Dashboard.png) · [Dark theme](STYLE-X-Phase-07-Dark.png) · [Summer planner](STYLE-X-Phase-07-Planner.png) · [Moodboard](STYLE-X-Phase-07-Moodboard.png)

## Changed files

Paths are relative to the source package root.

### Modified

- `NativeRehearsal/ClassPilotPro/ClassPilotPro.xcodeproj/project.pbxproj`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylist.html`
- `NativeRehearsal/ClassPilotPro/ColourStudio/stylistConsult.js`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/ColourWorkspace.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/ColourRecords.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/LooksRecords.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/LooksStore.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/LooksSession.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/StyleWorkbench.swift`
- `README.md`
- `tools/ColourBrowserFixture.swift`

### Added

- `NativeRehearsal/ClassPilotPro/ColourStudio/radar.css`
- `NativeRehearsal/ClassPilotPro/ColourStudio/radar.html`
- `NativeRehearsal/ClassPilotPro/ColourStudio/radarActions.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/radarEngine.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/radarJournal.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/radarSources.js`
- `NativeRehearsal/ClassPilotPro/ColourStudio/radarViews.js`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/FashionRadar.swift`
- `NativeRehearsal/ClassPilotPro/Features/StyleX/Core/RadarResearch.swift`
- `Tests/StyleXCoreTests/PhaseSevenTests.swift`
- `checkpoint/LIFE-X-before-Phase-07.zip`
- `docs/STYLE-X-Phase-07-Dark.png`
- `docs/STYLE-X-Phase-07-Dashboard.png`
- `docs/STYLE-X-Phase-07-Moodboard.png`
- `docs/STYLE-X-Phase-07-Planner.png`
- `docs/STYLE_X_PHASE_07.md`
- `tools/RadarFeedProbe.swift`
- `tools/test_radar_engine.js`
- `tools/test_radar_ui.py`

