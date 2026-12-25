#!/usr/bin/env python3
"""Batch report generator (Phase 4.2.1 M4): the numbers in BATCH_NN.md come from the spec and the runs.

    python3 tools/levels/batch_report.py 6-10 --doc docs/BATCH_02.md [--report tests/output/X.json] [--check]

Fills the sections between generated markers of the doc (creates it from docs/templates/BATCH_NN.md
when it does not exist; hand-written sections outside the markers are never touched):

    <!-- generated:begin NAME -->  ...  <!-- generated:end NAME -->

    overview     per level: name, reference, goal; per stage: tier, par, deaths, bot clear, narrowest
                 take-off window, R/A count, wrong routes
    mapping      per stage R/A table (spec "map") and "why harder"
    routes       solution and wrong routes (spec "solution" / "wrong", checked by suite 19)
    evidence     test run (a full fixed-step report from tests/output), device replay
                 (tests/output/device_play_*.json), validator INFO/WARNING findings
    feasibility  tools/levels/feasibility_probe.gd results (tests/output/feas/lNNN.json): report only

Sources: tools/levels/batch*/lNNN.py (through build_batch01.load_spec), qa/levels/lNNN.json,
tests/output/*.json. --check rebuilds the sections and exits 1 if the doc differs (no write).
No coordinate or test count is typed by hand: edit the spec or rerun the tests, then regenerate.
"""
import glob
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import build_batch01 as gen  # noqa: E402

OUT = os.path.join(ROOT, "tests", "output")
TEMPLATE = os.path.join(ROOT, "docs", "templates", "BATCH_NN.md")
SECTIONS = ("overview", "mapping", "routes", "evidence", "feasibility")


def levels_of(arg):
    a, _, b = arg.partition("-")
    return list(range(int(a), int(b or a) + 1))


def cell(s):
    return str(s).replace("|", "\\|").replace("\n", " ")


def load_json(path):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def latest_full_report(explicit=None):
    """The newest complete, unfiltered fixed-step test report (or --report)."""
    if explicit:
        return explicit, load_json(explicit)
    best = None
    for p in glob.glob(os.path.join(OUT, "*.json")):
        d = load_json(p) if os.path.getsize(p) > 100_000 else None
        if not d or "summary" not in d:
            continue
        s, e = d["summary"], d.get("environment", {})
        if s.get("complete") and str(s.get("filter", "")).startswith("none") and not e.get("realtime"):
            if best is None or e.get("date", "") > best[1]["environment"].get("date", ""):
                best = (p, d)
    return best or (None, None)


def windows(report, sid):
    """Narrowest take-off window (frames) of a stage from suite 19 metrics."""
    if not report:
        return None
    vals = [v for k, v in report["metrics"].items()
            if k.startswith("19_gameplay_bot.%s_takeoff" % sid) and k.endswith("_window_f")]
    return min(vals) if vals else None


def metric(report, key):
    return report["metrics"].get(key) if report else None


def device_results(levels):
    out = {}
    for p in sorted(glob.glob(os.path.join(OUT, "device_play_*.json")), key=os.path.getmtime):
        d = load_json(p)
        for r in (d or {}).get("results", []):
            lv = int(str(r.get("stage", "0·0")).split("·")[0])
            if lv in levels:
                out[r["stage"]] = dict(r, file=os.path.basename(p), date=d.get("date", ""))
    return out


def validator_findings(levels):
    """INFO / WARNING findings of the validator (godot headless, a few seconds)."""
    path = os.path.join(OUT, "batch_report_validation.json")
    cmd = ["godot", "--headless", "--path", ROOT, "res://tools/levels/validate_levels.tscn", "--", "--json=" + path]
    try:
        subprocess.run(cmd, capture_output=True, timeout=300)
    except (OSError, subprocess.TimeoutExpired):
        return None
    d = load_json(path)
    if d is None:
        return None
    return [i for i in d["issues"] if i["level"] in levels]


def stage_id(n, i):
    return "%03d·%d" % (n, i)


# ---- sections ----------------------------------------------------------------------------------

