#!/bin/sh
# Measures the port in the scenarios of tools/bench/measure.sh, one after
# the other: no input, seed 1, the given frames with no frame cap (the
# test mode of env-sdl is on with FLARE_FRAMES). Two runs per scenario;
# CPU (user+sys), peak memory, and wall time, including the start, the
# build check of the compiler (cached) and the load of the map.
#
#   tools/bench/measure-port.sh [frames]      (default: 600)

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
N=${1:-600}

run() { # name, then variables
	name=$1; shift
	for i in 1 2; do
		env "$@" SDL_VIDEODRIVER=dummy FLARE_MUTE=1 FLARE_SEED=1 FLARE_FRAMES=$N \
			/usr/bin/time -f "%U %S %M %e" "$ROOT/run.sh" main.atm 2>&1 >/dev/null | tail -1
	done | awk -v n="$name" '{ c[NR] = $1+$2; m[NR] = $3/1024; w[NR] = $4 }
		END { printf "| %-22s | %.2f / %.2f | %.1f / %.1f | %.2f / %.2f |\n", n, c[1], c[2], m[1], m[2], w[1], w[2] }'
}

echo "| Scenario ($N frames)     | CPU s | Peak MB | Wall s |"
echo "|------------------------|-------|---------|--------|"
run frontier_outpost         # a new game, as the original's scenario
run frontier_plains FLARE_MAP=maps/frontier_plains.txt
run averguard_complex FLARE_MAP=maps/averguard_complex.txt
run cave1 FLARE_MAP=maps/cave1.txt
