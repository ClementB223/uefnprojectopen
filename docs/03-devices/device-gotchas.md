# Device gotchas from real islands

Things about Fortnite devices that are not obvious from the docs, each one cost me a test session.

## Audio Player: custom sounds

- The device option "Audio" set through the generic device-option API **only accepts Fortnite sounds**. A custom
  sound wave silently falls back to the default sound. Set the underlying property directly from editor Python
  (`actor.set_editor_property("audio", sound_wave)`) and **check after placing** that the right sound is assigned.
- UI sounds for one player: `AudioPlayer.Play(Player)`, with the device set to be heard by the instigator only.
- Re-importing a sound **with the same asset name** keeps every Audio Player's settings: easier than re-linking.

## Interactions and collisions

- A Verse interactable mesh (interaction component + queryable mesh) **blocks players even with collision off**.
  Place interaction boxes out of the walking path (above head height, inside a wall...).
- An invisible mesh is ignored by aiming traces. If something must be "hit" while looking invisible, give it a fully
  transparent material instead of hiding it.

## Teleports

- `TeleportTo` uses the character's **capsule center** (about 90 cm above the feet), and pushes the capsule out if
  it overlaps something. Aim for "feet slightly above the ground", not the ground itself.
- Teleporting a group: give each player their own destination (see the `group_teleport` module); several players on
  the same teleporter get pushed around.

## HUD and input

- Many devices show their own key hints / HUD by default: set **Show On HUD = false** on devices the player should not
  see (custom input triggers, background timers).
- An Input Trigger bound to a key Fortnite already uses (inventory key, emote key) also opens the Fortnite feature.
  Test every custom key on keyboard **and** gamepad.

## Granting items

- An Item Granter with several items: `SetItemGrantCountAtIndex(Index, Count)` then `GrantItemIndex(Player, Index)`.
- Charges of some items (grappler...) can't be read or refilled from Verse. Workaround: remove the item and grant a
  fresh copy (see `item_refresh`).

## Deleting devices

Before deleting a device referenced by a Verse `@editable`, set the field to `null` (or remove it from the array).
Otherwise the reference breaks silently.

## Signs and boards in the world

Textures used on panels in the level (signs, menus on walls) can look blurry on low graphics settings because of
texture streaming. See [validation errors](../07-debugging-and-performance/validation-errors.md) for the texture
settings that stay sharp **and** pass validation.
