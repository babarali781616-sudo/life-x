# STYLE X Phase 03

**Advanced Personal Colour Intelligence & Complexion Analysis**  
Development source for LIFE X Glass Studio · 6 December 2026

Open **STYLE X → Colour studio**. The workspace picker contains the twelve requested screens and a bilingual Visual Learning Guide. The implementation extends the existing SwiftUI rehearsal application. An Intel Ventura application build and on-device acceptance remain pending.

## What changed

| Workspace | What you can do |
| --- | --- |
| Colour Intelligence Dashboard | Open the studios, see the shared profile and browse a ranked everyday rotation. Adjust LIFE X glass intensity or switch evaluation surfaces to neutral grey. |
| Personal Complexion Profile | Edit current complexion separately from natural tone and undertone. Record temporary tanning, hair and eye colour, depth, contrast, intensity, confidence and notes. The personal-details editor opens the existing LIFE X profile. A new profile starts with Babar Ali’s requested information and five preferred styles. Existing saved selections, including an empty selection, take precedence. |
| Undertone Analysis | Set an undertone manually or review five daylight comparisons. The optional photo method samples a cheek and a grey reference, with optional hair, brow and eye samples. It checks the reported lighting and filter status, reference colour cast and exposure. A usable photo can supply a low-confidence depth/contrast estimate. Three optional paired drapes add user-observed evidence for undertone. Applying a result is a separate action. Location and tanning have no role in deciding undertone. |
| Twelve-Season Analysis | Explore all twelve season profiles, each with five colour groups, contrast, intensity, garment examples, frames and accessories. The studio ranks candidates using observations, indicates insufficient evidence and supports a manual season choice. A season is a styling preference. |
| Personal Colour Palette | Browse 41 sRGB swatches across nine groups. Each colour has a name, HEX value, garment examples, compatible colours, occasions, weather suitability and a reason to try it. Record favourites, mark real-life results and save named palettes with custom HEX colours. |
| Colour Draping Studio | Compare an optional local portrait or a neutral outline against seven starting pairs or two custom colours. Adjust each cloth’s brightness and intensity. Both panels use the same portrait and place colour alongside and below it. Save a pair, mark real-life results or explicitly keep the portrait locally. |
| Outfit Colour Matcher | Start from a picker, HEX value, owned garment or local photograph. Sample a fabric region and review up to three dominant colours. Generate nine harmonies across eight roles. Select a piece on the silhouette, replace its colour, compare clashes and seasonal alternatives, reuse owned garments and save the outfit. |
| Seasonal Colour Guide | Browse Pakistani summer, winter and monsoon colours and fabric advice. Keep separate seasonal palettes. A fresh notebook starts with an approximate calendar-based Pakistan rotation. A saved weather choice takes precedence. |
| Eastern Colour Guide | Explore seven garment/footwear types for six occasions in traditional, contemporary and minimalist combinations. Compare summer, winter and monsoon fabrics and open the result in the outfit editor. |
| Accessory Colour Guide | Compare eight finish options across eyewear, sunglasses, watches, belts, shoes, bags, rings and other accessories. LOOKS X Eyewear Studio reads the same undertone and frame recommendations. |
| Capsule Colour Planner | Plan seven types of capsule using garment count, preferred colours, fashion style, owned items and budget in PKR. Owned pieces fill appropriate roles first. Enter a per-item estimate to see what fits the budget, needs a quote or can be deferred. |
| Saved Colour Combinations | Start with ten editable outfit suggestions. Adapt a copy to your profile, weather and owned garments. Reopen saved outfits, copy a palette into a new draft, remove entries, or use the existing profile and notebook backup tools. |
| Visual Learning Guide | Nine illustrated English/Urdu lessons cover the colour wheel, temperature, hue/saturation/brightness, contrast, harmony, neutrals, pattern coordination, tonal dressing and seasonal analysis. Adjust the wheel or sliders to change the clothing example. |

## Screenshots

These captures show the shipped colour workspace running in offline Chromium against a temporary Swift data store. The native LIFE X window, sidebar and macOS panels are outside the captures.

