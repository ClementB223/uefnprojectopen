# Finding devices with Verse tags instead of `@editable`

`@editable` fields are the usual way to give a Verse device its references. They have limits:

- every link has to be set **by hand** in the Details panel (dozens of audio players, signs, pads...);
- they **cannot be set by script** (MCP / editor Python), so they don't scale;
- an array of 40 devices in the Details panel is painful to maintain.

Verse **tags** solve this: tag the actors in the level, and let Verse find them at runtime.

## 1. Declare the tag in Verse

```verse
using { /Verse.org/Simulation/Tags }

coin_pad_tag := class(tag){}
```

## 2. Tag the actors

In the editor: select the actor -> **Add component** -> `VerseTagMarkup` -> add `coin_pad_tag`.
By script: add one `VerseTagMarkupComponent` and set its tags. **Reuse the existing component** if the actor already
has one: adding a new component on every run creates `VerseTagMarkup1`, `VerseTagMarkup2`...

## 3. Find them in Verse

```verse
OnBegin<override>()<suspends>:void =
    for (Obj : FindCreativeObjectsWithTag(coin_pad_tag)):
        if (Pad := trigger_device[Obj]):
            Pad.TriggeredEvent.Subscribe(OnPadTriggered)
```

- Write `FindCreativeObjectsWithTag(coin_pad_tag)` (the **type**). The old form `coin_pad_tag{}` is deprecated
  and gives a warning.
- Cast to the device class you expect (`trigger_device[Obj]`, `audio_player_device[Obj]`...).
- A list of tags is typed `[]castable_subtype(tag)`.

## Numbered devices

For ordered sets (pads 0..9, audio players per volume level), either one tag per index (`sfx_0`, `sfx_1`...) or one
tag + sort by position. One tag per index is simpler and survives moving things around.

## Check your tags before a test

Tags can end up empty after editor operations (I have seen them disappear without finding the exact cause). Make the
game log how many objects each tag found at startup:

```verse
Print("pads {Pads.Length} sfx {Sfx.Length} boards {Boards.Length}")
```

If a count is 0, re-tag before testing. Keep a small re-tag script that reads the expected tags and puts them back on
the existing component.

## Tag after building

Tag classes only exist once the Verse that declares them has been **built**. Add tags to actors after a successful
build, otherwise the tag field stays `null`.
