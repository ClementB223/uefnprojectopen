# player_maps
# ------------------------------------------------------------------------------
# Small generic helpers for the per-player maps every Verse game uses.
#
#     set ScoreByPlayer = WithoutPlayer(ScoreByPlayer, LeavingPlayer)
#     Score := GetOr(ScoreByPlayer, P, 0)
#     set ScoreByPlayer = AddTo(ScoreByPlayer, P, 10)
#
# Why: maps keyed by player keep growing if you never clean them, and a player
# who rejoins can find stale state (old widgets, old timers). Remove players on
# PlayerRemovedEvent with WithoutPlayer.
# ------------------------------------------------------------------------------
using { /Verse.org/Simulation }

# Copy of the map without the given player.
WithoutPlayer(M:[player]t, P:player where t:type):[player]t =
    var Out : [player]t = map{}
    for (K -> V : M, K <> P):
        if (set Out[K] = V) {}
    Out

# Value for the player, or Default when they have none.
GetOr(M:[player]t, P:player, Default:t where t:type)<transacts>:t =
    if (V := M[P]) then V else Default

# Adds Delta to an int value (missing = 0).
AddTo(M:[player]int, P:player, Delta:int):[player]int =
    var Out : [player]int = M
    Current := if (V := M[P]) then V else 0
    if (set Out[P] = Current + Delta) {}
    Out

# Players sorted by value, highest first (simple insertion sort, fine for 16-50 players).
SortedByValue(M:[player]int):[]player =
    var Out : []player = array{}
    for (P -> V : M):
        var Inserted : logic = false
        var Next : []player = array{}
        for (Q : Out):
            if (not Inserted?, QV := M[Q], V > QV):
                set Next += array{P}
                set Inserted = true
            set Next += array{Q}
        if (not Inserted?):
            set Next += array{P}
        set Out = Next
    Out
