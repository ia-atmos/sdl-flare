# TODO: what is pending in the session `sdl-flare`

Kept current by the session: an item closes when it is settled, and one
comes whenever something is left open. Items are `#N` (the standing rule
of the author of 2026-11-18): a number is unique in this session, taken
in order, never reused nor changed; an item from another session is
`session#N` (`atmos-lang#22`). Milestones keep their names (F0 to F9).
Last review: 2026-11-18, through the whole conversation.

## Index

| # | Title | State |
|---|-------|-------|
| #1 | The remotes of the checkouts of the compiler and of this repository | closed: #1a, done (2026-11-21) |
| #2 | The friction of `pin` with module tables (atmos-lang#40) | settled by set :out (#16) |
| #3 | When to relax exactness for expressiveness | decided: #3a (2026-11-21) |
| #4 | Going back on the first migration after the relaxed rules of pin | closed: done in the second migration (#15) |
| #5 | Moved from F5 to F6: game over menu, combat text, transform and block powers | open, work |
| #6 | F6: items, inventory, HUD, menus, pickup, loot of events, what is not drawn | open, work |
| #7 | F7: the alpha demo by script, the benchmark of the port, the documents | open, work |
| #8 | F8 and F9 (the Empyrean Campaign) | open, work |
| #9 | A leak of 132 KB at the end of the game | closed: gone |
| #10 | `await(n, :e)` may replace the task `Frames` | closed: done |
| #11 | Move the platform layer to `ia-atmos/env-sdl` | closed: #11a, merged (2026-11-25) |
| #12 | The three items of the plan settled as recommended | reported, not acknowledged |
| #13 | Scope of F5 by the data of the alpha demo | reported, not acknowledged |
| #14 | Options added to the patch of the original | reported, not acknowledged |
| #15 | The two migrations to the rules of pin | reported, not acknowledged |
| #16 | The experiment of a per-map context (branch `exp-map-context`) | closed: #16c, confirmed (2026-11-21) |
| #17 | Event powers (traps) are queued and never activated | closed: done |
| #18 | Other reports: `until` of the compiler, the corrupted golden, the permission to install | reported, not acknowledged |
| #19 | Excerpt, idiomatic (HUD): `set :out hud.enemy` (src/hud.atm:259) | reported |
| #20 | Excerpt, bad (HUD): an entry removed by hand in a `defer` (src/effect.atm:103) | reported |
| #21 | Answer to the general instruction of 2026-11-26 (freedom, idioms, files, bugs) | answered, grade 5/10 |
| #22 | Excerpt, idiomatic (`@name`): `l@o` (src/hud.atm:106) | reported |
| #23 | Excerpt, bad (`@name`): `emit @(task) :e`, now `emit :e` (src/hero.atm:568) | reported |
| #24 | The idioms of IDIOMS.md (atmos#29) applied to the port | open, with #21 (b) |
| #25 | The move to the new language: env by main.cfg, closed modules, pin off | done (2026-12-02); then strict pin (70f48a0) |
| #28 | Excerpt, idiomatic (strict pin): the pinned pool is the list of the enemies | reported |
| #29 | Excerpt, bad (strict pin): ref_set/ref_get, a task or a table | reported |
| #30 | F6: what is left on screen after the game over menu | open, work |
| #31 | Excerpt, idiomatic (game over): the row of a button by `ifs` | to report |
| #32 | Excerpt, bad (game over): the button as a polled table | fixed: a task per button (6001c02); the excerpt stays for the report, as before and after |
| #37 | The events of a map and the loot on the ground: lists of the original or tasks | answered (2026-12-17): #37a, done (cf809c4, dbaf9fa) |
| #33 | State variables of the AI and the hazards | answered (2026-12-17): phases in the order of spawn; timers that gate a choice kept as data |
| #34 | State variables left that keep the traces: the work list of doc/state.md | done: buttons, tile animations, hazards; the rest stays, with reasons (doc/state.md, "Left, and why") |
| #35 | on_hit powers of enemies (`ai_hit_power`) are not ported | open, work |
| #36 | The rest of the review against PORTS.md (sections 6, 7, 10, 12) | done (measures in doc/bench.md; the logic alone and a stress scene not yet) |
| #38 | `state` and `next` of the hero and of the enemies | decided by this session (the author, 2026-12-17: "va em frente sem me perguntar"): kept, the trace prints `state` |
| #26 | Excerpt, idiomatic (modules): a module and its table (src/base.atm) | reported |
| #27 | Excerpt, bad (modules): the imports by name, and _G for cycles | reported |

## A. Waiting for an answer of the author

