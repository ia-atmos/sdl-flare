# Doubts of the general review (2026-12-19)

The review was done without asking the author (atmos, 2026-12-19). Each
doubt was decided on the conservative side and is logged here: what,
the options, the choice, and why.

1. **A `match` over a text (MIGRATE 9.2).** First choice: cases that
   are lambdas, `\{ is.deep(it, "r") } => ...`, which left about 470
   `is.deep` in the port. The author found that suspicious (2026-12-19):
   a text of the data that the code tests is a name, so it should be a
   tag, converted once where it enters. Choice now: `ini.load` gives the
   names of sections and keys as tags (`ini.key`), and each parser
   converts an enumerated value with `parse.tag` (a tag, or nil if the
   text is empty or not a name, which no case matches, as the original
   ignores a value it does not know). The code then compares tags with
   `==` and tag cases; the class of the hero and the keys of a mod's
   `settings.txt` are tags too. Only real texts are compared as texts:
   paths, mod names, the region title, messages, and the INI syntax and
   the boolean and duration suffixes, at the point where the text is
   read (12 sites). Since lang 7044fc00 (MIGRATE 9, sub) `??` compares
   texts by content again, so these sites use `??` instead of `is.deep`.
2. **env-sdl's `sdl.image(path, keep)` became `sdl.image(path, opts)`.**
   The message said there was no API change. Choice:
   `sdl.image(path, [keep = as_file])`, the same meaning. Reported to
   atmos.
3. **`is.in` over texts (MIGRATE 9.7).** `ini.resolve` looked a mod up by
   name with `is.in`, which compared texts by identity between qqbytes
   and sub. Choice then: a loop with `is.deep` (`ini.has`). Since sub,
   `is.in` compares texts by content, so `ini.resolve` uses `is.in`
   again. The other `is.in` sites compare numbers or distinct tags.
4. **The spawn of an enemy (the author, 2026-12-18).** Options: a goto
   over the spawn, a subtask for the hit, a flag. Choice: the shape the
   author asked for, with a subtask `EHit` at the start of the loop and a
   `goto` that skips it when the spawn ended. One deviation: the payload
   goes to a `var` declared before the labels (a label may not follow
   `val _, p = watching`).
5. **The join of combat (open question 2 of the enemies).** Options:
   (A) emit `:enemy.join` just before the step, if no power was decided
   in the frame; (B) emit it at once, as the other orders. Choice: A.
   Why: in the original the join does not change the state until the
   step, so `ai_check_move` still moves the enemy in that frame, and a
   power decided later wins. B changes the trace.
6. **Names of the labels and events.** The author asked for names in
   Portuguese in the examples of 2026-12-18. Choice: English in the code,
   as in the rest of the port and in the hero (CLAUDE.md: code in
   English).
7. **`critdie` of an enemy.** The trace prints DEAD or CRITDEAD for the
   dying, the corpse and the gone enemy. Options: two labels per phase
   (`::dying::`/`::critdying::`, and the same for corpse and gone), or a
   data field. Choice: the field `critdie`, set from the payload of
   `:enemy.dead`. It says how the enemy died and is never tested to
   decide what to do.
8. **Language: a `var` at the top of a `spawn {}` hid its labels from
   `??`.** Fixed on lang main (405299ac). The port keeps the var before
   `::acts::`, which works either way.
9. **The queues in fields** (`teleport`, `fx_add`, `fx_remove`, the
   action queue, `log_msg`, the world's `teleport`). Each one holds what
   the original queues and then applies at one fixed point of a later
   frame. Options: an event to the task that takes it, which would hold
   it until that point; or keep the queue. Choice: keep them, logged in
   doc/state.md "Left, and why". Why: the hold would be a queue of the
   same kind, and the order of the applications is what the trace checks.
10. **`ai_hit_power` of an enemy** was set by combat and never read. The
    on_hit power is not ported: no enemy of the runs has one. Choice: the
    field goes, and the draw of `base.ai_power(t, "on_hit")` stays,
    because it consumes the random generator.
11. **`visible` of the region title** was a phase kept in a field.
    Choice: the labels `::shown::` and `::faded::` of `hud.Title`; the
    draw reads `hud.title ?? ::shown::`.
12. **SHOULD `set-is-in`** (`is.in(x, [...])` for a literal set). The
    sets of the port were texts, which `is.in` compares by identity.
    With the keys as tags (doubt 1), the chain of the slots of the action
    bar became `is.in(k, [:slot, :slot_M1, :slot_M2])`.
13. **SHOULD `spawner-draws-random`, `draw-spawn-first`,
    `exclusive-ifs`, `constant-inline`.** Each one would move a draw of
    the random generator, or the order of the code of a frame, which the
    trace checks against the original (`rng` lines). Choice: not applied.
    Applied: `loop-no-var` (6 sites), `library-clamp-random`
    (`math.clamp`, 3 sites), and `print-literal` (1 site).
