# Saving player data with Verse persistence: rules for live islands

Persistence is where a mistake hurts the most: on a published island, a bad change can **wipe every player's
progress**. These are the rules I follow on all my islands. A ready-to-copy template is in
[`Verse/Persistence/player_save`](../../Verse/Persistence/player_save/).

## The basics

```verse
player_save := class<final><persistable>:
    Coins : int = 0
    Level : int = 1

var PlayerSaves : weak_map(player, player_save) = map{}
```

A module-level `weak_map(player, <persistable class>)` is saved per player and loaded when they come back.

## Rule 1: never rename or remove a field

Once published, a field name is part of the save format. Renaming or removing it loses that data for everyone.
**Only add fields, always with a default value.** Old saves then load with the default.

## Rule 2: one class, few maps

An island can only have a small number of persistent weak_maps (4 when I checked). Put everything about a player in
**one** persistable class, with nested persistable classes for groups of fields:

```verse
player_save := class<final><persistable>:
    Coins : int = 0
    Extra : player_save_extra = player_save_extra{}
```

## Rule 3: every constructor copies everything

Persistable classes are immutable: to change one field you build a new object. Every constructor call must copy
**every** field, nested classes included. Forgetting `Extra := S.Extra` in one place silently resets that group.
Centralize the copies in a few `With...` functions and never build the class anywhere else.

## Rule 4: only touch saves of players still in game

Reading or writing the weak_map of a player who has left is a **runtime error**. Always check:

```verse
if (P.IsActive[]):
    if (set PlayerSaves[P] = NewSave) {}
```

## Rule 5: don't bump a schema version that resets data

If you keep a `Version` field, use it to **migrate** data, never as a "reset everything" switch on a live island.

## Rule 6: small settings as bit flags

Player settings (music off, hints off, camera mode...) fit in one `Flags : int` field read bit by bit. Adding a new
setting then needs no new persistable field.

## Rule 7: work on a copy, save at moments

For values that change many times per second (playtime, damage dealt), keep a normal (non-persistable) per-player
object and write the save at meaningful moments (round end, every N seconds, purchase). Fewer writes, simpler code.

## Daily rewards and streaks

Store the **day number** of the last claim (not a timestamp): `Day := Floor(UnixSeconds / 86400)`. Then:
- same day = already claimed;
- `Day = LastDay + 1` = streak continues;
- anything else = streak resets.

For testing, make the "day length" an `@editable` (e.g. 60 s instead of 86400) and put it back to 0 / default before
publishing (see the pre-publish checklist).

## Offline earnings ("welcome back")

Save the time of the last session end; on join, compute the elapsed time, cap it (e.g. 8 hours), and give a reduced
rate. Show it in a "WELCOME BACK" pop-up: players love it, and it gives a reason to come back.
