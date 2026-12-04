# Per-player UI in Verse: practical methods

Methods I use for HUD messages, pop-ups and small animations shown to one player at a time.

## 1. One widget per player, stored in a map

Keep the widget you added for each player so you can replace or remove it later:

```verse
var PopupByPlayer : [player]canvas = map{}

Show(P:player, Canvas:canvas):void =
    if (PlayerUI := GetPlayerUI[P]):
        if (Old := PopupByPlayer[P]):
            PlayerUI.RemoveWidget(Old)
        if (set PopupByPlayer[P] = Canvas) {}
        PlayerUI.AddWidget(Canvas)
```

## 2. Timed widgets: only remove what is still yours

A pop-up removed after a delay may already have been replaced by a newer one. Compare before removing, or use
a version counter per player:

```verse
Sleep(Duration)
if (Current := PopupByPlayer[P], Current = Canvas):
    PlayerUI.RemoveWidget(Canvas)
```

```verse
var ShowVersion : [player]int = map{}
# when showing: Version := old + 1, stored in ShowVersion[P]
# when the delay ends: remove only if ShowVersion[P] = Version
```

## 3. Don't take the player's input for passive UI

A notification or a tutorial card should not block movement. Add it with no input mode:

```verse
PlayerUI.AddWidget(Root, player_ui_slot{InputMode := ui_input_mode.None})
```

## 4. Cheap "pop" animations

Widgets can't be tweened directly, but changing the desired size over a few frames reads as an animation:

```verse
for (Scale : array{0.5, 0.85, 1.08, 1.0}):
    Image.SetDesiredSize(vector2{X := Size.X * Scale, Y := Size.Y * Scale})
    Sleep(0.04)
```

A canvas slot can't be moved after creation: to "move" an element (e.g. a cursor), create one copy per
position and show only the current one.

## 5. Text outline without a material

For readable text over any background, draw the text 8 times offset by 1-2 units in a dark color, then once on
top in the main color (higher `ZOrder`).

## 6. Sizing and translation

- Prefer `SizeToContent := true` over fixed widths: translated text is often longer than English.
- Backgrounds behind text should size with the text, never a fixed width.
- Short labels in small boxes overflow easily in other languages: keep them short or give them room.
- Textures drawn at 2x and displayed at half size stay sharp on large screens.

## 7. Centering

Anchor at `0.5` on X with `Alignment := vector2{X := 0.5, Y := 0.0}` to keep an element centered whatever the
screen size; use the anchor's Y (0 = top, 1 = bottom) for vertical placement.
