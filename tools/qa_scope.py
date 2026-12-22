#!/usr/bin/env python3
"""QA scopes (Phase 4.2.1 M2): run the smallest test set that is proven safe, else the full one.

  python3 -I tools/qa_scope.py stage 9 2,3     # content suites for 009·2 and 009·3
  python3 -I tools/qa_scope.py level 9         # content + component suites for Level 009
  python3 -I tools/qa_scope.py batch           # full fixed regression + spec check (always everything)
  add --dry to print the decision only; --force to run even when the scope is already green

How the decision is made:
- Changed files = commits since the last green FULL run on this machine (tests/output/qa_scope_state.json,
  git-ignored) + staged, unstaged and untracked files.
- CONTENT files are only the level data: tools/levels/batchNN/lNNN.py, scenes/stages/lNNN/*,
  data/levels/lNNN.tres, qa/levels/lNNN.json; docs/, design/, *.md and the host-side Python tools no Godot
  test loads (this tool, tools/android/*.py, pencil_export.py, batch_report.py) are not test inputs.
- ANY other change (core/, traps/, player/, autoload/, ui/, scenes/ outside stages, project.godot, the
  generator, the validator, the bot, the test runner, a suite, a tool, an asset...) means the impact on the
  shared engine is not proven, and the run becomes the full fixed regression (scope batch).
- Files that were uncommitted during the last green full run and are byte-identical now count as verified.
- The full regression runs in parallel shards (run_sharded): every suite and test exactly as in one run, each process with
  its own user:// folder, merged into one report that is only green when no planned test is missing. --serial = one process.
- No state yet (fresh clone, other machine), or the recorded commit is not an ancestor: full regression.
- Every level whose content changed since its last green run joins the level list, so a level scope never
  leaves another edited level untested.
- Shared suites are skipped only with --shared=0, which this tool passes only when nothing shared changed.
Reports: tests/output/scope_<scope>[_lNNN].json (the runner's JSON).
"""
import concurrent.futures
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STATE = os.path.join(ROOT, "tests", "output", "qa_scope_state.json")
CONTENT = [
    re.compile(r"^tools/levels/batch\d+/l(\d{3})\.py$"),
    re.compile(r"^scenes/stages/l(\d{3})/s\d{2}\.tscn$"),
    re.compile(r"^data/levels/l(\d{3})\.tres$"),
    re.compile(r"^qa/levels/l(\d{3})\.json$"),
]
NOT_CODE = re.compile(r"^(docs/|design/|[^/]+\.md$"
                      # host-side Python tools that no Godot test loads (the generator is NOT here: it is code)
                      r"|tools/qa_scope\.py$|tools/android/[^/]+\.py$|tools/levels/(pencil_export|batch_report)\.py$)")


def git(*a):
    return subprocess.run(["git", *a], cwd=ROOT, capture_output=True, text=True)


def load_state():
    try:
        with open(STATE) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def save_state(st):
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE, "w") as f:
        json.dump(st, f, indent=1)


def level_files(n):
    out = []
    for d in sorted(os.listdir(os.path.join(ROOT, "tools", "levels"))):
        p = "tools/levels/%s/l%03d.py" % (d, n)
        if d.startswith("batch") and os.path.exists(os.path.join(ROOT, p)):
            out.append(p)
    sd = os.path.join(ROOT, "scenes", "stages", "l%03d" % n)
    if os.path.isdir(sd):
        out += ["scenes/stages/l%03d/%s" % (n, f) for f in sorted(os.listdir(sd)) if f.endswith(".tscn")]
    for p in ("data/levels/l%03d.tres" % n, "qa/levels/l%03d.json" % n):
        if os.path.exists(os.path.join(ROOT, p)):
            out.append(p)
    return out


def level_hash(n):
    h = hashlib.sha256()
    for p in level_files(n):
        h.update(p.encode())
        with open(os.path.join(ROOT, p), "rb") as f:
            h.update(f.read())
    return h.hexdigest()


def all_levels():
    d = os.path.join(ROOT, "data", "levels")
    return sorted(int(f[1:4]) for f in os.listdir(d) if re.match(r"^l\d{3}\.tres$", f))


def file_hash(p):
    try:
        with open(os.path.join(ROOT, p), "rb") as f:
            return hashlib.sha256(f.read()).hexdigest()
    except OSError:
        return "deleted"


