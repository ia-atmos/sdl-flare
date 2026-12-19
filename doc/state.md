# State variables

Every state enum, timer, and flag of the C++ that the port covers, and
what became of it. Allowed as state: positions, stats, the inventory,
the statuses of the campaign, and what the HUD shows.

## The hero (`Avatar`, F4)

| Original | Kind | In the port |
|----------|------|-------------|
| `stats.cur_state`: `ENTITY_STANCE`, `ENTITY_MOVE` | enum, `switch` per frame | the label of the hero (`::stance::`, `::move::`), each a loop over the steps of the hero (`src/hero.atm`) |
| `set_dir_timer` | timer, ticked per frame, reset when the keys are released | the task `Turning`: after a turn, 6 steps or the release of the keys |
| `teleport_camera_lock` | flag | `camera_lock` of the hero, until the camera is near (kept: it gates the input) |
| `activeAnimation`: `cur_frame`, `sub_frame`, `sub_frame_f`, `times_played`, `reverse_playback` | counters, advanced per frame | a cursor (`anim.cursor`), advanced by the hero in each frame: what frame to draw, as a position |
| `stats.pos`, `stats.direction` | position | `x`, `y`, `dir` of the hero (positions) |

The hero has no `state`, `next` or `corpse`: its state is its label,
read with `h.task ?? ::x::`, and `hero.state` maps it to the number of
the original only for the trace. An order from outside is an event at
the hero (`:hero.power`, `:hero.hit`, `:hero.dead`, `:hero.respawn`),
accepted only by the watching of the phases where it is valid: the hero
reaches the label at once and the action starts at the next step
(doc/hero-labels.md).

## The enemies (`EntityBehavior`, F5)

| Original | Kind | In the port |
|----------|------|-------------|
| `stats.cur_state`: `ENTITY_STANCE`, `MOVE`, `POWER`, `HIT`, `DEAD` | enum, `switch` in `updateState` | the label of the enemy (`::spawn::`, `::stance::`, `::move::`, `::power::`, `::joined::`, `::hurt::`, `::dying::`), under nested watchings of the orders (`src/ai.atm`, doc/enemy-labels.md) |
| `activated_power`, `instant_power` | pointer, flag | the argument of `EPower` |
| `corpse` | flag | the label `::corpse::` of the enemy, then `::gone::` |
| `in_combat`, `join_combat`, `los`, `encountered`, `fleeing`, `move_to_safe_dist`, `collided` | flags, per frame | fields of the enemy: the perception of the frame, tested in the order of the original, which decides the order of the draws |
| `cooldown`, `cooldown_los`, `turn_timer`, `waypoint_timer`, `flee_timer`, `flee_cooldown_timer`, `path_found_fail_timer`, the cooldowns of the AI powers | timers, ticked per frame | timers of the enemy (`timer`, `timer_tick` in `src/ai.atm`): still state |
| `effects` (`EffectManager::effect_list`, with a timer per effect) | list walked per frame | a task per effect in a pool of its entity (`src/effect.atm`), which sets the status while alive |
| hazards (`HazardManager::h`, each with `lifespan`, `delay_frames`) | list walked per frame | a task per hazard in a pool, walked in reverse as the original (`src/combat.atm`, a77e68e) |

## The hero, in combat (F5)

| Original | Kind | In the port |
|----------|------|-------------|
| `cur_state` `ENTITY_POWER`, `ENTITY_HIT` | enum | the labels `::power::` and `::hurt::` of the hero (`src/hero.atm`) |
| `action_queue` | vector, filled by the action bar | `actions` of the hero, taken in its frame |
| `power_cast_timers`, `stats.cooldown` | timers | `casting` and `cooldown` of the hero: still state |

What stays as state is what the original tests in a fixed order each
frame, with draws of the generator between the tests: making it a task
that awakes on its own would change the order of the draws.

## Review against PORTS.md (2026-12-16)

The rule of `lang/.claude/plans/PORTS.md`, section 2: a `var`, a field,
or a C static that is only read by an `if` or a `match` to decide what
to do next is a state variable, and goes.

### Removed

