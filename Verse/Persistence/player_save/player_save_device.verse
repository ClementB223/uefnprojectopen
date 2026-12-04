# player_save_device
# ------------------------------------------------------------------------------
# Minimal, safe template for saving player progression between sessions with
# Verse persistence (weak_map(player, ...) of a <persistable> class).
#
# Rules this template follows (learned the hard way on published islands):
# - NEVER rename or remove a field of a persistable class once published:
#   only ADD new fields, always with a default value. Old saves then load with
#   the default for the new field.
# - Group rarely-changed fields in a nested persistable class ("Extra") so the
#   main class stays small; every constructor must copy it.
# - Only read/write the save of a player who is still in the game
#   (P.IsActive[]): touching the weak_map of a player who left is a runtime error.
# - An island can only have a few persistent weak_maps: keep everything in ONE
#   class per player instead of one map per stat.
#
# Other devices call the module-level helpers (SaveAddCoins, SaveGetCoins...).
# ------------------------------------------------------------------------------
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

player_save_extra := class<final><persistable>:
    Deaths : int = 0
    BestStreak : int = 0
    # Small settings stored as bits (music off, hints off...): adding a setting
    # does not need a new persistable field.
    Flags : int = 0

player_save := class<final><persistable>:
    Version : int = 1
    Coins : int = 0
    Kills : int = 0
    Level : int = 1
    Extra : player_save_extra = player_save_extra{}

var PlayerSaves : weak_map(player, player_save) = map{}

# Read a player's save (a fresh one if they have none yet).
GetSave(P:player)<transacts>:player_save =
    if (S := PlayerSaves[P]) then S else player_save{}

# Copy constructor with changes: every field must be copied, including Extra.
WithCoins(S:player_save, Coins:int):player_save =
    player_save{Version := S.Version, Coins := Coins, Kills := S.Kills, Level := S.Level, Extra := S.Extra}

WithKills(S:player_save, Kills:int):player_save =
    player_save{Version := S.Version, Coins := S.Coins, Kills := Kills, Level := S.Level, Extra := S.Extra}

WriteSave(P:player, S:player_save):void =
    if (P.IsActive[]):
        if (set PlayerSaves[P] = S) {}

SaveGetCoins(P:player)<transacts>:int = GetSave(P).Coins

SaveAddCoins(P:player, Amount:int):void =
    S := GetSave(P)
    WriteSave(P, WithCoins(S, Max(0, S.Coins + Amount)))

SaveAddKill(P:player):void =
    S := GetSave(P)
    WriteSave(P, WithKills(S, S.Kills + 1))

# Bit flags helpers (Bit = 0, 1, 2...).
HasFlag(Flags:int, Bit:int):logic =
    Mask := Pow2(Bit)
    if (Mod[Flags, Mask * 2] >= Mask) then true else false

Pow2(N:int):int =
    var R : int = 1
    for (I := 1..N):
        set R *= 2
    R

# Place this device once in the level: it creates the save of each player on join.
player_save_device := class(creative_device):

    OnBegin<override>()<suspends>:void =
        Playspace := GetPlayspace()
        for (P : Playspace.GetPlayers()):
            EnsureSave(P)
        Playspace.PlayerAddedEvent().Subscribe(EnsureSave)

    EnsureSave(P:player):void =
        if (not PlayerSaves[P]):
            WriteSave(P, player_save{})
