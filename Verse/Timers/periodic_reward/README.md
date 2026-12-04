# periodic_reward_device

Gives every player an item (gold, coins...) at a fixed interval, with a short "+N" message on screen.
Useful for playtime rewards in tycoon / simulator islands.

## Setup

1. Copy `periodic_reward_device.verse` into your project's Verse folder and build (`Ctrl+Shift+B`).
2. Place an **Item Granter** device holding the reward item.
3. Place `periodic_reward_device` in the level and assign the granter to `Granter`.

| Property | Default | Description |
|---|---|---|
| `RewardAmount` | 10 | Amount given each interval |
| `IntervalSeconds` | 180 | Time between rewards |
| `Granter` | none | Item Granter holding the item |
| `UseItemIndex` / `ItemIndex` | true / 0 | Which item of the granter to give |
| `ShowMessage` | true | Show "+N" on screen |
| `MessageDuration` | 3.0 | How long the message stays |
| `MessageAnchorY` | 0.12 | Vertical position (0 = top) |

Other devices can read a player's total with `GetTotal(Player)`.
