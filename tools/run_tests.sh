#!/bin/sh
# Runs the automated test suite headless.
#   tools/run_tests.sh                 fast deterministic run (--fixed-fps 60)
#   tools/run_tests.sh --realtime      real-time run (wall-clock timings meaningful)
#   tools/run_tests.sh -- --suite=physics --test=apex
# Report: tests/output/report.json (or --out=NAME → tests/output/NAME.json)
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-godot}"
FIXED="--fixed-fps 60"; MODE="--mode=fixed"
if [ "$1" = "--realtime" ]; then FIXED=""; MODE="--mode=realtime"; shift; fi
[ "$1" = "--" ] && shift
"$GODOT" --headless --path . --import >/dev/null 2>&1
timeout "${TEST_TIMEOUT:-900}" "$GODOT" --headless --path . res://tests/test_main.tscn $FIXED -- $MODE "$@"