[Dashboard](STYLE-X-Phase-03-Dashboard.png) · [Neutral draping comparison](STYLE-X-Phase-03-Draping.png) · [Dark appearance](STYLE-X-Phase-03-Dark.png)

## Architecture, data and recovery

The workbench embeds locally bundled HTML, CSS and JavaScript in the macOS system WebKit view. SwiftUI owns navigation, appearance, file panels and data access. The native bridge accepts a fixed set of operations from the bundled main frame. The page uses a nonpersistent WebKit data store and disallows network connections. Profile reads, validated writes, image selection and backups go through the existing Swift services.

| Existing file | Phase 03 storage |
| --- | --- |
| StyleXProfile.json | Optional colour observations alongside the existing identity and complexion fields. The existing version 1 envelope, revision checks, atomic saves, previous revision and JSON backup remain in use. |
| LooksX.sqlite | Optional colour notebook in the existing validated payload. Favourites, tested colours, palettes, outfits, owned garments, capsule settings and display preferences are stored here. A kept portrait uses the existing photos table. The payload, photo references and photo bytes update in one SQLite transaction. |
| ClassPilot and Suite databases | Phase 03 adds no tables, columns or migration statements to these databases. |

Phase 03 reads earlier profile and LOOKS X backups that omit the new fields. Its new style values and photo references require the Phase 03 reader. For a downgrade, use the matching earlier source and pre-upgrade data copies. The recoverable **source checkpoint** is `checkpoint/LIFE-X-before-Phase-03.zip`, byte-identical to the delivered Phase 02 archive. Its SHA-256 is `3b9d74c4938c93afb538a0a07ab3b3059fccf7872d44936a638194fcde9a2e79`. Personal data stays on the user's Mac.

**Backup scope matters.** Profile export contains the shared identity and colour observations. LOOKS X export contains its whole notebook, including existing LOOKS X records and kept photos. Restore previews the profile or asks for confirmation before replacing the LOOKS X notebook. Clearing current colour observations preserves other profile fields. The existing full profile erase also removes the previous revision. Deleting the colour notebook removes its saved portrait and colour records while retaining unrelated LOOKS X entries. User-exported copies have their own lifecycle.

Analysis and garment photos are temporary. Draping keeps a local copy only after **Keep portrait locally**. Native import uses the existing ImageIO path to generate an oriented JPEG with a 1,080-pixel longest edge and a 700,000-byte limit. Garment extraction uses at most 96 × 96 sampled pixels. Surface effects are separate from evaluated swatch fills. Glass, light/dark appearance, reduced transparency and Reduce Motion follow the host preferences.

## Build and verification

| Check | Observed result |
| --- | --- |
| Before editing | Phase 02 source matched its delivered ZIP. All 51 existing core-package tests passed. |
| Integrated XCTest suite | 56 passed, including legacy-format decoding, shared profile corrections, revision conflicts, independent weather settings, photo retention, rollback and restore. |
| Recovered Suite/ClassPilot tests | 25 passed. |
| Staging tests | 7 passed with synthetic databases. |
| Offline colour engine | 12 Node test cases passed. Coverage includes all twelve seasons, catalogue links, questionnaire evidence, photo gates, extraction, all nine harmonies, ten starting outfits, Eastern combinations and PKR budget limits. |
| UI integration | All 13 routes rendered with networking disabled. Exercised profile edits, photo comparisons, custom palettes, each draping preset, garment-image sampling, single-role replacement, saved outfits, weather palettes, capsule ownership and all nine bilingual lessons. Light, dark, neutral, reduced-motion and 390-pixel layouts were exercised. No external requests or uncaught browser errors were observed. |
| Persistence and isolation | The UI transport launched a fresh Swift fixture process for each store operation. Reopening the page recovered the saved outfit and portrait. SQLite tests exported, deleted and restored colour data and journal photos. Separate staged-process checks recovered a routine and exact JPEG bytes, read persisted LIFT X records and verified linked DISCIPLINE X completions. Source and staged fixtures retained their expected hashes. |
| Build wiring | Xcode and shell source sets resolve all 54 application Swift files, including all 22 STYLE X files. Both build routes include the ColourStudio folder. The project and Info.plist parsed. Swift syntax passed for the Intel macOS 13 target. |
| Native app | The shell build stopped at its macOS host check on Linux. Apple-framework type checking, signing, native WebKit startup, native file panels, full application relaunch and performance on the 2017 MacBook Pro remain unverified. |

