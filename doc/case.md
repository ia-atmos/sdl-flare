# Case study

Behaviors of Flare, each with the code of the original (flare-engine at
56c747a), the code of the port, and what changed. Chosen from the five
patterns of PORTS.md (section 12): a signal, a state machine, a
lifespan, a continuation between screens, a dispatch; and the hardest
behavior of the slice. Every port excerpt keeps the trace of the
original identical (`tst/run.sh`).

## 1. A signal: "Your health is low!"

The message shows once, when the life of the hero drops below 20%.

Original (`Avatar.cpp`): an edge, found by comparing the life of this
frame with a copy of the last one, kept in a field for that purpose.

```cpp
// Avatar::logic
if (isDroppedToLowHp()) {
    if (isLowHpMessageEnabled())
        logMsg(msg->get("Your health is low!"), MSG_NORMAL);
    ...
}
// we can not use stats.prev_hp here
prev_hp = stats.hp;

bool Avatar::isDroppedToLowHp() {
    float hp_one_perc = std::max(stats.get(Stats::HP_MAX), 1.f) / 100.0f;
    return (stats.hp/hp_one_perc < low_hp_threshold)
        && (prev_hp/hp_one_perc >= low_hp_threshold);
}
```

Port (`src/hero.atm`): the edge is two awaits in sequence.

```
task LowHp (h) {
    val func low () { ... fl.f32(h.hp / one) < 20 }
    loop {
        await :hero.prologue -> filter \{ !low() }
        await :hero.prologue -> filter \{ low() }
        set h.log_msg[+] = ["Your health is low!", false]
    }
}
```

`prev_hp` is gone: where the original needs the past value to see the
edge, the task is at the line after "not low". The comment of the
original ("we can not use stats.prev_hp here") shows the cost of the
copy: two fields of the same name, updated at different points.

## 2. A state machine: a button

`WidgetButton` of the game over: pressed by MAIN1 inside it, a click
when MAIN1 is released still inside.

Original (`WidgetButton.cpp`): two flags, `pressed` and `hover`, polled
by `checkClickAt` once per frame, and read by `render` to choose the row
of the image.

```cpp
bool WidgetButton::checkClickAt(int x, int y) {
    hover = Utils::isWithinRect(pos, mouse) && inpt->usingMouse();
    if (inpt->lock[Input::MAIN1]) return false;
    if (pressed && !inpt->lock[Input::MAIN1] && ... && Utils::isWithinRect(pos, mouse)) {
        pressed = false;
        return true;
    }
    pressed = false;
    if (inpt->pressing[Input::MAIN1]) {
        if (Utils::isWithinRect(pos, mouse)) {
            inpt->lock[Input::MAIN1] = true;
            pressed = true;
        }
    }
    return false;
}
```

Port (`src/hud.atm`): the two states are two phases of a task, each
under a label; each phase draws itself, so the render does not test a
flag. The menu reads the label to know a click: a button at `::down::`,
MAIN1 released, the mouse inside.

```
task hud.Button (b) {
    ::live::
    loop {
        ::up::
        par :any {
            loop { await :hud.button ; hud.draw_button(b, if b.hover => 2 => 0) }
        } with {
            await :hud.click -> filter \{
                set b.hover = hud.button_inside(b)
                !fl.locked(fl.Input.MAIN1) && fl.pressing(fl.Input.MAIN1) && b.hover
            }
        }
        fl.lock(fl.Input.MAIN1, true)
        ::down::
        par :any {
            loop { await :hud.button ; hud.draw_button(b, 1) }
        } with {
            await :hud.click -> filter \{
                set b.hover = hud.button_inside(b)
                !fl.locked(fl.Input.MAIN1)
            }
        }
    }
}

func hud.click (t, b) {
    (tag(data.path(t)[0]) == :down) && !fl.locked(fl.Input.MAIN1) && hud.button_inside(b)
}
```

`pressed` is gone. `hover` stays as data: it is what is drawn. The
original resets `pressed` on two paths (the click and the fall-through);
in the port, leaving the phase is the reset.

## 3. A lifespan: the delay and the cooldown of an event

An event of a map (a trap, a door, a teleport) may wait a delay before
it runs, and a cooldown before it may run again.

Original (`MapRenderer.cpp`, `EventManager.cpp`): two timers per event,
ticked by the map in a fixed order, tested by `executeEvent`; and a
delayed run is a copy of the event, pushed to a second list.

```cpp
// MapRenderer::logic
for (it = events.begin(); it < events.end(); ++it) {
    if (!it->delay.isEnd()) it->delay.tick();
    else                    it->cooldown.tick();
}
for (it = delayed_events.end(); it != delayed_events.begin(); ) {
    --it;
    it->delay.tick();
    if (it->delay.isEnd()) {
        eventm->executeDelayedEvent(*it);
        it = delayed_events.erase(it);
    }
}
// EventManager::executeEventInternal
if (!ev.delay.isEnd() || !ev.cooldown.isEnd()) return false;
if (ev.delay.getDuration() > 0 && !skip_delay) {
    ev.delay.reset(Timer::BEGIN);
    mapr->delayed_events.push_back(ev);
    ev.cooldown.reset(Timer::BEGIN);
    return !ev.keep_after_trigger;
}
```