def sec_overview(levels, specs, report):
    L = ["| Level | Name | Reference | Goal |", "|---|---|---|---|"]
    for n in levels:
        lv = specs[n].LEVEL
        L.append("| %03d | %s | %s | %s |" % (n, cell(lv.get("name", "")), cell(lv.get("reference", "")), cell(lv.get("goal", ""))))
    L += ["", "| Stage | Name | Tier | Par (s) | Deaths exp. | Bot clear (s) | Narrowest window (f) | R | A / O | Wrong routes |",
          "|---|---|---|---|---|---|---|---|---|---|"]
    for n in levels:
        for i, st in enumerate(specs[n].STAGES, 1):
            d = st["def"]
            sid = "l%03d_s%02d" % (n, i)
            mp = st.get("map", [])
            nr = sum(1 for m in mp if m[0].startswith("R"))
            na = sum(1 for m in mp if m[0].startswith(("A", "O")))     # Batch 17: O rows = our own rules (no reference)
            clear = metric(report, "19_gameplay_bot.%s_clear_s" % sid)
            w = windows(report, sid)
            dr = d.get("deaths", ("", ""))
            L.append("| %s | %s | D%s | %s | %s–%s | %s | %s | %s | %s | %d |" % (
                stage_id(n, i), cell(st.get("name", "")), d.get("difficulty", "?"), d.get("par", ""), dr[0], dr[1],
                "%.2f" % clear if isinstance(clear, (int, float)) else "–", w if w is not None else "–",
                nr if mp else "–", na if mp else "–", len(st.get("wrong", []))))
    return L


def sec_mapping(levels, specs, report):
    L = []
    for n in levels:
        for i, st in enumerate(specs[n].STAGES, 1):
            mp = st.get("map")
            if not mp:
                continue
            L += ["#### %s · %s" % (stage_id(n, i), st.get("name", "")), ""]
            if st.get("why"):
                L += ["Why harder: " + st["why"], ""]
            L += ["| ID | Reference logic / addition | Nodes | Status |", "|---|---|---|---|"]
            for m in mp:
                L.append("| %s | %s | %s | %s |" % (m[0], cell(m[1]), cell(", ".join(m[2])), cell(m[3])))
            L.append("")
    return L[:-1] if L else ["(no stage of these levels has a map: Reference-first starts at Level 006)"]


def sec_routes(levels, specs, report):
    L = []
    for n in levels:
        for i, st in enumerate(specs[n].STAGES, 1):
            sol = st["def"].get("solution", [])
            L += ["#### %s · %s" % (stage_id(n, i), st.get("name", "")), "",
                  "Solution: `%s`" % " · ".join(sol), ""]
            wr = st.get("wrong", [])
            if wr:
                L += ["| Wrong route (must die, suite 19) | Traps that must fire |", "|---|---|"]
                for w in wr:
                    kind = {"falls": " (falls back)", "after": " (in the life after a death)"}.get(w[3], "") if len(w) > 3 else ""      # Batch 16 / 20
                    L.append("| %s%s | %s |" % (cell(w[0]), kind, cell(", ".join(w[2]) if len(w) > 2 else "") or "–"))      # a route may name no trap
                L.append("")
    return L[:-1]


def sec_evidence(levels, specs, report, report_path, device, findings):
    L = []
    if report:
        s, e = report["summary"], report["environment"]
        L += ["Test run: `%s` · %s · Godot %s · %s tests · %s checks · %s failed · %s skipped · %.1f s · scope %s" % (
            os.path.relpath(report_path, ROOT), e.get("date", ""), e.get("engine", ""), s["tests"], s["checks"],
            s["failed"], s["skip"], s["wall_ms"] / 1000.0, s.get("scope", "?")), ""]
    else:
        L += ["Test run: none found (run `python3 tools/qa_scope.py batch`).", ""]
    if device:
        files = sorted({r["file"] for r in device.values()})
        ok = sum(1 for r in device.values() if r.get("cleared") and r.get("deaths", 0) == 0)
        fps = [r["avg_fps"] for r in device.values() if "avg_fps" in r]
        L += ["Device replay (state-based, `qa_app.py play`): %d/%d stages cleared first try, 0 time stretch, avg FPS %.1f–%.1f (%s)" % (
            ok, len(device), min(fps), max(fps), ", ".join(files)), ""]
    else:
        L += ["Device replay: none found (`python3 tools/android/qa_app.py play A-B`).", ""]
    if findings is None:
        L.append("Validator: not run (godot not found).")
    else:
        bad = [f for f in findings if f["severity"] == "error"]
        warn = [f for f in findings if f["severity"] == "warning"]
        info = [f for f in findings if f["severity"] == "info"]
        L.append("Validator: %d errors · %d warnings · %d info (report-only)" % (len(bad), len(warn), len(info)))
        if findings:
            L += ["", "| Stage | Code | Severity | Message |", "|---|---|---|---|"]
            for f in findings:
                L.append("| %s | %s | %s | %s |" % (f["stage"], f["code"], f["severity"], cell(f["message"])))
    return L


