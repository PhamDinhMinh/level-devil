# Aggregates the 10 cold-start traces (trace_N.json + am_N.txt) in a folder: python3 tools/perf_aggregate.py docs/perf/coldstart_after
import json,sys,glob,statistics as st
d=sys.argv[1]
runs=[]
for i in range(1,11):
    t=json.load(open(f"{d}/trace_{i}.json"))
    am=open(f"{d}/am_{i}.txt").read().split()
    t["am_total"]=int(am[1]) if len(am)>1 else None
    runs.append(t)
def s(vals): 
    vals=[v for v in vals if v is not None]
    return f"med {st.median(vals):.1f} min {min(vals):.1f} max {max(vals):.1f}"
print("am start TotalTime ms:", s([r["am_total"] for r in runs]))
keys=["perf_trace_init","settings_ready","game_ready","boot_scene_ready","launcher_ready","first_frame_drawn","autoplay_play_level","level_start","stage1_ready","stage1_controllable","transition_start","stage2_ready","transition_end","stage2_controllable"]
for k in keys:
    print(f"mark {k:22s}", s([r["marks_ms"].get(k,{}).get("ms") for r in runs]))
print("derived: launcher_ready->first_frame", s([r["marks_ms"]["first_frame_drawn"]["ms"]-r["marks_ms"]["launcher_ready"]["ms"] for r in runs]))
print("derived: perf_init->settings_ready (autoload script load)", s([r["marks_ms"]["settings_ready"]["ms"]-r["marks_ms"]["perf_trace_init"]["ms"] for r in runs]))
print("derived: transition length", s([r["marks_ms"]["transition_end"]["ms"]-r["marks_ms"]["transition_start"]["ms"] for r in runs]))
for k in sorted(runs[0]["spans_ms"]):
    print(f"span {k:22s}", s([r["spans_ms"].get(k) for r in runs]))
for k in ["avg_fps","p50_ms","p95_ms","p99_ms","max_ms","static_mem_mb","video_mem_mb","objects"]:
    print(f"{k:12s}", s([r[k] for r in runs]))
from collections import Counter
c=Counter(); ms={}
for r in runs:
    for f in r["slow_frames"]:
        key=(f["frame_index"] if f["frame_index"]<5 else "later", f["after_mark"]); c[key]+=1; ms.setdefault(key,[]).append(f["ms"])
for k,v in c.most_common(): print("slow", k, v, "runs; ms", s(ms[k]))
