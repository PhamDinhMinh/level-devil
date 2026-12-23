#!/usr/bin/env python3
"""Create or update the git-ignored export_presets.cfg so a fresh clone builds the
Android APK with the official app icon (1B).

  python3 -I tools/setup_android_preset.py           create / update
  python3 -I tools/setup_android_preset.py --check   report only; exit 1 if a change is needed

- No export_presets.cfg: it is created from tools/android/export_presets.template.cfg.
- An existing file: the four launcher_icons/* keys of the Android preset are added or corrected, and
  FILTERS are added to its filters when missing (QA data stays out, the font licences go in). Every other line (including any keystore settings you added) is left untouched.
- No signing data is ever written. Debug builds use the editor's debug keystore.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PRESETS = ROOT / "export_presets.cfg"
TEMPLATE = ROOT / "tools" / "android" / "export_presets.template.cfg"
ICONS = {
    "launcher_icons/main_192x192": "res://art/icon/icon_192.png",
    "launcher_icons/adaptive_foreground_432x432": "res://art/icon/adaptive_foreground_432.png",
    "launcher_icons/adaptive_background_432x432": "res://art/icon/adaptive_background_432.png",
    "launcher_icons/adaptive_monochrome_432x432": "res://art/icon/adaptive_monochrome_432.png",
}
FILTERS = {"include_filter": "art/fonts/OFL_*.txt", "exclude_filter": "qa/*"}
SIGNING = re.compile(r'^(keystore/|package/signed_)?.*(keystore|password)[^=]*="[^"]+"', re.I)


def template_body() -> list[str]:
    lines = TEMPLATE.read_text(encoding="utf-8").splitlines()
    body = [l for l in lines if not l.startswith(";")]
    while body and not body[0].strip():
        body.pop(0)
    bad = [l for l in body if SIGNING.match(l)]
    if bad:
        sys.exit("template contains signing data; refusing to use it: %s" % bad[0].split("=")[0])
    for key in ICONS:
        if not any(l.startswith(key + "=") for l in body):
            sys.exit("template is missing %s" % key)
    return body


def section_spans(lines: list[str]) -> list[tuple[str, int, int]]:
    """(name, header index, end index exclusive) for every [section]."""
    heads = [(m.group(1), i) for i, l in enumerate(lines) if (m := re.match(r"^\[(.+)\]\s*$", l))]
    return [(n, i, heads[k + 1][1] if k + 1 < len(heads) else len(lines)) for k, (n, i) in enumerate(heads)]


def android_index(lines: list[str]) -> int | None:
    for name, start, end in section_spans(lines):
        m = re.match(r"^preset\.(\d+)$", name)
        if m and 'platform="Android"' in lines[start:end]:
            return int(m.group(1))
    return None


def main() -> int:
    check = "--check" in sys.argv[1:]
    body = template_body()
    if not PRESETS.exists():
        print("export_presets.cfg missing: %s" % ("would create it from the template" if check else "created from the template"))
        if check:
            return 1
        PRESETS.write_text("\n".join(body) + "\n", encoding="utf-8")
        return 0

    lines = PRESETS.read_text(encoding="utf-8").splitlines()
    idx = android_index(lines)
    changes: list[str] = []
    if idx is None:
        nxt = 1 + max([int(m.group(1)) for l in lines if (m := re.match(r"^\[preset\.(\d+)\]", l))], default=-1)
        changes.append("added the Android preset as preset.%d" % nxt)
        lines += [""] + [re.sub(r"^\[preset\.0", "[preset.%d" % nxt, l) for l in body]
    else:
        spans = {n: (s, e) for n, s, e in section_spans(lines)}
        start, end = spans["preset.%d" % idx]
        for key, value in FILTERS.items():
            for i in range(start + 1, end):
                if m := re.match(r'^%s="(.*)"$' % key, lines[i]):
                    have = [p.strip() for p in m.group(1).split(",") if p.strip()]
                    if value not in have:
                        lines[i] = '%s="%s"' % (key, ", ".join(have + [value]))
                        changes.append("added %s to %s" % (value, key))
        start, end = spans["preset.%d.options" % idx]
        for key, value in ICONS.items():
            want = '%s="%s"' % (key, value)
            hit = [i for i in range(start + 1, end) if lines[i].startswith(key + "=")]
            if hit and lines[hit[0]] == want:
                continue
            if hit:
                lines[hit[0]] = want
                changes.append("corrected " + key)
            else:
                # insert after the last non-empty line of the options section
                at = end
                while at > start + 1 and not lines[at - 1].strip():
                    at -= 1
                lines.insert(at, want)
                end += 1
                changes.append("added " + key)

    if not changes:
        print("export_presets.cfg: Android launcher icons (official icon 1B) and filters already set")
        return 0
    for c in changes:
        print(("would be " if check else "") + c)
    if check:
        return 1
    PRESETS.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
