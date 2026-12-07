#!/bin/bash
# Read-only; no installation, application launch, database reads, or settings changes.
set -u
[[ "$(uname -s)" == Darwin ]] || { echo 'Run on the target Mac.'; exit 1; }
echo '=== OS and toolchain ==='
sw_vers; uname -m; xcode-select -p; xcodebuild -version; xcrun swiftc --version
xcrun --sdk macosx --show-sdk-path
echo '=== Installed bundles at common locations ==='
for directory in /Applications "$HOME/Applications"; do
  for name in 'ClassPilot Pro' 'Discipline X' 'Lift X'; do
    app="$directory/$name.app"
    [[ -d "$app" ]] || continue
    echo "Bundle: $app"
    for key in CFBundleIdentifier CFBundleVersion CFBundleShortVersionString CFBundleExecutable LSMinimumSystemVersion; do
      printf '%s: ' "$key"; /usr/libexec/PlistBuddy -c "Print :$key" "$app/Contents/Info.plist" 2>/dev/null || echo '(not present)'
    done
    codesign -dv --verbose=2 "$app" 2>&1
    codesign -d --entitlements :- "$app" 2>&1
  done
done
echo '=== Expected database locations from recovered source (not inferred as installed) ==='
for file in "$HOME/Library/Application Support/ClassPilot Pro/ClassPilot.sqlite" "$HOME/Library/Application Support/BabarSuite/BabarSuite.sqlite"; do
  if [[ -f "$file" ]]; then
    stat -f '%N size=%z bytes mode=%Sp' "$file"
    for ext in -wal -shm; do [[ ! -e "$file$ext" ]] || stat -f '%N size=%z bytes mode=%Sp' "$file$ext"; done
  else echo "Not found: $file"; fi
done
echo 'Discovery complete. No databases opened. Review output before sharing; it can contain your username and signing metadata.'