#1 (Closed: #1a, authorized by the author on 2026-11-21; both `origin`s
now name `ia-atmos/lang` and `ia-atmos/sdl-flare`.) **The remotes of the checkouts.** The compiler moved to `ia-atmos/lang`;
`git remote set-url origin https://github.com/ia-atmos/lang` in
`../ceu-atmos` was denied by the permission check of the session. The
same for this repository, now `ia-atmos/sdl-flare` (was `fsantanna/flare`,
then `ia-atmos/flare`): its `origin` still names `fsantanna/flare`.
Pushes and pulls go through the redirects; nothing breaks.
- #1a (recommended) the author runs both `git remote set-url`, or allows them.
- #1b leave them: the redirects work.

#3 (Decided: #3a, by the author on 2026-11-21: relax only after F7, with
a tag on the faithful commit.) **When to relax exactness for expressiveness** (the rule of the author
of 2026-11-14: allowed once a port is fully faithful, keeping the intent
of the original). Where Flare stands: the 31 stored runs (walks, a
fight, duels, stands, and a pickup in 13 maps) give the same trace as the
original, draws included, and enemies, hazards, and loot the same pixels;
but the slice is not complete (F6, F7 open), so a difference is still a
defect.
- #3a (recommended) relax only after F7 (the alpha demo played by script,
  identical end to end), with a tag on the faithful commit, one small
  commit per relaxation, and a list of deliberate differences in
  `doc/fidelity.md`; not mixed with #11. Candidates then: the AI timers
  and flags kept as state only for the order of the draws
  (`doc/state.md`), and the hidden draws of the original.
- #3b relax now, piece by piece.

#16 (Closed: #16c, confirmed by the author on 2026-11-21. Settled by the session first: `set :out`
is on `main`, after atmos-pin#16b was approved (ia-atmos/lang a80a77f):
the five places refer to the entity itself, the ids and copies are gone,
the 32 runs are identical. Reversible: the branch `exp-map-context`
stays as the alternative.) **The experiment of a per-map context** (asked by the author through
atmos-pin): everything that lives for one map in one table pinned by
`MapRun`. On the branch `exp-map-context` (dc92020), tests identical,
-32 lines; four of the five ids and copies of #2 disappear; the hero,
outer to every map, sends its powers and its check of events to the map
as requests. Reported to atmos-pin.
- #16a (recommended) merge it into `main` (rebased on the second
  migration, tests checked again).
- #16b keep it as a branch for the study only.
- #16c keep `main` as it is and use `set :out` (ia-atmos/lang 8361f88,
  atmos-pin#1) where a module or the hero must refer to an entity of a
  map: the place returns to nil when the map ends. Smaller than #16a,
  but it keeps the per-map state in module tables. Tried on the branch `exp-set-out` (5a29b27,
  by the session, to be confirmed): it serves one of the five places,
  the hero's enemy under the mouse (set in the block of `MapRun`); it
  does not serve the places set inside module functions (the last enemy
  hit, a hazard's source, a summoner, the dead that drop): there the
  place returns to nil when the function returns, which the traces did
  not show (the focus is not tested by a run where it matters). So #16a
  remains the recommendation. With the alternative of atmos-pin#16 (the place
  ends with the value, branch `pin-out` of ia-atmos/lang, not approved):
  all five places are `set :out` (branch `exp-pin-out`, b74b904), the
  ids and copies go, traces identical, no slowdown; it depends on his
  decision of atmos-pin#16.

#33 (Answered by the author on 2026-12-17: option 1, phases of the AI in
the order of spawn, with the traces identical; the timers that gate a
choice stay as data, listed in doc/state.md.) **State variables that only a relaxed fidelity removes.** The AI of
an enemy (`state`, `next`, the perception flags, the timers ticked per
frame) and the hazards (`delay`, `lifespan`) are tested each frame in
the order of the original, with draws of the generator between the
tests. As tasks that awake on their own, the order of the tests and of
the draws changes, and the traces stop being identical frame by frame.
- #33a (recommended) keep the traces identical: remove them only where
  explicit phases (two events per step) keep the order; list the rest
  in `doc/state.md` with that reason.
