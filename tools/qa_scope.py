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
- No state yet (fresh clone, other machine), or the recorded commit is not an ancestor: full regression.
- Every level whose content changed since its last green run joins the level list, so a level scope never
  leaves another edited level untested.
- Shared suites are skipped only with --shared=0, which this tool passes only when nothing shared changed.
Reports: tests/output/scope_<scope>[_lNNN].json (the runner's JSON).
"""
import hashlib
import json
import os
import re
import subprocess
import sys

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
