# Time, loops and concurrency in Verse: practical rules

## Measure time, don't add it up

`Sleep(0.03)` lasts **at least one frame**, often more. A loop that does

```verse
loop:
    Sleep(0.03)
    set T += 0.03      # WRONG: drifts, the error accumulates
```

drifts further every iteration (this was the cause of a gauge that never matched its sound). Measure instead:

```verse
T0 := GetSimulationElapsedTime()
loop:
    Sleep(0.0)
    T := GetSimulationElapsedTime() - T0
    if (T >= Duration):
        break
    Gauge.SetProgress(T / Duration)
```

`Sleep(0.0)` = wait exactly one frame: the smoothest rate for UI animation.

## One loop per player, started once

Per-player loops (`spawn{PlayerLoop(P)}`) must be started **once**. Guard with a map (`Tracked[P]`), and end the
loop when the player leaves (`if (not P.IsActive[]): return`). Otherwise a rejoining player gets 2, 3, 4 loops.

## Cancel the previous animation

When an animation can be restarted before it ends (a pop-up shown twice), use a **version counter** per player:
each start increments it, and the old animation checks it before each step and stops if it is no longer current.

```verse
var Version : [player]int = map{}

Animate(P:player)<suspends>:void =
    V := (if (X := Version[P]) then X else 0) + 1
    if (set Version[P] = V) {}
    for (Step := 1..10):
        if (Current := Version[P], Current <> V):
            return
        # ... one step ...
        Sleep(0.03)
```

## `race`, `sync`, `branch`

- `race:` the first finished block wins, the others are **cancelled**: perfect for "wait for X or timeout".
- `sync:` waits for all blocks.
- `branch:` starts a block that is cancelled when the enclosing function ends.
- `spawn{}` starts something completely independent (it keeps running).

```verse
race:
    PlayerReachedGoal.Await()
    Sleep(60.0)
```

## Spread heavy work over frames

Elimination, round end, player join: many systems react to the same event. Doing everything in the same frame causes
visible hitches. `spawn` the non-urgent part with a small `Sleep` (0.1 - 0.3 s), and for big loops (rebuilding 100
widgets, moving 200 props) `Sleep(0.0)` every N items.

## `<no_rollback>` in conditions

Functions that create things (like a mesh component) can't be called **inside the condition of an `if`** (a failure
context may roll back). Call first, test after:

```verse
MaybeMesh := CreateMesh(...)
if (Mesh := MaybeMesh?):
    ...
```

## Name collisions

- A field or variable can shadow a function with the same name (an `@editable Shuffle : logic` hides `Shuffle()`).
- A local variable named like a method of the class (`On` vs `On()`) is ambiguous and refused.
- A subfolder in your Verse folder is a **module**: its names are scoped, which can both avoid and create conflicts.