def changed_files(base):
    files = set()
    r = git("diff", "--name-only", "%s..HEAD" % base)
    files.update(x for x in r.stdout.split("\n") if x)
    for args in (("diff", "--name-only", "HEAD"), ("ls-files", "--others", "--exclude-standard")):
        files.update(x for x in git(*args).stdout.split("\n") if x)
    return sorted(files)


def decide(scope, levels, state):
    """→ (scope to run, levels, shared_changed, reasons)."""
    why = []
    if scope == "batch":
        return "batch", [], True, ["batch scope is always the full fixed regression"]
    base = state.get("green_full", {}).get("commit")
    if not base:
        return "batch", [], True, ["no green full run recorded on this machine: impact unknown → full regression"]
    if git("merge-base", "--is-ancestor", base, "HEAD").returncode != 0:
        return "batch", [], True, ["last green full run %s is not an ancestor of HEAD → full regression" % base[:7]]
    shared = []
    touched = set()
    verified = state.get("green_full", {}).get("dirty", {})
    for p in changed_files(base):
        if verified.get(p) == file_hash(p):
            continue      # uncommitted at the green full run, unchanged since: already verified
        if NOT_CODE.match(p):
            continue
        m = next((c.match(p) for c in CONTENT if c.match(p)), None)
        if m:
            touched.add(int(m.group(1)))
        else:
            shared.append(p)
    if shared:
        return "batch", [], True, ["shared file(s) changed since the green full run %s → full regression: %s"
                                   % (base[:7], ", ".join(shared[:8]) + (" …" if len(shared) > 8 else ""))]
    green = state.get("levels", {})
    stale = sorted(n for n in touched if green.get(str(n)) != level_hash(n))
    extra = [n for n in stale if n not in levels]
    if extra:
        why.append("content of level(s) %s also changed since their last green run: added" %
                   ", ".join("%03d" % n for n in extra))
    why.append("no shared file changed since the green full run %s: shared suites skipped" % base[:7])
    return scope, sorted(set(levels) | set(extra)), False, why


def run_godot(args, out):
    cmd = ["godot", "--headless", "--path", ROOT, "res://tests/test_main.tscn", "--fixed-fps", "60", "--",
           "--mode=fixed", "--out=" + out] + args
    print("$ " + " ".join(cmd[1:]))
    rc = subprocess.run(cmd, cwd=ROOT).returncode
    try:
        with open(os.path.join(ROOT, "tests", "output", out + ".json")) as f:
            return rc, json.load(f)["summary"]
    except (OSError, ValueError, KeyError):
        return rc or 1, {}


JOBS = max(3, min(7, (os.cpu_count() or 4) - 1))
BOT = "19_gameplay_bot"
# The longest tests are loops over levels: each is split into this many processes (every n-th level together: even load).
SPLIT = {"test_timing_windows_and_difficulty_estimate": 10, "test_spec_wrong_routes_die": 3, "test_soak_solutions_repeat_without_growth": 2}


# Level 030 is one stage of 106 s: its own sweep is split again, by take-offs (suite 19 _share).
LONG = {"test_timing_windows_and_difficulty_estimate": 5}


def planned_tests():
    """Every suite.test_name in tests/suites, in file order."""
    d = os.path.join(ROOT, "tests", "suites")
    out = []
    for f in sorted(os.listdir(d)):
        if f.endswith(".gd"):
            with open(os.path.join(d, f)) as h:
                seen = dict.fromkeys(re.findall(r"^func (test_\w+)\(", h.read(), re.M))
            out += ["%s.%s" % (f[5:-3], t) for t in seen]
    return out


def shards(levels):
    """[(name, runner args)]: independent parts that together are the full run."""
    plan = planned_tests()
    bot = [t.split(".")[1] for t in plan if t.startswith(BOT + ".")]
    out = []
    for test, n in SPLIT.items():
        assert test in bot, test
        if test in LONG and 30 in levels:
            out += [("%s_030_%d" % (test[5:12], k), ["--suite=" + BOT, "--test=" + test, "--level=030", "--share=%d/%d" % (k, LONG[test])])
                    for k in range(LONG[test])]
            pool = [x for x in levels if x != 30]
        else:
            pool = levels
        for k in range(n):
            part = pool[k::n]
            if part:
                out.append(("%s_%d" % (test[5:12], k), ["--suite=" + BOT, "--test=" + test, "--level=" + ",".join(map(str, part))]))
    out += [("bot_" + t[5:25], ["--suite=" + BOT, "--test=" + t]) for t in bot if t not in SPLIT]
    suites = [x for x in dict.fromkeys(t.split(".")[0] for t in plan) if x != BOT]
    heavy = [x for x in ("33_batch04_robustness", "23_physics_lab", "27_trap_look", "31_batch03_components",
                         "14_navigation", "15_adventure_map") if x in suites]
    out += [("s_" + x, ["--suite=" + x]) for x in heavy]
    out.append(("rest", ["--suite=" + ",".join(x for x in suites if x not in heavy)]))
    return out


