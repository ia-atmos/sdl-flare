# The hero's state as labels (study, 2026-12-18)

The author's review proposes one source of truth for the hero's phase: the
labels of the hero task. Code outside the task sends an order to the task and
reads its label. This needs `t ?? ::lbl::` (atmos#231). This page studies
the change before #231 lands.

## Today: who writes and who reads

`h.state` (the numeric state of the original) and `h.next` (an order picked
up at the next `:hero.step`) are written here:

| Where | Writes | When |
|---|---|---|
| hero.atm Stance, Move, HPower, HHit, HDead | `h.state` on entry, `h.next = nil` | an action starts |
| hero.atm, the action queue | `h.next = [act=HPower, power, target]`, `h.state = POWER` | a power is queued, if in stance or move |
| combat.atm `take_hit` | `t.state = HIT/DEAD`, `t.next = [act=t.act_hit/act_dead]` | a hazard hits (hero or enemy) |
| effect.atm `effect.take` | `e.state = DEAD`, `e.next = [act=e.act_dead]` | an effect kills (hero or enemy) |
| play.atm, respawn | `hp.state = STANCE`, `hp.next = [act=hero.Stance]`, `hp.corpse = false` | after the trace of the load |
| hero.atm HCorpse | `h.corpse = true` (the state stays DEAD) | the death animation ended |

And read here:

| Where | Reads |
|---|---|
| each action, after `await :hero.step` | `h.next` → `break h.next.act` |
| the action queue | `state ∈ {STANCE, MOVE}` |
| play.atm:165 `play.actions` | `state ∉ {POWER, HIT}` |
| combat.atm:325 `take_hit` | `state ∈ {DEAD, CRITDEAD}`: no hit |
| play.atm `play.trace` | `state`, printed when it changes |
| hud.atm (4 sites) | `h.corpse` |

The AI does not read the hero's state; it reads `hero_st.hp > 0`.

## Timing that the labels must keep

- An order takes effect at once in `h.state`, but its action starts only at
  the next `:hero.step`. Between the two, the old action waits on
  `:hero.step` and does nothing. The trace of that frame already prints the
  new state, so the new label must be reached when the order is sent, and
  its body must then wait for `:hero.step`. HHit, HDead and HPower run their
  first frame inside the step that started them. A synchronous emit followed
  by `::hit:: await :hero.step` keeps the same order.
- Orders can stack in one frame, for example a hit and then a death from two
  hazards, or a power queued and then a hit. Today the last write wins.
  So each label that waits for its step must also be aborted by a later order.
  The order event must be watched around the whole phase, not only around
  stance and move.
- Combat checks that the target is dead right after another hit killed it
  in the same frame. The order must therefore be synchronous: the emit has
  to land on `::dead::` before the next hazard.
- `effect.take` runs inside the hero's own logic loop (`effect.damage(h)`).
  The emit `@(h.task)` comes from inside the task, so it must reach the
  action's child task.
- The internal transitions (Stance→Move, Move→Stance, HPower→Stance at the
  last frame, HHit→Stance, HDead→HCorpse) are not orders. They stay as the
  value of each action. A Stance reached that way waits for the next step
  before it acts, as today.

## Sketch

```
;; the action task of Hero
loop {
    val o = watching :hero.order {
        var act = Stance
        loop { set act = await act(h, turning) }     ;; ::stance:: ::move:: ...
    }
    ;; o: [act=:power/:hit/:dead/:stance, ...]; the next order aborts it
}
```

Every action keeps its own label (`::stance::`, `::move::`, `::power::`,
`::hit::`, `::dead::`, `::corpse::`), and `hero.state(h)` maps the current
label to the original code (`::corpse::` → DEAD) for the trace and for
`play.actions`. The orders from outside are:

| From | Order |
|---|---|
| the action queue | `:power [power, target]` if `h.task ?? ::stance::` or `::move::` |
| take_hit / effect.take, hero | `:hit`, `:dead` |
| respawn | `:stance` |

Fields that go:

| Field | What replaces it |
|---|---|
| `h.state` | the label |
| `h.next` | the order event |
| `h.act_hit`, `h.act_dead` | the order names |
| `h.corpse` | `h.task ?? ::corpse::` |

Enemies keep `state`/`next`; see doc/state.md, "Left, and why". So
`take_hit` and `effect.take` split on `t.hero`, and the dead check becomes
`base.dead(t)`.

## Open points

- `?? ::lbl::` must answer for a label nested inside `watching` and inside
  the awaited action. If it only looks at the top label, `hero.state` falls
  back to `data.path`.
- The first trace line (`spawn 0 … state`) is printed before the action
  task runs its first step. The label must already be `::stance::` at that
  moment, as the initial `state = STANCE` is today.
