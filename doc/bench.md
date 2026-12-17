# Benchmark

Only measured numbers. Each table says when and how it was measured.

## The original, baseline (F0, 2026-11-11)

- `flare-engine@56c747a` with `tools/bench/original.patch`, release
  build (g++ 13.3, `-std=c++98 -O2`: the engine adds `-O2` after the
  `-O3` of the CMake release type), software renderer, SDL dummy video
  and audio drivers, no audio, in this container (4 cores of an Intel
  Xeon at 2.10 GHz).
- Window 1280x720; the engine renders at 1706x960 internally.
- Started by `tools/bench/measure.sh`: a new game of the first class
  (`FLARE_NEWGAME=0`) on the given map, no input, seed 1.
- 600 logic frames: 10 s at 60 fps. Times include the start of the
  program and the load of the map. Two runs, one after the other.

| Scenario | CPU s, capped | Peak MB | Wall s, capped | Wall s, uncapped |
|----------|---------------|---------|----------------|------------------|
| title screen | 4.48 / 4.76 | 73.3 / 73.4 | 10.13 / 10.15 | 4.04 / 3.96 |
| `frontier_outpost` (first map) | 9.71 / 9.53 | 268.0 / 268.8 | 11.10 / 11.08 | 8.70 / 8.71 |
| `frontier_plains` (56 enemies) | 6.64 / 6.81 | 489.5 / 485.5 | 11.46 / 11.51 | 4.89 / 4.84 |
| `averguard_complex` (180 enemies) | 6.45 / 6.73 | 432.6 / 434.1 | 11.26 / 11.31 | 4.56 / 4.81 |
| `cave1` (138 enemies) | 7.46 / 7.71 | 487.1 / 487.3 | 11.38 / 11.43 | 5.00 / 5.21 |

- "capped" is the game as it runs, at 60 fps; "uncapped" runs the same
  600 frames with no frame cap (`FLARE_FAST`).
- The enemy counts are the lines of enemies in the map files, not the
  enemies alive in the run.
- Size of the patched binary: 2235736 bytes (2220736 unpatched).
- Build of the original: 43 s of wall time with `make -j4`.

## The INI reader of the port (F1, 2026-11-11)

- `ini.load` of `src/ini.atm`, CPU time by `os.clock()` around the call,
  build of `./run.sh` (`-O2`), one run each.
- The rows of a map layer stay as strings: converting them to numbers is
  not measured here.

| File | Bytes | Sections | Keys | CPU s |
|------|-------|----------|------|-------|
| `alpha_demo/maps/frontier_plains.txt` (the largest map) | 448925 | 77 | 1137 | 0.006 |
| `alpha_demo/maps/averguard_complex.txt` | | 125 | 956 | 0.003 |
| `alpha_demo/maps/cave1.txt` | | 101 | 701 | 0.002 |
| `empyrean_campaign/maps/iron_labyrinth_f2.txt` (the largest there) | 270838 | 8 | 689 | 0.005 |

- `tools/ini-dump.atm` over the 624 text files of `alpha_demo` and
  `fantasycore`: 1.10 s of wall time, with the build of the program.

## The port against the original (2026-12-17, 63d3042)

Both in this container (4 cores), one after the other, alone; lang
d83c9d59, env-sdl f667cb0. 600 logic frames, seed 1, no input, SDL dummy
drivers, no audio. The port has no frame cap in its test mode (on with
FLARE_FRAMES), so it is compared with the uncapped runs of the original.
Port: `tools/bench/measure-port.sh`, two runs; original:
`tools/bench/measure.sh`, again in this container.

| Scenario | Port wall s | Original wall s, uncapped | Ratio | Port peak MB | Original peak MB |
|----------|-------------|---------------------------|-------|--------------|------------------|
| `frontier_outpost` (new game) | 10.84 / 10.25 | 10.22 | 1.00-1.06 | 142.2 | 268.5 |
| `frontier_plains` | 7.17 / 7.65 | 8.09 | 0.89-0.95 | 329.4 | 489.8 |
| `averguard_complex` | 7.84 / 7.54 | 6.94 | 1.09-1.13 | 308.8 | 435.5 |
| `cave1` | 9.20 / 7.90 | 8.83 | 0.89-1.04 | 364.2 | 485.7 |

- CPU of the port (user+sys) is its wall time to within 0.1 s: one
  thread. Port CPU s: 10.68 / 10.17, 7.13 / 7.61, 7.76 / 7.49, 9.12 / 7.86.
- The times include the start, the check of the build of the compiler
  (cached), and the load of the map.
- The slice is smaller than the original: no menus but the HUD and the
  game over, no fog of war, no save; the memory is lower for that, not
  for the model. The time per frame is about the same: the C of the
  port (the render, the collision, the path search) is the same code
  as the original's, and Atmos runs the logic.
- Not measured yet: the game logic alone, time to the first frame, a
  stress scene. The noise between two runs is up to 15% (cave1).

## Mechanisms of the port (2026-12-17, 63d3042)

Occurrences in `src/*.atm` and `main.atm` (lines with the word):
`await` 85, `spawn` 43, `emit` 42, `par` 12, pools (`tasks()`) 9,
`watching` 1, `defer` 0; 27 tasks. State variables: doc/state.md
(removed in the review of 2026-12-16/17: 23 rows; left, with reasons:
10 rows).