def sec_feasibility(levels, specs, report):
    L = ["Report only (`tools/levels/feasibility_probe.gd`): after each step where Nib stands, *pause* = stop 2 s and finish "
         "the script, *run* = hold toward the exit. stuck = the scripted rest no longer clears (a timed-script desync or a "
         "softlock: a human checks which); blocked = alive at a wall (informational); bypass = a run-on clears while the "
         "skipped steps still held a jump / wait / aim.", "",
         "| Stage | Probes | Pause: cleared / died / stuck | Run: died / blocked / cleared | Findings |", "|---|---|---|---|---|"]
    missing = []
    for n in levels:
        d = load_json(os.path.join(OUT, "feas", "l%03d.json" % n))
        if not d:
            missing.append("%03d" % n)
            continue
        for st in d["stages"]:
            pr = st["probes"]
            pc = lambda k, v: sum(1 for p in pr if p[k] == v)  # noqa: E731
            stuck = ["%d '%s'" % (p["after_step"], p["step"]) for p in pr if p["pause"] == "stuck"]
            notes = (["pause-stuck after step " + ", ".join(stuck)] if stuck else []) + ["BYPASS " + s for s in st["bypass"]]
            sid = st["stage"]
            L.append("| %s·%d | %d | %d / %d / %d | %d / %d / %d | %s |" % (
                sid[1:4], int(sid[-2:]), len(pr), pc("pause", "cleared"), pc("pause", "died"), pc("pause", "stuck"),
                pc("run", "died"), pc("run", "blocked"), pc("run", "cleared"), cell("<br>".join(notes)) or "–"))
    if missing:
        L += ["", "Not probed yet: " + ", ".join(missing)]
    return L


# ---- doc ---------------------------------------------------------------------------------------

def render(levels, report_arg=None, with_validator=True):
    specs = {n: gen.load_spec(n) for n in levels}
    for n in levels:   # the qa sidecar must match the spec (the generator writes both)
        qa = load_json(os.path.join(ROOT, "qa", "levels", "l%03d.json" % n))
        if qa is not None:
            for st, q in zip(specs[n].STAGES, qa["stages"]):
                if list(st["def"].get("solution", [])) != q["solution"] or len(st.get("wrong", [])) != len(q["wrong"]):
                    sys.exit("qa/levels/l%03d.json is stale: run build_batch01.py %d" % (n, n))
    rpath, report = latest_full_report(report_arg)
    out = {
        "overview": sec_overview(levels, specs, report),
        "mapping": sec_mapping(levels, specs, report),
        "routes": sec_routes(levels, specs, report),
        "evidence": sec_evidence(levels, specs, report, rpath, device_results(levels),
                                 validator_findings(levels) if with_validator else None),
        "feasibility": sec_feasibility(levels, specs, report),
    }
    return {k: "\n".join(v) for k, v in out.items()}


def fill(doc, sections):
    for name, body in sections.items():
        pat = re.compile(r"(<!-- generated:begin %s -->\n)(?:.*?\n)?(<!-- generated:end %s -->)" % (name, name), re.S)
        if not pat.search(doc):
            raise SystemExit("marker '%s' missing in the doc" % name)
        doc = pat.sub(lambda m: m.group(1) + body + "\n" + m.group(2), doc)
    return doc


def main(argv):
    if not argv or argv[0].startswith("-"):
        print(__doc__)
        return 2
    levels = levels_of(argv[0])
    doc_path = os.path.join(ROOT, argv[argv.index("--doc") + 1]) if "--doc" in argv else None
    report_arg = argv[argv.index("--report") + 1] if "--report" in argv else None
    sections = render(levels, report_arg)
    if not doc_path:
        for k in SECTIONS:
            print("<!-- %s -->\n%s\n" % (k, sections[k]))
        return 0
    if os.path.exists(doc_path):
        old = open(doc_path).read()
    else:
        old = open(TEMPLATE).read().replace("NN", "%02d" % ((levels[0] - 1) // 5 + 1)).replace(
            "LEVELS", "%03d–%03d" % (levels[0], levels[-1]))
    new = fill(old, sections)
    if "--check" in argv:
        if new != old:
            print("DIFFERS %s: regenerate with batch_report.py" % os.path.relpath(doc_path, ROOT))
            return 1
        print("check: %s matches the spec and the runs" % os.path.relpath(doc_path, ROOT))
        return 0
    with open(doc_path, "w") as f:
        f.write(new)
    print("wrote %s (%s)" % (os.path.relpath(doc_path, ROOT), ", ".join(SECTIONS)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