- #33b relax: remove them all, and compare by behavior in scripted
  scenarios instead of by trace (PORTS.md, section 5), after a tag on
  the faithful commit (as #3a).

#37 **The events of a map and the loot on the ground.** Both are lists
of the original (`MapRenderer::events`, `LootManager::loot`), walked in
reverse each frame, with removals during the walk; the hotspots and the
pickup stop at the first match. Their state (`inside` of an on_leave
event, the delay and cooldown of an event, the queue of delayed copies,
`on_ground` of a stack) is per item.
- #37a (recommended) a task per event and per stack, woken one by one by
  the walk (`emit @t` in reverse, as the enemies), so the order, the
  removals and the first match stay; `inside`, the delays and
  `on_ground` become phases of each task.
- #37b keep the lists, and record them in `doc/state.md` as the data
  structures of the original.

Answered (the author, 2026-12-17): #37a, "tarefa por evento e por pilha
de loot". Done: `event.Event` and `event.Delayed` (cf809c4), `loot.Stack`
(dbaf9fa); traces and shots the same.

## B. Known work, not done

#5 Moved from F5 to F6. Done: the death of the hero, its death penalty
(half of the currency), the game over menu and its Continue, the respawn
at the place of respawn of the map (`respawn-ice_hall`). Left: the menu
drawn, its Save & Exit, the combat text, and the powers of types
transform and block (only the hero's).

#6 F6: items and inventory, the HUD and menus of the slice. Done, each
with a run or a screenshot identical to the original: the loot on the
ground; currency picked up automatically (`pickup-goblin_warrens`); the
loot of events (`chest-ancient_temple`); a stack picked up with a click
(`pickup-averguard_academy`); traps (#17); the equipment (slots,
requirements, auto-equip, the stats with the absorption and bonuses of
the items: `equip-ancient_temple`); the hero in layers with its
equipment; the NPCs (`stand-cave_goblins`); walls faded over the hero;
the animations of effects (`shield-cave_goblins`); the HUD: the action
bar, the bars of life, mana, and experience (with the experience of the
kills), and the cursor, identical in their regions (`HUD=1 REGION=` of
`tools/compare-shot.sh`). Next: the enemy bar, the title of the region,
the minimap, the active effects, the tooltips; the absorption
of shields and the heal effect; the carried inventory (slots, stacks of
max_quantity); a click on the tooltip of a stack, and ACCEPT; the HUD
(action bar, life and mana orbs, the log, combat text), the menus (the
inventory, the character), and the game over menu with its respawn.

#7 F7: the alpha demo played by script, end to end; the benchmark of the
port against `doc/bench.md` (measured so far: about 11.3 s of CPU and
199 MB for the 900 frames of the run `fight`, with no comparison yet);
the documents. For the paper (paper-games#4, through atmos-lang):
memory and CPU of the port against the original on the same scripted
runs; the size in lines of both; and the CPU of the game logic alone,
with the rasterizer and the presentation skipped in both alike (CPU
time of the process, median of 3 runs, ms per frame and the ratio,
beside the whole-frame number), `doc/bench.md` saying what is skipped.

#8 F8 and F9, as in the plan (the Empyrean Campaign: its menus, parallax
layers, fog of war).

#9 Closed: `ATMOS_ASAN=1` reports no leak on the whole runs `fight` (900
frames) and `maps` (400 frames, map changes), with ia-atmos/lang c4e99c4
(cycles of unpinned values broken since 7480111) and the two
migrations (no module keeps an entity).

#10 Closed: the task `Frames` is gone; its one use is `await(10, :frame)`.
The counters of frames of the game are timers of the original, kept.

#11 (Closed: #11a, decided by the author on 2026-11-25; merged into
`main` at 8748120, over env-sdl 79940a9, the 38 runs identical.) Asked
by env-sdl on 2026-11-25 (Flare is its E6): done on the branch
`env-sdl` (f724aae, from 6e79237, over env-sdl 48e1d50): the 38 runs, the
data, and the screenshots identical; what does not fit was sent to
env-sdl (an image converted from C, the mouse of the software path, fonts
with a style). Asked through atmos:
- #11a (recommended) merge it into `main`; a checkout of env-sdl is then
  needed beside this one.
- #11b keep it as a branch until env-sdl settles what does not fit.
The plan was: move the platform part of the layer (window,
images, fonts, sounds, input, the test mode of `engine/flare.h` and
`engine/engine.atm`) to `ia-atmos/env-sdl` (Flare third, after Pingus and
SNKRX), with the golden outputs identical; the game part (`astar.h`,
`collision.h`, `map.h`, `geom.h`) stays. The scripted input will need a
converter to the form of the environment. Meanwhile, new platform code is
kept apart from game code.

#17 Closed: the power of an event is activated at once from its StatBlock,
when its cooldown has ended (`MapRenderer::activatePower`); the run
`trap-ice_hall` (a booby-trapped chest) matches the original. On the way:
a source of perfect accuracy no longer draws for overhit and miss, and
`requires_item` is checked (against the currency, until the inventory).

