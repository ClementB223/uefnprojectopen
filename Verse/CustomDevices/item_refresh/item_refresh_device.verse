# item_refresh_device
# ------------------------------------------------------------------------------
# Keeps an item "infinite" by swapping it for a fresh one at a fixed interval:
# the Item Remover takes the old one, the Item Granter gives a new one.
#
# Typical use: items whose charges/ammo can't be refilled from Verse
# (grappler, consumables...). A fresh copy restores all its charges.
#
# Tip: set the Item Remover to remove only that item, and the Item Granter to
# grant only that item, so nothing else in the inventory is touched.
#
# Dependencies: one Item Remover device, one Item Granter device.
# ------------------------------------------------------------------------------
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

item_refresh_device := class(creative_device):

    @editable
    ItemRemover : item_remover_device = item_remover_device{}
    @editable
    ItemGranter : item_granter_device = item_granter_device{}
    # Seconds between two refreshes.
    @editable
    RefreshInterval : float = 30.0
    # Small delay between removing and granting (lets the inventory update).
    @editable
    RegrantDelay : float = 0.05

    var TrackedPlayers : [player]logic = map{}

    OnBegin<override>()<suspends>:void =
        ItemRemover.Enable()
        ItemGranter.Enable()
        Playspace := GetPlayspace()
        for (P : Playspace.GetPlayers()):
            TrackPlayer(P)
        Playspace.PlayerAddedEvent().Subscribe(TrackPlayer)

    # One loop per player, started only once.
    TrackPlayer(P:player):void =
        if (TrackedPlayers[P]):
            return
        if (set TrackedPlayers[P] = true) {}
        spawn{RefreshLoop(P)}

    RefreshLoop(P:player)<suspends>:void =
        loop:
            Sleep(RefreshInterval)
            # the player left: stop the loop (it starts again if they come back)
            if (not P.IsActive[]):
                if (set TrackedPlayers[P] = false) {}
                return
            ItemRemover.Remove(P)
            Sleep(RegrantDelay)
            ItemGranter.GrantItem(P)