Port (`src/event.atm`): an event is a task; the delay and the cooldown
are one wait after it runs (the cooldown ticks only once the delay is
over, so the two add up); the copy is a task that waits the delay.

```
task event.Event (ev, ds) {
    ...
        loop {
            val p = await :event.walk -> filter \{ event.fires(ev, it) }
            if ev.delay > 0 {
                spawn @ds event.Delayed(ev)
            } else {
                event.run(ev, p.w, p.h)
            }
            until !ev.keep
            loop _ in (ev.delay + ev.cooldown) {
                await :event.logic
            }
        }
    ...
}

task event.Delayed (ev) {
    loop _ in (ev.delay - 1) { await :event.due }
    val p = await :event.due
    event.run(ev, p.w, p.h)
}
```

Gone: the two timers, `skip_delay` (a flag set around one call), the
list of copies, and the removal of an event that is not kept (the task
ends). While it waits, an event does not answer the walks, which is the
test of both timers at the top of `executeEventInternal`.

## 4. A continuation between screens: the maps

A teleport to another map ends the map; the next one loads with the
hero. The first map of the game is not saved; a respawn clears the log.

Original (`GameStatePlay.cpp`, `MapRenderer.cpp`): the map is an object
that is reloaded in place; what the next load must know crosses it in
fields: `teleportation`, `teleport_mapname`, `is_first_map_load`, and
the `respawn` of the hero, set on one map and read on the next.

```cpp
void GameStatePlay::checkTeleport() {
    if (mapr->teleportation || pc->stats.teleportation) {
        ...
        if (mapr->teleportation && !mapr->teleport_mapname.empty()) {
            std::string teleport_mapname = mapr->teleport_mapname;
            mapr->teleport_mapname = "";
            ...
            mapr->load(teleport_mapname);
            ...
            else if (eset->misc.save_onload) {
                if (!is_first_map_load)
                    save_load->saveGame();
                else
                    is_first_map_load = false;
            }
        }
        ...
```

Port (`src/play.atm`): a map is a task, `MapRun`, whose result is where
to go next; the game is a loop that awaits one map after the other.

```
spawn {
    var dest = [map = path, pos = pos, how = :first]
    loop {
        set dest = await MapRun(dest.map, dest.pos, h, dest.how)
    }
}
```

`how` (`:first`, `:respawn`, or nil) is an argument of the next map, not a
field that outlives it. Everything a map spawns (enemies, events, loot,
its draws) is in its pools and ends with it.

## 5. A dispatch: the components of an event

An event runs its components in the order of its file: a message, a
status, a teleport, a spawn, a power.

Original (`EventManager::executeEventInternal`): one `if` per type,
against `ec->type`, over the list of components.

Port (`event.run`): a `match` over the same list, in the same order.

```
loop _, c in ev.comps {
    match c.type {
        ("msg") => { set h.log_msg[+] = [c.s, true] }
        ("set_status") => { set campaign.status[parse.key(c.s)] = true }
        ("intermap") => { set w.teleport = [map = c.s, pos = ...] }
        ...
    }
}
```

Nothing changes here: a dispatch over data stays a dispatch. What
changed is around it: who calls it, and when (sections 3 and 6).

## 6. The hardest: walks in reverse, over tasks

The original walks its lists of events and of loot from the last item,
and removes an item during the walk; the hotspots and the pickup stop at
the first match; the delayed copies that are due in the same frame run
the last pushed first. Each order is in the draws of the generator, so
the trace depends on it.

A pool of Atmos runs in the order of spawn and has no reverse walk. The
port keeps each order:

- the events are spawned in reverse at the load, so that the order of the
  pool is the walk of the original (`event.spawn`);
- a walk emits to each task (`emit @t :event.walk(p)`), and the task
  decides by the payload whether it runs; a walk that stops at the first
  match (the hotspots) reads each task instead, its label (`::ready::`)
  and its data, and emits only to the one it chose;
- an item that the original removes is a task that ends, which the pool
  skips;
- for the stacks of loot, spawned as they drop, and for the delayed
  events, the walker copies the pool to a vector and emits from its end
  (`loot.reversed`, `event.logic`).

No walk asks a task a question with an event that comes back: it reads
the task (its label by `data.path`, or its fields), and emits only an
action. The cost: a vector per walk, and an emit per item where the
original reads a field. The gain: the timers, `inside`, `on_ground`, and the
queue of copies are gone (doc/state.md).
