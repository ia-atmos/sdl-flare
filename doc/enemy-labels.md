# The enemy's state as labels (2026-12-19)

Done with lang 6842f5be. The structure accepts only the valid orders.
`state`, `next`, `corpse` and `gone` of the enemy are gone, along with
the actions `EStance` and `ESpawn`, the dispatch `ai_act`, and the
checks after each step. `ai_check_power` decides only in `::ctl::`
(stance or move). `ai_check_move` reads `::stance::` and `::move::`.
Combat, the HUD and the focus read `::alive::`, `::power::`,
`::corpse::` and `::gone::`. The trace reads `ai_state`. The suite is
identical, plain and ASAN.

```
::alive::
set ok, d = watching :enemy.dead {                  ;; any live phase
    ::busy::
    set ok, o = watching :enemy.join {              ;; any live phase
        ::spawn::
        set ended = watching :enemy.hit {
            ...the spawn, if the enemy spawns...
        }
        if ended {
            goto [::turn::, [::act::]]              ;; not hit: no hurt
        }
        ::turn::
        loop {
            ::hurt::
            await EHit(e)                           ;; a hit again restarts it
            ::act::
            watching :enemy.hit {                   ;; stance, move, power
                ::cycle::
                loop {
                    ::ctl::
                    set ok, o = watching :enemy.power {     ;; stance or move
                        ::moving::
                        loop {
                            ::stance::
                            watching :enemy.move { ... }
                            ::move::
                            watching :enemy.stance { ... }
                        }
                    }
                    ::power::
                    await :enemy.step
                    await EPower(e, o.power)
                }
            }
        }
    }
    ::joined::
    set ended = watching :enemy.hit {
        await :enemy.step
        await EPower(e, o.power)
    }
    goto (if ended => [::busy::, [[::turn::, [::act::]]]] => [::busy::, [[::turn::, [::hurt::]]]])
}
::dying::
...EDead...
::corpse::
...its frames...
::gone::
```

| Order | From | Accepted in |
|---|---|---|
| `:enemy.power [power]` | `ai_check_power` | `::stance::`, `::move::` |
| `:enemy.move` | `ai_move_stance` | `::stance::` |
| `:enemy.stance` | `ai_move_move`, `ai_check_move` | `::move::` |
| `:enemy.join [power]` | the frame, just before `:enemy.step`, if no power was decided | any live phase |
| `:enemy.hit` | `take_hit` | `::spawn::`, `::act::` (stance, move, power), `::hurt::` (restarts), `::joined::` |
| `:enemy.dead [crit]` | `take_hit`, `effect.take` | any live phase |

Decisions (doc/doubts.md 4 and 5): the spawn follows the author's shape
of 2026-12-18. The hit is a subtask (`EHit`) at the start of the loop,
and a spawn that ended skips it with a `goto`. The join is emitted at
the step, as `next` was read there. The names stay in English, as in
the rest of the code and in the hero.

Below is the proposal as it was written before the change.


This is the transition table and nested skeleton for the enemy of
`src/ai.atm`. PORTS.md section 0 asks for both before the code. The
code waits for the author's review.

## Today

`e.state` is written by the decisions of the frame (`ai_check_power`,
`ai_check_move` and its helpers), by combat (`take_hit`), by
`effect.take`, and by the actions on entry (`ESpawn`, `EPower`, `EHit`,
`EDead`). `e.next` is a request that the action reads after each
`:enemy.step`. `EStance` covers both stance and move: it only picks the
animation from `e.state`. It is read in these places:

| Where | Reads |
|---|---|
| `ai_find_target`, `ai_check_move` | dead: no decision |
| `ai_find_target` (flee) | stance |
| `ai_check_power` | stance or move: may decide a power |
| `ai_check_move` | stance → `ai_move_stance`; move → `ai_move_move`; out of combat, move → stance |
| `combat.take_hit` | dead: no hit; power: the cooldown begins |
| hud.atm:644, play.atm:111 | dead (the focus, the list) |
| `play.trace` | the number, printed |

## Transitions

| From | Event | To | Today |
|---|---|---|---|
| spawn | last frame of the animation | stance | `ESpawn` |
| stance | `ai_move_stance` moves | move | `set e.state = MOVE` |
| move | `ai_move_move` stops, a wall, or out of combat | stance | `set e.state = STANCE` |
| stance, move | `ai_check_power` decides a power | power | `next = power`, `state = POWER` |
| any live phase | join of combat with an `on_join_combat` power | power | `next = power` only: the state changes at the step |
| power | last frame | stance | `EPower` |
| any live phase | hit (poise fails) | hit | `take_hit`: `state = HIT`, `next = hit` |
| hit | last frame | stance | `EHit` |
| hit | hit again | hit, from its start | `next = hit` |
| any live phase | death | dying (or critdying) | `take_hit`, `effect.take` |
| dying | last frame | corpse | `EDead` returns its frames |
| corpse | its frames | gone | the loop of `Enemy` |

