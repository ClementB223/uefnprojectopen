# Who gets the kill? Elimination credit in Verse

Score, XP, killstreaks and leaderboards all depend on one question: who eliminated whom. `EliminatedEvent` answers it
only partly.

## The cases

| Situation | `EliminatingCharacter` |
|---|---|
| Shot by another player | the killer |
| Fell into the void / storm / trap after being hit | **empty** |
| Self-damage (own explosive) | the victim themself |
| Killed by an NPC / creature | the NPC's character (not a player) |

## The method

1. Track the **last player who damaged** each victim in `DamagedEvent` (ignore self-damage).
2. On elimination:
   - killer present, not the victim, and a player -> credit the killer;
   - otherwise -> credit the last damager (if any, and not the victim);
3. Reset the victim's "last damager" after the elimination.

Optional: forget the last damager after a few seconds, so a hit long ago doesn't give a kill.

```verse
if (KillerChar := Result.EliminatingCharacter?, KillerAgent := KillerChar.GetAgent[], KillerAgent <> Victim):
    Credit(KillerAgent)
else if (LastDamager := LastDamagerByAgent[Victim], LastDamager <> Victim):
    Credit(LastDamager)
```

## Damage-based rewards

To reward damage fairly: accumulate damage per victim, and pay it to whoever gets the kill (or split it between the
damagers). Paying immediately on each hit rewards spraying at full-health players.

## Subscribing

`DamagedEvent` and `EliminatedEvent` are on the **character**: subscribe once per agent, after the character exists.
See [Verse pitfalls](../02-verse-language/verse-pitfalls.md).

Modules using this method: [`kill_xp`](../../Verse/Progression/kill_xp/), [`killstreak`](../../Verse/Score/killstreak/).