#34 The state variables of `doc/state.md` ("Left") that a change can
remove with the traces identical: `encountered`, the events (`inside`,
the delayed copies), `death_penalty` and `equip_changed`, `game_over`,
`camera_lock`, `hud.map_change`, the timeout of the enemy menu, the
buttons (#32), loot on the ground and combat texts, and the C statics
(input, shake, `FL_DRAWN_HERO`, tile animations). Done one by one, each
with the suite identical, plain and ASAN.

#35 `ai_hit_power`: the original casts the on_hit power of an enemy
(`EntityBehavior::checkOnStatePower`); the port sets it and never reads
it. No enemy of the slice has one, so the traces do not show it.

#36 The rest of the review against PORTS.md: section 6 (each piece of C
names its class in a comment, and the count is kept), section 7 (one
broad phase of collisions, the traps, `mute` for a pause: the port has
no pause), section 10 (the measures), section 12 (`loc.md`, the case
study).

## C. Reported or decided, not acknowledged

#2 The friction of `pin` with module tables (atmos-lang#40): the rules of
2026-11-17 removed the holder tables; the five entities kept by modules
as ids or copies remain on `main` (#16 removes four).

#4 Closed: the holder tables of the first migration were removed in the
second (#15).

#12 The three items of the plan marked to confirm (slice, data read as is,
fidelity by trace) were settled as the plan recommended, after "Faça tudo
o que for preciso. Vá em frente" (`doc/decisions.md`).

#13 Scope of F5 by the data of the alpha demo: its enemies use only melee
and ranged AI powers (no on_hit, half_dead, on_death, debuff), and none
can flee; those parts are not ported. F5 was closed with drawing (loot,
hero's layers, NPCs, effect animations), the game over menu, and the
combat text moved to F6.

#14 The patch of the original gained `FLARE_DUMPE`, `FLARE_NOHUD`,
`FLARE_NOHERO`, and the trace line `pickup` (trace and screenshots only;
no change of behavior).

#15 The two migrations to the rules of pin (2026-11-16 and 2026-11-17) are
done, with identical traces, pixels, and dumps; the reports went to the
compiler session (now atmos-lang; pin is now atmos-pin). Two defects of
the compiler found and fixed on the way (`0ba7afc`, the crash of a boxed
`pin var`).

#18 Other reports: the values of `until <cnd>, <vals>` are evaluated with
the condition, unlike the reading of the manual (`doc/compiler.md`); the
golden output of the runs was committed corrupted once (two writers) and
restored in `fe3e438`, and the suite and its update now run one after the
other; the permission to install packages (SDL2 development files,
`time`) was asked and given at the start.

## D. Excerpts of Atmos shown to the author

The rule of the author of 2026-11-26 (through atmos): for each group of
changes, an idiomatic excerpt and a bad one, numbered, the bad one with
why.

#19 (HUD, idiomatic) `src/hud.atm:259-265`: the HUD refers to the enemy
of a map with `set :out hud.enemy = e`; the place returns to nil when the
enemy or its map ends, where the original clears the pointer by hand
(MenuEnemy::handleNewMap).

#20 (HUD, bad) `src/effect.atm:103-115`: an effect task inserts its icon
in a list of its entity and, in a `defer`, finds it by identity to remove
it: ten lines for "this entry lives as long as this task", repeated three
times in that task (animation, shield, icon). Why: a pool cannot be read
in order except as tasks, so the menu needs the list. What would help: a
removal by value in `vector` (the language), or a list whose entry ends
with its owner (`set :out` for an element of a vector).

#22 (`@(name)` to `@name`, idiomatic) `src/hud.atm:106`: `parse.int(l@o)`,
an index by a plain name with no parentheses (4e542fd).

#23 (`@(name)` to `@name`, bad) `src/hero.atm:568`, before 374803e:
`emit @(task) :hero.prologue`. Why: it names the default target of an
emit with parentheses, and `@task` cannot be written (`task` is a
keyword). Helped by the decision of the author: `emit :e`.

## E. The general instruction of 2026-11-26 (pico-1oom#29, through atmos)

#21 Answered to the author: (a) followed in part: entities, powers,
hazards, effects are tasks (not state machines), but much of the port
keeps the shape of the original (functions named and ordered as its
methods, 93 comments of Class::method, timers as `[cur, dur]` records, a
module per manager), 1933 of 8069 lines are C (map, collision, path
finding, geometry, minimap, texts), no lambdas, many index loops; files:
it writes none, reads only the data of the original (the exception);
bugs: none of the kind of item 4 found yet, none recorded. (b) To redo,
guarded by the 38 runs and the screenshots: the menus of the HUD as
tasks (a title that awaits its fades, a combat text that floats in its
own task), the lists kept by hand (#20) and the index loops, the module
per manager where a task or a table reads better, the C that is game
logic (path finding, collision, geometry) moved to Atmos with a
measurement of its cost; the float32 rounding stays (observable: it
moves the entities). (c) 5/10.

#24 The idioms of `ia-atmos/lang` `.claude/plans/IDIOMS.md` (the standing
rule of the author, atmos#29, 2026-11-26: read before writing Atmos).
Against the port: `loop _ in n` and `emit(...)`, `await(...)` with
parentheses are to be rewritten, with the rework of #21 (b), when the
work resumes.

#25 The move to ia-atmos/lang 1ec3865 and env-sdl e120e2d (the plan of
atmos-lang, step 1 and 2, the closed module): env-sdl by main.cfg (`atmos
main`), every file a module (123 imports, no include), the helpers in
src/base.atm, four calls through _G for cycles. The author decided pin
off (atm=[pin=:off]) for now: the references between entities (a pub kept
by an outer table, an entity in an event) break the new rules of pin;
their redesign waits for the discussion of pin/out with him. 38 runs,
units, data identical (plain and ASAN); screens identical.

#26 (modules, idiomatic) `src/base.atm`: a module of small helpers
(timers, chance, stats) that ends with the table of its names; every
module that uses them imports it, and no file sees what it does not
import.

#27 (modules, bad) the head of most modules, e.g. `src/hud.atm:1-21`:
`val m_base = import "base.atm"` then `val timer, timer_tick, ... =
m_base.timer, m_base.timer_tick, ...`, ten such pairs, generated; and
`_G.power_activate(...)` in hero and ai, set by combat (a cycle). Why: the
names are copied one by one to keep the bodies unchanged, and a cycle of
the game (the hero acts through combat, combat hits the hero) is hidden
in a global. Better: modules whose value is their table (`val hud = import
"hud.atm"`, uses `hud.x`), and the cycles broken by structure (the hero
told by an event, not by a call), in #21 (b).

#25, after: the branch of strict pin (asked by the author) passed, and was
merged once atmos-pin#36 reached lang main: the references from outer
places to entities keep the task (set :out) and read its pub; the hero is
a pinned task; the enemies are the pinned pool itself (spawn order). Then
the new command line (890790c) and the renames of #178 (024ea1d).

#28 (strict pin, idiomatic) `src/play.atm`, MapRun: `pin es = tasks()`,
then `set :out hud.ens = es`: the pool is the list of the enemies, in
spawn order; no vector beside it, and the HUD sees it while the map lives.

#29 (strict pin, bad) `src/base.atm`, ref_set/ref_get, used as
`m_base.ref_set(hz, "src", src)` and `m_base.ref_get(hz.src)`. Why: a
helper for what the place should say itself; it tells a task from a table
by `r.pub != nil`, and passes the field as a string for `set :out t@k`.
Better: every source a task (the StatBlock of an event in a task of its
own), then `set :out hz.src = src.task` at the place.


#30 F6, after the game over menu (its window, title, Continue and Save &
Exit drawn, Save & Exit clicks to nothing; the action bar frozen while it
shows): the whole screen equals the original's up to the click of
Continue. Left: the box "Loading..." of a map change (respawn-ice_hall
455). The hero lay dead after the respawn (respawn-ice_hall 460): Stance
did not clear `h.next`, and broke to itself each frame; fixed.

#31 (game over, idiomatic) `src/hud.atm`, hud.draw_button: the row of
the image chosen by one `ifs` (pressed, hover, else) and the label
centered in it; the state is read, the drawing does not decide it.

#32 (game over, bad) `src/hud.atm`, hud.button_click: a button is a
table with `hover` and `pressed`, polled each frame by the logic of the
menus. Why: WidgetButton::checkClick as is, a state machine spread over
frames by flags. Better: a task per button, `await` the press inside, then
the release, and `emit` its click; kept as is for now because the menus'
logic runs at a fixed place of the frame (MenuManager::logic) that the
traces fix.

#38 `state` and `next` (2026-12-17). `state` is printed by the trace, so
it is output of the oracle as well as a test of the decisions; `next` is
the request of combat, taken by the action at its next step, the last
one of a frame winning. Options were: 1 keep both, documented; 2 an event
per request (the hold until the step comes back as a local); 3 the
decisions inside the actions (a redesign of the AI). The author left it
to this session: 1.
