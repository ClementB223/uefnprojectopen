# player_save_device

Safe template for saving player progression with Verse persistence: one `<persistable>` class per player, a nested
class for extra fields, copy helpers, and an `IsActive` guard on every write.

1. Copy `player_save_device.verse` into your Verse folder and build.
2. Place `player_save_device` once in the level (it creates a save for each player who joins).
3. Call `SaveAddCoins(Player, 10)`, `SaveGetCoins(Player)`, `SaveAddKill(Player)` from your other devices,
   and add your own fields following the rules.

**Read the rules first:** [persistable data rules](../../../docs/06-persistence-and-progression/persistable-data-rules.md).
Never rename or remove a field once your island is published.
