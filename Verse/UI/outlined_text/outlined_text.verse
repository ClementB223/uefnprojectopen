# outlined_text
# ------------------------------------------------------------------------------
# A text widget with a solid outline, without any material or font asset.
# The text is drawn 8 times in the outline color, shifted around the center,
# then once on top in the main color. Readable on any background (sky, snow,
# dark caves...).
#
# Usage:
#     Score := MakeOutlinedText(28.0, White, NavyBlue, 2.0)
#     Score.SetText(ScoreMessage(42))
#     # add Score.Widget to any canvas / stack box / overlay
#
# No device: copy the file into your project and call MakeOutlinedText.
# ------------------------------------------------------------------------------
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Colors }

outlined_text := class:
    Main : text_block
    Copies : []text_block
    # The widget to add to your layout.
    Widget : widget

    SetText(Text:message):void =
        Main.SetText(Text)
        for (Copy : Copies):
            Copy.SetText(Text)

    # Opacity setters take a refined float (0.0 .. 1.0).
    SetOpacity(Opacity:type{_X:float where 0.0 <= _X, _X <= 1.0}):void =
        Main.SetTextOpacity(Opacity)
        for (Copy : Copies):
            Copy.SetTextOpacity(Opacity)

    SetColor(Color:color):void =
        Main.SetTextColor(Color)

# Size = font size, Thickness = outline width in screen units (1.5 to 3 looks good).
MakeOutlinedText(Size:float, Color:color, Outline:color, Thickness:float):outlined_text =
    Main := text_block{DefaultTextColor := Color, DefaultTextSize := Size}
    O := Thickness
    Directions := array:
        vector2{X := -O, Y := 0.0}
        vector2{X := O, Y := 0.0}
        vector2{X := 0.0, Y := -O}
        vector2{X := 0.0, Y := O}
        vector2{X := -O, Y := -O}
        vector2{X := -O, Y := O}
        vector2{X := O, Y := -O}
        vector2{X := O, Y := O}
    var Copies : []text_block = array{}
    var Slots : []overlay_slot = array{}
    for (D : Directions):
        Copy := text_block{DefaultTextColor := Outline, DefaultTextSize := Size}
        set Copies += array{Copy}
        # The overlay is O bigger on every side: the padding shifts each copy by D.
        set Slots += array{overlay_slot{Widget := Copy, Padding := margin{Left := O + D.X, Top := O + D.Y, Right := O - D.X, Bottom := O - D.Y}}}
    set Slots += array{overlay_slot{Widget := Main, Padding := margin{Left := O, Top := O, Right := O, Bottom := O}}}
    outlined_text{Main := Main, Copies := Copies, Widget := overlay{Slots := Slots}}
