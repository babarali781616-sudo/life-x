# LIFE X — Glass Studio edition (source rehearsal)
Date: 2026-12-05

This is an appearance-only extension of the recovered November 26 LIFE X engineering rehearsal, NOT an update to your currently installed application. The prior package's incomplete functionality and release gates still apply. No production files, user records, storage schemas, migration implementation, original source archive, application identity, or dependencies have been changed.

## What's included
- Dark translucent gradient backdrop, rounded glass panels, floating sidebar/header, fine gradient rim highlights, translucent fields/menus, rounded buttons, cards and metrics.
- Shared design treatment in the workspace and the Discipline X and Lift X modules. Standard macOS controls, system menus, native charts and some legacy surfaces keep their native semantics; not every individual system control is custom-drawn.
- Settings → Glass Studio: glass intensity (0–100%), edge reflections (0–100%), corner radius (4–32 pt), spring/jiggle (0–100%), and rendering quality (Eco / Balanced / Rich). Values persist in the rehearsal's defaults; changing appearance does not write record databases.
- Balanced: material on larger surfaces and a gradient simulation for most individual cards; Eco: no material blur; Rich: material blur on individual glass surfaces. No continuous animation loop or per-frame timer is introduced.
- Navigation and common buttons squash slightly when pressed and spring back. Glass Studio contains a draggable material sample which follows bounded pointer movement, stretches, rotates and springs back on release, plus a keyboard-accessible Test spring button. Functional dashboard cards do not become reorderable and their clicks, record actions and scroll gestures are retained.
- System Reduce Motion and Reduce Transparency are respected by the new effects. The original dark theme is retained.

## Recommended starting settings for Intel Ventura
Glass 68% · edge 60% · radius 20 pt · spring 45% · Balanced. If UI feels slow, use Eco and/or lower glass and motion. Rich is a visual-quality mode which can require more GPU work. Actual frame rate, memory and battery use are not measured here.

These effects are a custom design inspired by modern translucent interfaces, not Apple's actual newer liquid-glass implementation or a pixel-identical iOS interface. They use ordinary SwiftUI shapes, materials, gradients and spring animation.

## Build on your Mac
Read INSTALL_AND_ROLLBACK.md first. Extract the ZIP into a new location, then from the extracted LifeX-Engineering folder run:

    bash NativeRehearsal/ClassPilotPro/Build-Rehearsal.command

The script requires an Intel Mac with a compatible Apple SDK. It prints the path of a newly built rehearsal app, without installing or launching it. Only use the isolated rehearsal launch procedure from INSTALL_AND_ROLLBACK.md after making and verifying safe private copies. Do not replace your installed LIFE X or ClassPilot Pro with the rehearsal.

If your current LIFE X project is newer than the November 26 archive, apply this source design-system change to that current project instead of replacing all of your source with the earlier copy. Reconcile current UI and build locally using the latest version of your own project.

## Verification
- 8 existing SwiftUI presentation files changed; no storage, services, data models, baseline source archives, existing tests or build scripts changed in comparison against the input ZIP.
- All 7 existing Python staging safety tests passed on synthetic databases on this host.
- Native Swift compiler/Apple SDK are absent on this host. Native Swift type checking, xcodebuild, interactive settings testing, visual review and Intel macOS performance benchmarks have NOT been completed.
- Before any production release: build on macOS; test all sliders at both endpoints; change values and restart; test drag and cancel, keyboard interaction and reduced motion/transparency; measure scrolling on a large dataset in each quality mode; test every module and save/edit/delete only with staged data; verify backup and rollback.

## Prompt for integrating into a newer local LIFE X project
Apply the Glass Studio appearance-only upgrade to my EXISTING LIFE X macOS SwiftUI project, using the attached rehearsal as a reference. Inspect the current source first and preserve all current functionality, app identity, user records, storage paths, schemas, preferences, modules and backups. Do not replace it with the old project. Create a reversible source change. Implement a shared translucent glass design system for every screen, navigation, panels, buttons, dialogs, cards and controls while retaining native semantics where needed. Integrate live, persistent sliders for glass intensity, edge reflection, corner radius and spring/jiggle strength plus Eco/Balanced/Rich quality and reset; include a draggable elastic preview and restrained press/hover spring on interactive controls. Use original styling and SwiftUI/AppKit APIs compatible with my Intel MacBook Pro 2017 and macOS Ventura 13.7.8. No newer OS-only API without a compatible fallback, no unnecessary dependencies or continuous animation loops. Respect Reduce Motion and Reduce Transparency, preserve text contrast and keyboard navigation. Keep drag effects off functional cards unless they already support dragging. Build using my local Apple toolchain, test every module on isolated copies/synthetic data, report benchmark results honestly, and never overwrite the installed app or real data before backup, verification and my approval.
