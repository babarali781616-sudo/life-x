#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ "$(uname -s)" == Darwin ]] || { echo 'macOS required'; exit 1; }
[[ "$(uname -m)" == x86_64 ]] || { echo 'This rehearsal build targets Intel macOS'; exit 1; }
sw_vers
xcode-select -p
xcrun swiftc --version
sdk="$(xcrun --sdk macosx --show-sdk-path)"
[[ -d "$sdk/System/Library/Frameworks/SwiftUI.framework" && -d "$sdk/System/Library/Frameworks/Charts.framework" ]] || { echo 'Compatible macOS 13+ SDK with SwiftUI and Charts required. No tools installed automatically.'; exit 1; }
# Use the original verified source-based build approach. Never install to Applications.
output="$(mktemp -d "$PWD/rehearsal-build.XXXXXXXX")"
bundle="$output/LIFE X Rehearsal.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
cp InstallSupport/Info.plist "$bundle/Contents/Info.plist"
cp InstallSupport/AppIcon.icns "$bundle/Contents/Resources/AppIcon.icns"
cp -R ColourStudio "$bundle/Contents/Resources/ColourStudio"
sources=()
while IFS= read -r -d '' f; do sources+=("$f"); done < <(find App DesignSystem Models Persistence Features Services -name '*.swift' -type f -print0)
xcrun --sdk macosx swiftc -parse-as-library -swift-version 5 -module-name ClassPilotPro -target x86_64-apple-macosx13.0 -sdk "$sdk" -lsqlite3 -O "${sources[@]}" -o "$bundle/Contents/MacOS/LIFE X Rehearsal"
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"
file "$bundle/Contents/MacOS/LIFE X Rehearsal"
/usr/bin/lipo -verify_arch x86_64 "$bundle/Contents/MacOS/LIFE X Rehearsal"
echo "Built rehearsal only: $bundle"
echo 'Not installed or launched. Do not copy into Applications.'