The four automated suites total **100 passing tests**. The UI and staged-process checks ran separately. A synthetic 96 × 96 histogram benchmark on the Linux host measured 0.29 ms median and 0.51 ms at the 95th percentile across 200 calls. That measurement covers the extraction loop only. Photo decoding, scrolling, system WebKit memory and animation frame times need measurement on the target Mac.

## Run on the target Mac

Use the existing verified rehearsal working folder and the project’s Intel macOS 13-compatible developer tools. From the extracted `LifeX-Engineering` directory run

```sh
bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command
```

The script prints the local app bundle path. Use `LIFEX_STAGE_DIR` and the launch steps in `docs/INSTALL_AND_ROLLBACK.md`. The app reads the existing rehearsal marker and manifest. Node, Python, Chromium and their test libraries are development tools only. The running colour studio requires the Apple system frameworks and bundled resources. No account, API key or external AI service is required.

For on-device acceptance, open **STYLE X → Colour studio**, save an outfit and a private test portrait, quit and reopen using the same stage. Check the saved items, shared LOOKS X frame recommendations, native export/import, glass, Reduce Motion and scrolling with Activity Monitor on the target hardware. A display profile, Night Shift, ambient light, filters and camera processing can affect perceived colours. Analyses remain editable estimates.

## Files changed relative to the Phase 02 checkpoint

Native paths below are relative to `NativeRehearsal/ClassPilotPro/`.

| Paths | Change |
| --- | --- |
| `Build-Rehearsal.command`, `ClassPilotPro.xcodeproj/project.pbxproj` | Include the new Swift sources and local WebKit resources. |
| `Features/StyleX/StyleWorkbench.swift`, `ColourWorkspace.swift` in the same directory | Workbench route and native host, local actions, appearance and permission-scoped photo access. |
| `Features/StyleX/StyleDashboard.swift`, `LooksSession.swift`, `AppearanceStudios.swift`, `ReferencePlate.swift` | Shared backup actions, photo access and eyewear finishes. |
| `Features/StyleX/Core/StyleProfile.swift`, `ColourRecords.swift`, `LooksRecords.swift`, `LooksStore.swift` | Shared profile defaults and observations, validated notebook records, transactional image references and backup inclusion. |
| `ColourStudio/index.html`, `studio.css`, `catalogue.js`, `engine.js`, `studio.js`, `colourViews.js`, `wardrobeViews.js`, `studioActions.js` | All local screen, illustration, interaction and recommendation resources. |
| `Tests/StyleXCoreTests/PhaseThreeTests.swift`, `StyleProfileTests.swift` | Portable regression coverage and the requested five-style default. |
| `tools/ColourBrowserFixture.swift`, `tools/test_colour_engine.js`, `tools/test_colour_ui.py` | Reproducible engine and browser checks against Swift persistence. |
| `README.md`, `docs/STYLE_X_PHASE_03.md`, three `docs/STYLE-X-Phase-03-*.png` images, `checkpoint/LIFE-X-before-Phase-03.zip` | Phase entry, completion report, interface captures and recoverable source. |

To rerun the portable suites, use `swift test` at the package root and inside `BaselineTests`, `python3 -m unittest -v test_stage.py` in `tools`, and `node --test tools/test_colour_engine.js` at the root. For the UI test on a Mac with Playwright, Chromium and Pillow installed, compile the test transport and run

```sh
xcrun swiftc -swift-version 5 -lsqlite3 NativeRehearsal/ClassPilotPro/Features/StyleX/Core/*.swift tools/ColourBrowserFixture.swift -o /tmp/ColourBrowserFixture
python3 tools/test_colour_ui.py /tmp/ColourBrowserFixture /tmp/lifex-colour-screens
```

The browser harness accepts the Chromium executable path through `CHROMIUM`. It creates its own temporary store and synthetic photograph. The release scope ends with Phase 03 source and test evidence.
