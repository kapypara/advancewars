#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXE="${1:-$ROOT/zig-out/bin/awre}"
ROM="${2:-$ROOT/game/aw.gba}"
LOG="$ROOT/scratch/vs_conformance.log"

if [[ ! -e "$EXE" ]]; then
    echo "vs_conformance: skipped -- needs the build at $EXE"
    exit 0
fi
if [[ ! -e "$ROM" ]]; then
    echo "vs_conformance: skipped -- needs the ROM at $ROM"
    exit 0
fi

mkdir -p "$ROOT/scratch"
ROM_ABS="$(cd "$(dirname "$ROM")" && pwd)/$(basename "$ROM")"
TMP_ROM="$ROOT/scratch/vs_conformance.gba"
TMP_SAV="$ROOT/scratch/vs_conformance.sav"

cleanup() {
    rm -f "$TMP_ROM" "$TMP_SAV"
}
trap cleanup EXIT

rm -f "$TMP_ROM" "$TMP_SAV"
ln -s "$ROM_ABS" "$TMP_ROM"

cd "$ROOT"
rc=0
GBA_VALIDATE=3 GBA_VALIDATE_FROM=5450 GBA_VALIDATE_DEADLINE_FRAMES=32 timeout 1800 \
    "$EXE" "$TMP_ROM" --headless --frames 6300 --log-every 50 --input "$ROOT/replays/vs_setup.txt" >"$LOG" 2>&1 || rc=$?
if [[ $rc -eq 124 ]]; then
    echo "vs_conformance: FAIL -- run timed out"
    exit 1
fi

summary="$(grep -oE 'validate: [0-9]+/[0-9]+ functions agree' "$LOG" | head -n 1 || true)"
if [[ $rc -ne 0 || -z "$summary" ]]; then
    echo "vs_conformance: FAIL -- run exited $rc without a result (see scratch/vs_conformance.log)"
    exit 1
fi

counts="${summary#validate: }"
counts="${counts% functions agree}"
passed="${counts%/*}"
total="${counts#*/}"
full_line="$(grep -E '^validate: [0-9]+/[0-9]+ functions agree' "$LOG" | head -n 1)"

echo "vs_conformance: ${full_line#validate: } (details: scratch/vs_conformance.log)"
grep '^VALIDATE ' "$LOG" | sed 's/^/  /' || true

if [[ "$passed" -ne "$total" ]]; then
    echo "vs_conformance: FAIL -- $((total - passed)) function(s) failed conformance"
    exit 1
fi

if grep -q 'skipped by deadline' "$LOG"; then
    echo "vs_conformance: FAIL -- long menu init function skipped by deadline"
    exit 1
fi

for fr in 5900 5950 6100; do
    if ! grep -q "\[frame ${fr}\] .*BLDCNT=0x1D42" "$LOG"; then
        echo "vs_conformance: FAIL -- expected BLDCNT=0x1D42 on frame ${fr} (TEAMS/RULES alpha blend)"
        exit 1
    fi
done
