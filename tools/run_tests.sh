#!/bin/sh
# Runs the automated test suite headless.
#   tools/run_tests.sh                 fast deterministic run (--fixed-fps 60), full suite
#   tools/run_tests.sh --realtime      real-time run (wall-clock timings meaningful)
#   tools/run_tests.sh -- --suite=physics --test=apex
#   tools/run_tests.sh -- --level=006-010            content filters (see tests/qa_filter.gd):
#   tools/run_tests.sh -- --batch=2 --trap=pickup    stage loops and trap tests narrow, the
#   tools/run_tests.sh -- --world=01                 shared-engine suites always run in full
#   tools/run_tests.sh -- --level=006 --list=1       print the plan, run nothing
# Report: tests/output/report.json (or --out=NAME → tests/output/NAME.json) with a status per test
# (pass / fail / skip / timeout / not_run), per-suite times and SLOW / LONG warnings.
# TEST_TIMEOUT (seconds, default 900) bounds the run: the runner stops itself 30 s before it,
# marks the running test TIMEOUT and the rest NOT RUN, and still writes the report. The shell
# timeout stays as a backstop and then prints the test that was in progress.
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-godot}"
FIXED="--fixed-fps 60"; MODE="--mode=fixed"
if [ "$1" = "--realtime" ]; then FIXED=""; MODE="--mode=realtime"; shift; fi
[ "$1" = "--" ] && shift
LIMIT="${TEST_TIMEOUT:-900}"
INNER=$((LIMIT > 60 ? LIMIT - 30 : LIMIT))
OUT=report
for a in "$@"; do case "$a" in --out=*) OUT="${a#--out=}";; esac; done
"$GODOT" --headless --path . --import >/dev/null 2>&1
timeout "$LIMIT" "$GODOT" --headless --path . res://tests/test_main.tscn $FIXED -- $MODE --time-limit="$INNER" "$@"
CODE=$?
if [ "$CODE" -eq 124 ]; then
	echo "TIMEOUT: the run was killed after ${LIMIT} s. The report may be missing; in progress:"
	cat "tests/output/${OUT}.progress.json" 2>/dev/null || echo "(no progress file)"
	echo
fi
exit "$CODE"
