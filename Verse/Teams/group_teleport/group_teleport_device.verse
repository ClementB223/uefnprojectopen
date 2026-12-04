# group_teleport_device
# ------------------------------------------------------------------------------
# Sends every player to their own destination at once (start of a round, back to
# the lobby, arena entrance...). Player 1 goes to teleporter 1, player 2 to
# teleporter 2, and so on. Extra players wrap around to the first teleporters.
#
# Call TeleportAll() from Verse, or link a Trigger device to it.
#
# Dependencies: Teleporter devices (one per spawn spot), optional Trigger device.
# ------------------------------------------------------------------------------
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }

group_teleport_device := class(creative_device):

    # Destinations, one per player.
    @editable
    Destinations : []teleporter_device = array{}
    # Optional trigger that launches the teleport.
    @editable
    LaunchTrigger : ?trigger_device = false
    # 0 = everybody; otherwise only the first N players are teleported.
    @editable
    MaxPlayers : int = 0
    # Shuffle the destinations each time, so players don't always land on the same spot.
    @editable
    ShuffleSpots : logic = true

    OnBegin<override>()<suspends>:void =
        if (T := LaunchTrigger?):
            T.TriggeredEvent.Subscribe(OnLaunch)

    OnLaunch(Agent:?agent):void =
        TeleportAll()

    TeleportAll():void =
        Count := Destinations.Length
        if (Count = 0):
            return
        Spots := if (ShuffleSpots?) then Shuffle(Destinations) else Destinations
        var Index : int = 0
        for (P : GetPlayspace().GetPlayers(), P.IsActive[]):
            if (MaxPlayers > 0 and Index >= MaxPlayers):
                return
            if (Slot := Mod[Index, Count], Spot := Spots[Slot]):
                Spot.Teleport(P)
            set Index += 1
