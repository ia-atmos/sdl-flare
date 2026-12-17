# Sizes

Lines of code: not blank, not only a comment (`;;` in Atmos, `//` in C
and C++). Measured at 1a035c3 (2026-12-17).

## The port

| Part | Lines |
|------|------:|
| `src/*.atm` (21 modules) | 5353 |
| `main.atm` | 35 |
| `engine/engine.atm` (the bindings to C, Atmos side) | 378 |
| `engine/*.h` (C) | 1536 |

The modules, largest first: hud 782, ai 604, hero 563, combat 489,
play 392, anim 391, event 369, loot 301, enemy 233, effect 170, ini 150,
power 148, map 132, ctext 113, font 107, base 104, parse 100, item 87,
npc 54, cursor 41, world 23.

## The C left, by class

By `tools/c-count.sh`: each section of `engine/*.h` names its class
(`// class of C:`, PORTS.md section 6); the lines of C inside
`engine/engine.atm` count as embedding.

| Class | Lines | What |
|-------|------:|------|
| drawing the environment does not offer | 763 | images on the software surface, fonts and texts as SDLFontEngine, the tileset, the layers, the renderables, the isometric drawing (MapRenderer::renderIso) |
| numeric fidelity | 608 | the generator, the camera, the geometry, the collision, the path search (A*), with 32-bit floats and the order of the original |
| embedding | 154 | conversions of values, the start, the C of `engine/engine.atm` |
| bindings of a C library | 70 | the input of SDL, as InputState |
| performance of a hot pixel loop | 69 | the minimap, pixel by pixel |
| missing in the standard library | 19 | the listing of a directory |
| C by design | 7 | the trace (the oracle) |
| total | 1690 | |

## The original

The classes of `flare-engine/src` that the port names in its comments
(`Class::`), 102 files (`.cpp` and `.h`): 35289 lines. This is an upper
bound of what was ported: the slice takes part of most of them (the
game screen of `alpha_demo`, without the menus but the HUD, the game
over and the minimap).

What is missing to compare the same thing: the lines of the functions
of the original that the port translates, one by one. Not measured yet.
