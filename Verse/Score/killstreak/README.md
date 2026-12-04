# killstreak_device

Counts eliminations since the last death and fires a reward at each threshold (3, 5, 7 kills by default).

## Setup

1. Copy `killstreak_device.verse` into your Verse folder and build.
2. Place one **Trigger** device per reward and connect it to the effect (movement modulator, item granter...).
3. Place `killstreak_device`, fill `Thresholds` and `RewardTriggers` in the same order, optionally a **HUD Message** device.

| Property | Default | Description |
|---|---|---|
| `Thresholds` | 3, 5, 7 | Streak values that give a reward |
| `RewardTriggers` | empty | Trigger fired for the matching threshold (instigator = killer) |
| `HudMessage` | none | Shows "KILLSTREAK xN" to the killer |
| `ResetStreakOnDeath` | true | Streak back to 0 when the player dies |
| `UseLastDamagerFallback` | true | Credit the last damager when there is no direct killer |

Read a streak from another device with `GetStreak(Agent)`. Method: [elimination credit](../../../docs/04-game-systems/elimination-credit.md).
