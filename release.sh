#!/bin/bash
# Build both local release ZIPs on Apple Silicon. Godot 4.8 standard and its
# matching export templates must be installed for the invoking account.
set -euo pipefail
cd "$(dirname "$0")"
GODOT="${GODOT:-godot}"
case "$("$GODOT" --version)" in
  4.8.stable.*|4.8.0.stable.*) ;;
  *) printf '%s\n' "Use Godot 4.8 stable." >&2; exit 2 ;;
esac
mkdir -p "${1:-exports}"
out=$(cd "${1:-exports}" && pwd)
temp=$(mktemp -d "${TMPDIR:-/tmp}/factory-package.XXXXXXXX")
trap 'rm -rf "$temp"' EXIT
name=HauntedChristmasFactory
mac="$temp/mac"
win="$temp/win"
mkdir -p "$mac" "$win"
check() {
  local label=$1
  shift
  local logfile="$temp/$label.log"
  "$@" > "$logfile" 2>&1 || { cat "$logfile"; return 1; }
  # A sandboxed macOS account may report unavailable system CA certificates
  # during engine initialization. All files used by the game are local.
  if grep -E 'SCRIPT ERROR|ERROR:|^FAIL' "$logfile" | grep -v 'Condition "ret != noErr"'; then
    cat "$logfile"; return 1
  fi
  echo "Passed $label"
}
check import "$GODOT" --headless --path . --import
check mac "$GODOT" --headless --path . --export-release Mac "$mac/$name.app"
check windows "$GODOT" --headless --path . --export-release Windows "$win/$name.exe"
for target in mac windows; do
  for table in data/*.json; do
    grep -Fq "res://$table" "$temp/$target.log" || { echo "Missing $table in $target"; exit 1; }
  done
  if grep -E 'Storing File: res://(tests|docs)/' "$temp/$target.log"; then
    echo "Development files in $target package"; exit 1
  fi
done
codesign --verify --deep --strict "$mac/$name.app"
test -s "$win/$name.pck"
file "$win/$name.exe" | grep -Eq 'PE32.*GUI.*x86-64'
exe="$mac/$name.app/Contents/MacOS/The Haunted Christmas Factory"
file "$exe" | grep -Fq 'arm64'
check smoke "$exe" --headless --quit-after 5
# Run the Windows data pack on the build host as a content check.
# The Windows executable still needs a native Windows test.
check windows-pack "$GODOT" --headless --main-pack "$win/$name.pck" --quit-after 5
check mac-journey "$exe" --headless --quit-after 300 -- --factory-test
check windows-pack-journey "$GODOT" --headless --main-pack "$win/$name.pck" --quit-after 300 -- --factory-test
for journey in mac-journey windows-pack-journey; do
  grep -F "PASS New Game to credits" "$temp/$journey.log" || { cat "$temp/$journey.log"; exit 1; }
done
for folder in "$mac" "$win"; do
  cp docs/INSTALL.txt docs/ENGINE-NOTICES.txt "$folder/"
  if [ -f docs/ASSETS.md ]; then cp docs/ASSETS.md "$folder/"; fi
done
(cd "$mac" && /usr/bin/zip -q -r "$temp/$name-macOS.zip" .)
(cd "$win" && /usr/bin/zip -q -r "$temp/$name-Windows.zip" .)
for platform in macOS Windows; do
  archive="$name-$platform.zip"
  /usr/bin/unzip -tq "$temp/$archive"
  mv -f "$temp/$archive" "$out/$archive"
  echo "Built $out/$archive"
done
