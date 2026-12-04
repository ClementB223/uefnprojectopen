# Verse pitfalls learned while shipping islands

Short notes on problems that cost me time in real projects, and how I solve them now.

## 1. Subscribe to a character's events only once

`DamagedEvent()` and `EliminatedEvent()` live on the `fort_character`. If you subscribe again each time a
player respawns or rejoins, the handlers pile up: one kill then runs your code 2, 3, 10 times. On a busy
server this is enough to cause hitches.

Keep a guard map per agent:

```verse
var BoundAgents : [agent]logic = map{}

InitParticipant(A:agent):void =
    if (BoundAgents[A]):
        return
    if (set BoundAgents[A] = true) {}
    spawn{BindCharacterEvents(A)}
```

## 2. The character may not exist yet when the player joins

`GetFortCharacter[]` fails right after `PlayerAddedEvent`. Wait for it in a small suspended loop instead of
giving up:

```verse
BindCharacterEvents(A:agent)<suspends>:void =
    loop:
        if (Char := A.GetFortCharacter[]):
            Char.EliminatedEvent().Subscribe(OnEliminated)
            break
        Sleep(0.1)
```

## 3. Don't do everything in the frame of an elimination

An elimination triggers many systems at once (score, XP, leaderboard, UI, sounds...). If all of them run in
the same frame, players feel a hitch on the last bullet. Defer the non-urgent work:

```verse
OnEliminated(Result:elimination_result):void =
    spawn{OnEliminatedLater(Result)}

OnEliminatedLater(Result:elimination_result)<suspends>:void =
    Sleep(0.3)
    # heavy work here
```

## 4. Forget players who leave

Maps keyed by `player` or `agent` keep growing if you never clean them, and a player who rejoins can find
stale state. Remove the entry when the player leaves, with a small helper:

```verse
WithoutPlayer(M:[player]t, P:player where t:type):[player]t =
    var Out : [player]t = map{}
    for (K -> V : M, K <> P):
        set Out[K] = V
    Out
```

## 5. Writing to maps is a failable expression

`set Map[Key] = Value` can fail, so it must sit in a failure context. The common idiom is:

```verse
if (set ScoreByPlayer[P] = NewScore) {}
```

## 6. Integer division and float to int

Dividing two `int` gives a `rational`, not an `int`, and converting a float with `Int[]`, `Floor[]` or
`Round[]` is failable. Always provide a fallback value:

```verse
XP := if (V := Int[Amount * Ratio]) then V else 0
```

## 7. Test switches

Give every test-only behaviour (free items on join, debug prints, shortcuts) an `@editable` logic so it can be
turned off in the Details panel, and check them all before publishing.
