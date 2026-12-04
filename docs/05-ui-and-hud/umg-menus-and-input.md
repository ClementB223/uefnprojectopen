# Menus: Verse widgets, UMG and player input

Methods for full-screen menus (shop, inventory, index, settings) that work with mouse, gamepad and touch.

## Verse widgets vs UMG

- **Verse widgets** (canvas, text_block, texture_block, button): fully dynamic, easy to generate from data, limited
  styling and no real animation.
- **UMG widget blueprints** bound to Verse (view models / fields): real layouts, animations, nicer buttons. Harder to
  generate by script.

I use both: UMG for the visual layer, a thin Verse layer for input and logic.

## Showing a menu that takes input

```verse
PlayerUI.AddWidget(Menu, player_ui_slot{InputMode := ui_input_mode.All, ZOrder := 5})
```

Passive UI (notifications, HUD) uses `ui_input_mode.None` so the player keeps moving.

## Z-order between Verse and UMG

When a Verse canvas and a UMG widget are both on screen, **the Verse layer must stay under the UMG one**. With the
Verse canvas on top, every UMG menu opened empty. Even simpler: add the UMG widget **inside** the Verse canvas
(anchors 0..1) so there is a single layer.

## Escape / gamepad Back

UI actions only fire through a widget. To close a menu with Escape / Back:

- keep a hidden button in the menu with `set Button.TriggeringInputAction = option{Back}`;
- keep the keyboard focus on that button (re-focus it once after a click, not in a loop: repeated focus steals clicks).

Same trick for tabs: hidden buttons bound to `NextTab` / `PreviousTab` (E / Q, RB / LB), and `NextPage` /
`PreviousPage` for paging.

## Input mappings (`/Verse.org/Input`)

```verse
if (Input := GetPlayerInput[P]):
    Input.AddInputMapping(MenuNavigationMapping)      # only while a menu is open
    Input.GetInputEvents(Back).TriggerActivationEvent.Subscribe(OnBack)
```

- Add menu mappings **only while a menu is open**: if `Back` is always mapped, Escape no longer opens Fortnite's menu.
- Put input code in its **own file**: the `/Verse.org/Input` module contains a `UI` name that can clash with a folder
  of your own called `UI`.
- **Mouse wheel in menus**: `PointerZoom` of the touch mapping is the only wheel-like action available in UI mode
  (its value is a vector; the wheel direction is one component).
- **Dragging a scrollbar**: `PointerSelect` gives begin / ongoing / end events with the pointer position.

## Detect the player's device

```verse
InputKind(P:player)<transacts>:int =
    if (Input := GetPlayerInput[P], Input.PreferredInputMethod = input_method.Gamepad) then 1
    else if (Input := GetPlayerInput[P], Input.PreferredInputMethod = input_method.Touch) then 2
    else 0
```

Use it to show the right button hints (keyboard key, gamepad button, or "tap").

## UMG work rules

- After a click, **update the content in place**; don't destroy and rebuild the window (delay, lost clicks).
- **Patch existing widget blueprints by script, never regenerate them**: regenerating loses animations and settings
  you did by hand.
- **Animate with UI materials** (domain `User Interface`, driven by time: rotator, panner, sine): fix the animation in
  the material once and every menu using it is fixed. Leave a transparent margin around images that move (bob,
  wobble), otherwise they get cut at the edge.
- `texture_block` has no opacity or rotation in Verse: use a `material_block` with an animated UI material instead.
