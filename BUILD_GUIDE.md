# Build and verification guide

## Requirements

The target is an Intel x86_64 MacBook Pro 13-inch, 2017, running macOS Ventura 13.7.8 with 8 GB RAM. The native target declares macOS 13 and Swift 5 language mode. Build with Xcode and the macOS 13 SDK available on that Mac. Linux checks cannot link Apple frameworks or validate the target UI.

## Portable checks on the engineering host

From the project root:

```sh
swift test
swift test --package-path BaselineTests
node --test tools/test_*_engine.js
python3 tools/test_stage.py
python3 tools/test_colour_ui.py
python3 tools/test_wardrobe_ui.py
python3 tools/test_stylist_ui.py
python3 tools/test_seasonal_ui.py
python3 tools/test_radar_ui.py
python3 tools/test_shopping_ui.py
```

The fixture UI scripts require Python Playwright, Pillow and Chromium and accept the compiled `ColourBrowserFixture` binary plus an output screenshot folder. Phase 08’s exact Linux fixture command at handover was:

```sh
bash work/p6-compile.sh ColourBrowserFixture shop-fixture
python3 tools/test_shopping_ui.py work/shop-fixture work/p8-ship-shots
```

These checks exercise local browser fixtures and a temporary SQLite store. They do not substitute for a native macOS build.

## Native rehearsal build on the Mac

From project root:

```sh
bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command
```

The script checks macOS and x86_64, invokes the Apple SDK compiler with `-target x86_64-apple-macosx13.0`, builds a separately named rehearsal app into a new `rehearsal-build.*` directory, applies ad-hoc signing, and checks architecture. It does not install or launch the app. Inspect and retain the full log.

For an Xcode build, open `NativeRehearsal/ClassPilotPro/ClassPilotPro.xcodeproj`, select the shared app scheme and inspect signing, target and deployment settings before building. Project-source configuration has not been verified with Xcode here.

To run rehearsal, stage verified copies first, then set `LIFEX_STAGE_DIR` to the generated staging `working` folder and launch the rehearsal executable from its generated app bundle. Follow `docs/INSTALL_AND_ROLLBACK.md`. Never use the rehearsal executable against production records.

## DMG and signing

No final DMG is present. Package only after completing Mac acceptance, data recovery testing and the requested product milestones. A locally ad-hoc-signed rehearsal app is not equivalent to Developer ID distribution. For distribution outside a controlled local test, configure an Apple Developer ID Application identity, hardened runtime and required entitlements, sign nested code, notarize through Apple, staple the notarization ticket, create a read-only or compressed DMG, then verify its signature, notarization and x86_64 executable. Credentials must be supplied locally and never committed.

A generic packaging outline after a verified release build is:

```sh
codesign --force --options runtime --timestamp --sign "$DEVELOPER_ID_APP" "LIFE X.app"
codesign --verify --deep --strict --verbose=2 "LIFE X.app"
hdiutil create -volname "LIFE X" -srcfolder "LIFE X.app" -ov -format UDZO "LIFE-X-Intel.dmg"
xcrun notarytool submit "LIFE-X-Intel.dmg" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "LIFE-X-Intel.dmg"
xcrun stapler validate "LIFE-X-Intel.dmg"
hdiutil verify "LIFE-X-Intel.dmg"
```

Use the owner’s configured credentials and chosen distribution process. Notarization and DMG generation have not been run.
