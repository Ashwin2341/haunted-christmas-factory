#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
logs="$(mktemp -d "${TMPDIR:-/tmp}/vale-checks.XXXXXXXX")"
trap 'rm -rf "$logs"' EXIT
check() {
  local id="$1" path="$logs/$1.log"
  shift
  "$GODOT" --headless --path . "$@" > "$path" 2>&1 || { cat "$path"; return 1; }
  if grep -E 'SCRIPT ERROR|ERROR:|^FAIL' "$path" | grep -v 'Condition "ret != noErr"'; then
    cat "$path"; return 1
  fi
  if [[ "$id" == import ]]; then return 0; fi
  grep -q '^PASS' "$path" || { cat "$path"; return 1; }
  echo "Passed $id"
  if [[ "$id" == profile || "$id" == journey ]]; then
    grep -E '^(PASS|Arrived|Boss HP|Wall time)| ticks=' "$path"
  fi
}
python3 tests/check.py
check import --import
for id in run play test_art test_controls test_ui test_hands test_models test_audio regression profile; do
  check "$id" --quit-after 300 --script "tests/$id.gd"
done
check journey --quit-after 300 -- --factory-test