Two rules from today hold across the table:

- **An order starts its action at the next step.** Combat orders come
  between frames, so the action waits for `:enemy.step`. A decision of
  the frame lands just before the step of the same frame.
- **In one frame, the last order wins.** The order in a frame is join,
  then `ai_check_power`, then `ai_check_move`, then the step.

The join is the one irregular row. It does not change the state when it
is made. So `ai_check_move` in the same frame still sees stance and may
move the enemy, and `ai_check_power` may still replace the join's power.
Its label must therefore not change until the step. The proposal is that
the frame keeps the join's power in a local, and emits it just before
`:enemy.step` if `ai_check_power` decided nothing.

## Skeleton

```
::alive:: watching :enemy.dead {                ;; [crit]: any live phase
    ::fight:: loop {
        ::busy:: set ok, p = watching :enemy.join {    ;; any live phase
            ::up:: watching :enemy.hit {        ;; spawn, stance, move, power
                ::born:: ...                    ;; spawn, only at the start (see below)
                ::act:: loop {
                    ::ctl:: set ok, p = watching :enemy.power {   ;; stance or move
                        ::cycle:: loop {
                            ::stance:: watching :enemy.move {
                                loop { await :enemy.step ; ai_anim(e, "stance") }
                            }
                            ::move:: watching :enemy.stance {
                                loop { await :enemy.step ; ai_anim(e, "run") }
                            }
                        }
                    }
                    ::power:: await :enemy.step ; loop { ... ; until last ; await :enemy.step }
                }
            }
            ::hurt:: loop {                     ;; a hit again restarts it
                ::hit:: val ended = watching :enemy.hit {
                    await :enemy.step ; loop { ... ; until last ; await :enemy.step }
                }
                until ended
            }
        }
        ::joined:: await :enemy.step ; loop { ... }    ;; the power of the join, then stance
    }
}
::dying:: ...                                   ;; or ::critdying:: by the payload
::corpse:: loop _ in frames { await :enemy.logic }
::gone:: await false
```

The logic of the frame (the second branch of `Enemy`, unchanged in
shape) emits orders instead of writing `state` and `next`:

| Today | Becomes |
|---|---|
| `ai_check_power`: `set e.next = [power]`, `set e.state = POWER` | `emit @(e.task) :enemy.power [power]` |
| `ai_move_stance`: `set e.state = MOVE` | `emit @(e.task) :enemy.move` |
| `ai_move_move`, `ai_check_move`: `set e.state = STANCE` | `emit @(e.task) :enemy.stance` |
| `ai_find_target`: `set e.next = [power]` (join) | returned; `emit :enemy.join [power]` before the step, if no power was decided |
| `take_hit`: `HIT`, `DEAD`, `CRITDEAD` | `:enemy.hit`, `:enemy.dead [crit]` |
| `effect.take`: `DEAD` | `:enemy.dead [false]` |

These go: `state`, `next`, `corpse` and `gone` of the enemy, and the guards
(stance or move in `ai_check_power`; the state checks in `ai_check_move`,
which become the watchings). The reads become `e.task ?? ::alive::`,
`?? ::power::` and `?? ::stance::`. The trace maps each label to its
number, with `::dying::`/`::critdying::` giving DEAD/CRITDEAD, and
`::corpse::` and `::gone::` giving the number of the death.

## Open points

1. **Spawn.** It is the first phase only. A hit, a death or a join ends
   it, and it does not come back. The skeleton puts `::born::` at the
   start of `::up::` and needs a way to skip it on the next turns: either
   a goto path at the start, or `::born::` outside the `::fight::` loop
   under its own watchings of hit and join. I recommend the second (no
   flag), at the cost of repeating the two watchings around one phase.
2. **The join emitted at the step.** This keeps "the state changes at
   the step". The other way is `:enemy.join` landing at once, as the
   others do. That would move a step of `ai_check_move` (the enemy moves
   in the frame of a join today), and the trace would differ. I
   recommend the step.
3. **Stun.** A stunned enemy decides nothing and gets no step. Orders
   from combat still land on their labels at once, as for the hero.
   Today `state` changes at once too, so the trace is the same.

## Decided (the author, 2026-12-18)

Point 1, the spawn. The hit is a subtask `Ferido`, which restarts on a
new hit. The loop starts with it. A spawn that ended skips it with a
`goto`. Names are in Portuguese, and each label is on a line of its own:

```
task Inimigo (e, nasce) {
    ::nascendo::
    var nasceu = watching :golpe {
        if nasce {
            ...
        }
    }
    if nasceu {
        goto ::parado::
    }
    loop {
        ::ferido::
        await Ferido(e)
        ::parado::
        watching :golpe {
            loop { ... }
        }
    }
}
```

This assumes two changes in the language that are coming: a label after
a declaration, and a `goto` into a loop with no outer label. The code
waits for them. Point 2 (the join) is not decided yet.
