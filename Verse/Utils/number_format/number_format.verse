# number_format
# ------------------------------------------------------------------------------
# Short number formatting for tycoon / simulator HUDs:
#     950        -> "950"
#     1250       -> "1.2K"
#     3400000    -> "3.4M"
#     12000000000 -> "12B"
# One decimal under 100 of a unit, none above ("125K", not "125.0K").
#
# Usage:
#     Coins<localizes>(Value:string):message = "{Value}"
#     Text.SetText(Coins(ShortNumber(Player.Coins)))
#
# No device: copy the file into your project and call ShortNumber.
# ------------------------------------------------------------------------------
using { /Verse.org/Simulation }

ShortNumberUnits : []tuple(int, string) = array:
    (1000000000000, "T")
    (1000000000, "B")
    (1000000, "M")
    (1000, "K")

ShortNumber(Value:int):string =
    if (Value < 0):
        return "-" + ShortNumber(-Value)
    for (Unit : ShortNumberUnits, Value >= Unit(0)):
        Div := Unit(0)
        Whole := Quotient(Value, Div)
        if (Whole >= 100):
            return "{Whole}{Unit(1)}"
        Tenth := Quotient(Value - Whole * Div, Quotient(Div, 10))
        if (Tenth = 0):
            return "{Whole}{Unit(1)}"
        return "{Whole}.{Tenth}{Unit(1)}"
    "{Value}"

# Integer division that never fails (Verse int division is failable and rational).
Quotient(A:int, B:int):int =
    if (B = 0):
        return 0
    if (Q := Floor[A / B]) then Q else 0
