# kill_xp_device

Awards XP for damage dealt and eliminations, and writes it to a **Stat Creator** device.

- Damage XP is stored on the victim and paid to whoever gets the elimination.
- No direct killer (fall, storm, trap)? The last player who damaged the victim gets the credit.
- Self-damage is ignored by default.

## Setup

1. Copy `kill_xp_device.verse` into your project's Verse folder and build (`Ctrl+Shift+B`).
2. Place a **Stat Creator** device (e.g. "XP", persistent if you want it saved).
3. Place `kill_xp_device` in the level and assign the stat to `XPStat`.

| Property | Default | Description |
|---|---|---|
| `XPStat` | none | Stat Creator receiving the XP |
| `XPPerKill` | 10 | Flat XP per elimination |
| `XPPerDamagePoint` | 1.0 | XP per damage point, paid on the kill |
| `IgnoreSelfDamage` | true | Ignore damage a player deals to themself |

To plug in your own level system, edit `AddXP`.
