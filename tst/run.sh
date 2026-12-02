#!/bin/sh
# Runs the tests of the port, with no screen.
#
#   tst/run.sh          runs and compares with the stored outputs (tst/golden)
#   tst/run.sh update   stores the new outputs as the expected ones
#   ASAN=1 tst/run.sh   the same, built with the address sanitizer
#
#   - ini: the INI reader on small files (tst/ini.atm);
#   - parse: the values of the text files (tst/parse.atm);
#   - engine: images, a text, the generator, the trace, scripted input,
#     and a screenshot (tst/engine.atm), compared by its checksum;
#   - anim: an animation set, and a looped animation (tst/anim.atm);
#   - font: the styles and colors of the fonts (tst/font.atm);
#   - map: maps drawn, with their animated tiles (tst/map.atm);
#   - runs: the game on the scripted runs of tst/runs.txt, whose traces
#     must be those of the original (tools/compare.sh);
#   - shots: the whole screen at the frames of tst/shots.txt, identical
#     to the original's (tools/compare-shot.sh);
#   - data: every text file of alpha_demo and fantasycore, and of
#     empyrean_campaign and fantasycore, read as the original reads them,
#     and every animation file loaded (the dumps are compared by their
#     size and checksum, which are those of the original: see
#     tools/compare-ini.sh and tools/compare-anim.sh).

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
OUT=$ROOT/out
mkdir -p "$OUT" tst/golden
FAIL=0
export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy
[ -n "$ASAN" ] && export FLARE_DEBUG=asan,syms
DATA=${FLARE_DATA:-$ROOT/../flare-orig/data}

check () {     # name, file
	if [ "$UPDATE" = 1 ]; then
		cp "$2" "tst/golden/$1.out"
		echo "stored  $1"
	elif cmp -s "$2" "tst/golden/$1.out"; then
		echo "ok      $1"
	else
		echo "FAIL    $1"; FAIL=1
		diff "tst/golden/$1.out" "$2" | head -10
	fi
}

[ "$1" = "update" ] && UPDATE=1

# units: tst/<name>.atm, each with its output
for t in ini parse power; do
	FLARE_FRAMES=1 FLARE_MUTE=1 ./run.sh tst/$t.atm 2>&1 | grep -v "^flare: frames" > "$OUT/$t.out"
	check $t "$OUT/$t.out"
done

# engine
FLARE_FRAMES=30 FLARE_FAST=1 FLARE_SEED=1 FLARE_TRACE=- \
FLARE_INPUT=tst/engine.in FLARE_SHOT=20:"$OUT/engine.bmp" \
	./run.sh tst/engine.atm > "$OUT/engine.out" 2>&1
echo "shot md5 $(tools/shot-md5.py "$OUT/engine.bmp")" >> "$OUT/engine.out"
check engine "$OUT/engine.out"

# animations: a set, and the stance of the zombie as anim.Loop plays it
FLARE_FRAMES=70 FLARE_FAST=1 FLARE_TRACE=- FLARE_MUTE=1 FLARE_SHOT=40:"$OUT/anim.bmp" \
	./run.sh tst/anim.atm > "$OUT/anim.out" 2>&1
echo "shot md5 $(tools/shot-md5.py "$OUT/anim.bmp")" >> "$OUT/anim.out"
check anim "$OUT/anim.out"

# fonts: the styles, justified and shadowed texts
FLARE_FRAMES=2 FLARE_FAST=1 FLARE_MUTE=1 FLARE_SHOT=1:"$OUT/font.bmp" \
	./run.sh tst/font.atm > "$OUT/font.out" 2>&1
echo "shot md5 $(tools/shot-md5.py "$OUT/font.bmp")" >> "$OUT/font.out"
check font "$OUT/font.out"

# maps: two maps drawn, with tile animations (compared with the original
# by tools/compare-map.sh)
: > "$OUT/map.out"
for m in frontier_outpost cave1; do
	FLARE_FRAMES=248 FLARE_FAST=1 FLARE_MUTE=1 FLARE_MAP=maps/$m.txt FLARE_SHOT=247:"$OUT/map.bmp" \
		./run.sh tst/map.atm >> "$OUT/map.out" 2>&1
	echo "$m shot md5 $(tools/shot-md5.py "$OUT/map.bmp")" >> "$OUT/map.out"
done
check map "$OUT/map.out"

# runs: the game on the scripted runs of tst/runs.txt, against the traces
# of the original
tools/compare.sh $(grep -v '^#' tst/runs.txt) > "$OUT/runs.out" 2>&1
check runs "$OUT/runs.out"

# shots: the whole screen of the port at the frames of tst/shots.txt,
# identical to the original's when they were listed
: > "$OUT/shots.out"
grep -v '^#' tst/shots.txt | while read n f; do
	ENV=$(sed -n '1s/^# env: //p' "tst/orig/$n.in" | tr ' ' '\n' | grep -v '^FLARE_FRAMES=')
	env FLARE_MUTE=1 FLARE_SEED=1 $ENV FLARE_INPUT="tst/orig/$n.in" FLARE_FRAMES=$((f+1)) \
		FLARE_SHOT=$f:"$OUT/shot.bmp" ./run.sh main.atm > /dev/null 2>&1
	echo "$n $f $(tools/shot-md5.py "$OUT/shot.bmp")" >> "$OUT/shots.out"
done
check shots "$OUT/shots.out"

# data
for mods in fantasycore,alpha_demo fantasycore,empyrean_campaign; do
	for m in $(echo "$mods" | tr ',' ' '); do
		(cd "$DATA/mods/$m" && find . -name '*.txt' | sed 's|^\./||')
	done | LC_ALL=C sort -u > "$OUT/files.txt"
	./run.sh tools/ini-dump.atm "$DATA" "default,$mods" "$OUT/files.txt" > "$OUT/dump.txt" 2>&1
	echo "ini: $(wc -l < "$OUT/files.txt") files, $(wc -l < "$OUT/dump.txt") lines, md5 $(md5sum < "$OUT/dump.txt" | cut -c1-32)"
	grep '^animations/' "$OUT/files.txt" > "$OUT/anims.txt"
	FLARE_FRAMES=1 FLARE_MUTE=1 ./run.sh tools/anim-dump.atm "$DATA" "default,$mods" "$OUT/anims.txt" > "$OUT/dump.txt" 2>/dev/null
	echo "anim: $(wc -l < "$OUT/anims.txt") files, $(wc -l < "$OUT/dump.txt") lines, md5 $(md5sum < "$OUT/dump.txt" | cut -c1-32)"
done > "$OUT/data.out"
check data "$OUT/data.out"

exit $FAIL
