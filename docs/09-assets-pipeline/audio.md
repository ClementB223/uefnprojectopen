# Custom sounds in UEFN

## Sources

- Use **CC0** sounds (public domain) or sounds you made yourself. Keep a text file listing where each sound comes from
  and its license.
- Simple UI sounds (clicks, pops, coins, level-up chimes) can be **synthesized by script** (Python + numpy, a few
  sine / noise envelopes): no license question, and you can tweak them instantly.

## Format

- WAV, 44.1 or 48 kHz, short and trimmed (no silence at the start: it feels like lag).
- Normalize the volume of every UI sound together so none is much louder than the others.

## Playing them

- One **Audio Player device** per sound, found from Verse with tags (see
  [tags instead of editables](../03-devices/tags-instead-of-editables.md)).
- For sounds heard by one player only (UI), configure the device for the instigator and call `Play(Player)`.
- Assign the sound **directly on the device property** (editor Python): the generic device option only accepts
  Fortnite sounds and silently falls back to the default one.
- Re-import with the **same asset name** to update a sound without touching any device.

## Music volume setting

Players like a music slider. Simple version: several Audio Players with the same track at different volumes
(0 / 25 / 50 / 75 / 100 %), and play only the one matching the player's saved setting.