def single_thread_root(tmp):
    """A folder of links to this project plus an override.cfg with one worker thread. With Godot's default (one per core) several
    processes at once spend two thirds of their time waking each other's threads; results are the same (compared test by test,
    2026-12-21). The project itself and the game keep the default."""
    lane = os.path.join(tmp, "project")
    os.makedirs(lane)
    for f in os.listdir(ROOT):
        if f not in (".git", "override.cfg"):
            os.symlink(os.path.join(ROOT, f), os.path.join(lane, f))
    with open(os.path.join(lane, "override.cfg"), "w") as h:
        h.write("[threading]\nworker_pool/max_threads=1\n")
    return lane


def run_sharded(out):
    """The full regression as parallel processes; → (rc, summary) and tests/output/<out>.json like one run."""
    t0 = time.time()
    subprocess.run(["godot", "--headless", "--path", ROOT, "--import"], cwd=ROOT, stdout=subprocess.DEVNULL,
                   stderr=subprocess.DEVNULL)
    todo = shards(all_levels())
    tmp = tempfile.mkdtemp(prefix="ld_shards_")
    lane = single_thread_root(tmp)

    def one(sh):
        name, args = sh
        env = dict(os.environ, HOME=os.path.join(tmp, name))      # own user:// (Godot on macOS follows HOME, not XDG_*)
        os.makedirs(env["HOME"], exist_ok=True)
        tag = "shard_" + name
        rep = os.path.join(ROOT, "tests", "output", tag + ".json")
        if os.path.exists(rep):
            os.remove(rep)
        r = subprocess.run(["godot", "--headless", "--path", lane, "res://tests/test_main.tscn", "--fixed-fps", "60", "--",
                            "--mode=fixed", "--time-limit=870", "--out=" + tag] + args, cwd=ROOT, env=env,
                           capture_output=True, text=True)
        try:
            with open(rep) as f:
                d = json.load(f)
            os.remove(rep)
        except (OSError, ValueError):
            d = {"tests": [], "metrics": {}, "suites": {}, "environment": {}}
            print("shard %s wrote no report:\n%s" % (name, (r.stdout + r.stderr)[-1500:]))
        return name, r.returncode, d

    with concurrent.futures.ThreadPoolExecutor(JOBS) as ex:
        res = list(ex.map(one, todo))
    shutil.rmtree(tmp, ignore_errors=True)
    by, metrics, rc = {}, {}, 0
    for name, code, d in res:
        rc = rc or code
        metrics.update(d.get("metrics", {}))
        for t in d["tests"]:
            if t["name"] not in by:
                by[t["name"]] = t
                continue
            a = by[t["name"]]                                              # the split window sweep
            a["checks"] += t["checks"]
            a["metrics"].update(t["metrics"])
            a["ms"] += t["ms"]
            order = ["skip", "pass", "not_run", "timeout", "fail"]
            a["status"] = max(a["status"], t["status"], key=order.index)
            a["ok"] = a["status"] in ("pass", "skip")
    missing = [t for t in planned_tests() if t not in by]
    for t in missing:
        by[t] = {"name": t, "suite": t.split(".")[0], "status": "not_run", "ok": False, "ms": 0, "checks": [], "metrics": {},
                 "reason": "no shard ran it"}
    tests = [by[k] for k in sorted(by)]
    n = {k: sum(t["status"] == k for t in tests) for k in ("pass", "fail", "skip", "timeout", "not_run")}
    suites = {}
    for t in tests:
        row = suites.setdefault(t["suite"], {"ms": 0, "tests": 0, "checks": 0})
        row["ms"] += round(t["ms"])
        row["tests"] += 1
        row["checks"] += len(t["checks"])
        row[t["status"]] = row.get(t["status"], 0) + 1
    summ = dict(n, tests=len(tests), checks=sum(len(t["checks"]) for t in tests), failed=n["fail"] + n["timeout"],
                complete=n["not_run"] == 0 and n["timeout"] == 0, scope="batch", filter="none (full run, %d shards)" % len(todo),
                wall_ms=round((time.time() - t0) * 1000))
    env = next((d["environment"] for _, _, d in res if d.get("environment")), {})
    with open(os.path.join(ROOT, "tests", "output", out + ".json"), "w") as f:
        json.dump({"environment": env, "summary": summ, "suites": suites, "metrics": metrics, "tests": tests, "warnings": []}, f,
                  indent=1, ensure_ascii=False)
    for k in sorted(suites):
        r = suites[k]
        print("  %-24s %7.1f s  %s" % (k, r["ms"] / 1000.0, ", ".join("%d %s" % (r[x], x) for x in n if r.get(x))))
    for t in tests:
        if t["status"] in ("fail", "timeout", "not_run"):
            print("  %s %s" % (t["status"].upper(), t["name"]))
            for c in t["checks"]:
                if not c["ok"]:
                    print("      ✗ %s %s" % (c["what"], c.get("detail", "")))
    print("PASS %(pass)d · FAIL %(fail)d · SKIP %(skip)d · TIMEOUT %(timeout)d · NOT RUN %(not_run)d" % n)
    return rc, summ


