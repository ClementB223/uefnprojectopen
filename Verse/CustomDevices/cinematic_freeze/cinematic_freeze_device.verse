# cinematic_freeze_device
# ------------------------------------------------------------------------------
# Plays a Cinematic Sequence for a player while freezing and hiding their
# character, then gives control back when the sequence ends.
#
# - Start it from a Trigger device (instigator = the player), or from Verse with
#   PlayFor(Agent).
# - Works for several players at once: each frozen player is tracked and all of
#   them are released when the sequence stops.
#
# Dependencies: one Cinematic Sequence device, optional Trigger device.
# ------------------------------------------------------------------------------
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }

cinematic_freeze_device := class(creative_device):

    @editable
    Sequence : cinematic_sequence_device = cinematic_sequence_device{}
    # Optional: starts the cinematic for the player who triggers it.
    @editable
    StartTrigger : ?trigger_device = false
    # Hide the character during the cinematic (so it does not block the camera).
    @editable
    HideCharacter : logic = true

    var Frozen : [agent]logic = map{}

    OnBegin<override>()<suspends>:void =
        Sequence.StoppedEvent.Subscribe(ReleaseAll)
        if (T := StartTrigger?):
            T.TriggeredEvent.Subscribe(OnTriggered)

    OnTriggered(MaybeAgent:?agent):void =
        if (A := MaybeAgent?):
            PlayFor(A)

    PlayFor(A:agent):void =
        if (Char := A.GetFortCharacter[]):
            Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
            if (HideCharacter?):
                Char.Hide()
            if (set Frozen[A] = true) {}
            Sequence.Play(A)

    ReleaseAll():void =
        for (A -> IsFrozen : Frozen, IsFrozen?):
            if (Char := A.GetFortCharacter[]):
                Char.ReleaseFromStasis()
                Char.Show()
        set Frozen = map{}
