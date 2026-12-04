# group_teleport_device

Teleports every player to their own destination at once (round start, back to lobby).

## Setup

1. Copy `group_teleport_device.verse` into your Verse folder and build.
2. Place one **Teleporter** per spawn spot and add them to `Destinations`.
3. Link a **Trigger** to `LaunchTrigger`, or call `TeleportAll()` from Verse.

| Property | Default | Description |
|---|---|---|
| `Destinations` | empty | Teleporters, one per player |
| `LaunchTrigger` | none | Optional trigger that launches the teleport |
| `MaxPlayers` | 0 | 0 = everybody, else only the first N players |
| `ShuffleSpots` | true | Shuffle destinations each time |