| Was | Now | Commit |
|-----|-----|--------|
| `state_timer` of an enemy (never set: no `state_duration` in the slice) | gone | 4e3c736 |
| `path_fails` of an enemy (a counter against a threshold of 1) | the timer begins at a failed search | 4e3c736 |
| `skip_delay` of the world, set around one call | the argument `now` of `event.execute` | 851c3b6 |
| `play.first_load` (`is_first_map_load`) | the argument `how` of `MapRun` (`:first`) | c3a4938 |
| `respawn` of the hero, across two maps | `how = :respawn`, carried by the teleport into the next `MapRun` | c3a4938 |
| `prev_hp` of the hero (the edge of low life) | the task `LowHp`: awaits above 20%, then below, then logs | abd2694 |
| `keep` of an event, set by `executeEvent` | set at the load (`repeat=` is data) | f4d69c5 |
| `corpse` of the hero as control (tested in `HDead`) | the action `HCorpse`, which `HDead` returns | 2868513 |
| `continue_clicked`, `respawn_request` of the hero | a click of Continue requests the respawn at once | 2868513 |
| `corpse` of an enemy as control (tested per frame) | the life is a `par :any` that ends when `EDead` returns `:corpse`; then the corpse waits | de8d24e |
| `encountered` of an enemy (first-time flag) | a first phase: until the hero is near, or a hit (`:enemy.encounter`) | 74a324b |
| `in_combat`, `join_combat` of an enemy | the phases out of combat and in combat; a hit provokes (`:enemy.provoke`); `in_combat` stays only as data for the minimap | ce1aacc |
| `fleeing`, `los` of an enemy (fields used within one frame) | values of the frame, given by `ai_find_target` | 611dd3d |
| `corpse_timer` of an enemy | the corpse lasts its frames in a loop that awaits, then is `gone` | 111b4c4 |
| `game_over` of the hero | the menu shows with the corpse: Continue respawns in the same frame, before the render | 4dd5d49 |
| `death_penalty`, `equip_changed` of the hero | tasks of the hero that await their point of the next frame (`:hero.inventory`, `:hero.menus`) | 2ed6c69 |
| `hud.map_change` | a task of the map that prerenders the minimap at its first render | ebd8192 |
| `timeout` of the enemy menu (a timer ticked by the HUD) | the task `hud.EnemyMenu`: its frames, restarted by each focus | b984c52 |
| events: `inside` (on_leave), the timers `delay` and `cooldown`, the queue `delayed` | a task per event (`event.Event`), spawned in reverse so the walk is the order of the pool; the delay and the cooldown are its phases, and so is the inside of on_leave; a delayed event is a task (`event.Delayed`), the last first | cf809c4 |
| `on_ground` of a stack of loot | a task per stack (`loot.Stack`): it flies until its animation lands, then is on the ground; the reverse walks go over the pool in reverse | dbaf9fa |
| `pressed` of a button of the game over | a task per button (`hud.Button`): up, then down until MAIN1 is released; each phase draws itself | 6001c02 |
| C: `FL_TANIMS[].cur`, `duration` (tile animations) | a task per animated tile (`map.TileAnim`), which sets the clip of its tile in C | 1a035c3 |
| hazards: `delay`, `lifespan`, `active` | a task per hazard (`Hazard`): its delay, then its lifespan, in steps; dangerous until a hit that stops it | a77e68e |

The corpse of the hero and of an enemy is its label `::corpse::`; the
render and the HUD read it. `critdie` of an enemy is data: how it died,
for the number of the trace (DEAD or CRITDEAD).

### Left, and why

Each was weighed for removal; the author left the choice to this
session (2026-12-17: "va em frente sem me perguntar"), and these stay,
each with its reason and what would remove it.

| Variable | Kind | Why it stays | What would remove it |
|----------|------|--------------|----------------------|
| `move_to_safe_dist` of an enemy (the flight) | mode across frames | set by `checkMove` and cleared by `checkMoveStateMove` or the stance; it outlives the combat phase, so it does not nest in it | a phase of the move, with the decisions inside the actions |
| `collided`, `path_found`, `path`, `chance_path` of an enemy | the path search | data of the search of the original, kept between frames | none: data |
| the timers that gate a choice: `cooldown` and the `cd` of each power, `cooldown_los`, `flee_timer`, `flee_cooldown`, `turn_timer`, `path_fail_timer`, `waypoint_timer`, `cooldown_hit`; of the hero `cooldown` and `casting` | counters | one condition among others in the decision of a frame (#33, answered: kept as data) | none chosen |
| the queues that the original applies at a fixed point of a frame: `teleport` of an entity (doUpkeep), `fx_add` and `fx_remove` (the effects, at the logic of the stats), `actions` of the hero (the action queue), `log_msg` of the hero, `teleport` of the world | queues | each is filled anywhere in the frame and taken at one point of the next logic, in the order of the original; the taker is the logic of that frame, not a phase waiting for it (review of 2026-12-19, doc/doubts.md 9) | an event that the taker holds until its point: the hold would be a queue of the same kind |
| `camera_lock` of the hero, `can_turn` of `Turning` | gates | one condition among others in the moves of a frame, as the timers above (`teleport_camera_lock`, `set_dir_timer`) | as the timers |
| `hover` of a button | flag | drawn (its row), and tested by the press | none: data |
| `life` of a combat text | age | drawn (its fade and its rise), and read by the merge of texts | none: data |
| C: `FL_PRESSING`, `FL_LOCK`, `FL_UNPRESS` | input | the input of the original (InputState), polled by every reader, and locked by the one that takes a press; the device, as the mouse position | a task per key; each reader would still poll it |
| C: `FL_SHAKE_TIMER` | timer | the C translation of `Camera::logic`, whose shake draws from the generator inside it (#36) | the camera in Atmos |
| C: `FL_DRAWN_HERO` | flag in one render | the C translation of `MapRenderer::drawn_hero`, read by the alpha of the walls in the same render (#36) | the render in Atmos |