def main(argv):
    dry = "--dry" in argv
    force = "--force" in argv
    a = [x for x in argv if not x.startswith("--")]
    if not a or a[0] not in ("stage", "level", "batch"):
        print(__doc__)
        return 2
    scope = a[0]
    levels = [int(a[1])] if scope != "batch" and len(a) > 1 else []
    stages = a[2] if scope == "stage" and len(a) > 2 else ""
    if scope != "batch" and not levels:
        sys.exit("%s scope needs a level number" % scope)
    state = load_state()
    run_scope, lv, shared, why = decide(scope, levels, state)
    for w in why:
        print("scope: " + w)
    if run_scope != "batch":
        hashes = {str(n): level_hash(n) for n in lv}
        if not force and not stages and all(state.get("levels", {}).get(k) == h for k, h in hashes.items()) \
                and state.get("levels_scope", {}).get(",".join(map(str, lv))) in ("level", "batch") and run_scope == "level":
            print("scope: level(s) %s unchanged since their last green level run: nothing to run (--force to repeat)"
                  % ", ".join("%03d" % n for n in lv))
            return 0
        args = ["--scope=" + run_scope, "--level=" + ",".join(map(str, lv)), "--shared=0"]
        if stages and lv == levels:
            args.append("--stage=" + stages)
        out = "scope_%s_l%s" % (run_scope, "_".join("%03d" % n for n in lv))
    else:
        args = []
        out = "scope_batch"
    print("scope: running %s%s" % (run_scope, "" if run_scope == "batch" else " for level(s) " + ", ".join("%03d" % n for n in lv)))
    if dry:
        return 0
    if run_scope == "batch":
        chk = subprocess.run([sys.executable, "-I", os.path.join(ROOT, "tools", "levels", "build_batch01.py"),
                              "--check"] + ["%d-%d" % (min(all_levels()), max(all_levels()))], cwd=ROOT)
        if chk.returncode != 0:
            print("scope: generated scenes differ from the specs (see above): fix before the regression")
            return 1
    head = git("rev-parse", "HEAD").stdout.strip()
    dirty = bool(changed_files("HEAD"))
    if run_scope == "batch" and "--serial" not in argv:
        rc, summ = run_sharded(out)
    else:
        rc, summ = run_godot(args, out)
    green = rc == 0 and summ.get("failed", 1) == 0 and summ.get("complete", False)
    print("scope: %s · %s tests · %s failed · %.1f s → %s" % (out, summ.get("tests", "?"), summ.get("failed", "?"),
          summ.get("wall_ms", 0) / 1000.0, "GREEN" if green else "NOT GREEN"))
    if green:
        if run_scope == "batch":
            # the run covered HEAD plus the uncommitted files as they are now: keep their hashes, so committing
            # exactly this content later does not trigger the same full run again
            state["green_full"] = {"commit": head, "report": out,
                                   "dirty": {p: file_hash(p) for p in changed_files("HEAD")} if dirty else {}}
            state["levels"] = {str(n): level_hash(n) for n in all_levels()}
            state["levels_scope"] = {}
        else:
            state.setdefault("levels", {}).update({str(n): level_hash(n) for n in lv})
            if not stages:
                state.setdefault("levels_scope", {})[",".join(map(str, lv))] = "level"
        save_state(state)
    return 0 if green else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
