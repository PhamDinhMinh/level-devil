#!/bin/sh
# Minimal, project-independent reproductions of the two headless engine messages seen in the
# test runs (Godot 4.7.2, dummy renderer). Each case runs a few times and counts the messages.
#   tools/repro/run.sh            GODOT=/path/to/godot tools/repro/run.sh
cd "$(dirname "$0")" || exit 1
GODOT="${GODOT:-godot}"
N="${N:-3}"
count() { # dir, grep pattern, args...
	d=$1; pat=$2; shift 2; hits=0
	"$GODOT" --headless --path "$d" --import >/dev/null 2>&1
	i=0; while [ $i -lt "$N" ]; do
		"$GODOT" --headless --path "$d" -- "$@" 2>&1 | grep -q "$pat" && hits=$((hits+1)); i=$((i+1))
	done
	echo "  $d $*: $hits/$N runs"
}
echo "1) 'Parameter \"t\" is null' + DummyTexture RID leak (textures created off the main thread)"
for m in race workers_only main_only; do count dummy_texture_race 'Parameter "t" is null' --mode=$m; done
echo "2) 'ObjectDB instances were leaked' (threaded load of a script whose const preloads a resource)"
count threaded_preload_token 'ObjectDB instances\? w' --p=res://pre_res.gd --m=threaded
count threaded_preload_token 'ObjectDB instances\? w' --p=res://pre_res.gd --m=plain
count threaded_preload_token 'ObjectDB instances\? w' --p=res://no_pre.gd --m=threaded
echo "3) Static memory per Control that entered and left the tree (Node is the control group)"
for k in Node Control Label; do
	"$GODOT" --headless --path control_growth --import >/dev/null 2>&1
	"$GODOT" --headless --path control_growth -- --kind=$k --rounds=12 2>&1 | grep 'kind=' | sed 's/^/  /'
done
