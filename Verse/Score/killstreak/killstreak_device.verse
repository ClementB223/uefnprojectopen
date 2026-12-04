# killstreak_device
# ------------------------------------------------------------------------------
# Counts each player's eliminations since their last death and fires a reward
# when the streak reaches a threshold (e.g. 3, 5, 7 kills).
#
# - Rewards are Trigger devices: connect them to whatever you want (movement
#   modulator, item granter, damage amplifier...).
# - Optional HUD Message device to announce the reward to the player.
# - If the victim dies without a direct killer, the last player who damaged
#   them gets the kill (optional).
# - Other devices can read a streak with GetStreak(Player).
#
# Dependencies: Trigger devices (one per reward), optional HUD Message device.
# ------------------------------------------------------------------------------
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Verse.org/Simulation }

killstreak_device := class(creative_device):

    # Streak values that give a reward. Same order as RewardTriggers.
    @editable
    Thresholds : []int = array{3, 5, 7}
    # Triggered (with the killer as instigator) when the matching threshold is reached.
    @editable
    RewardTriggers : []trigger_device = array{}
    # Optional: shows "KILLSTREAK x N" to the killer when a reward is given.
    @editable
    HudMessage : ?hud_message_device = false
    @editable
    ResetStreakOnDeath : logic = true
    @editable
    UseLastDamagerFallback : logic = true

    var StreakByAgent : [agent]int = map{}
    var LastDamagerByAgent : [agent]agent = map{}
    var BoundAgents : [agent]logic = map{}

    StreakMessage<localizes>(Streak:int):message = "KILLSTREAK x{Streak}"

    OnBegin<override>()<suspends>:void =
        Playspace := GetPlayspace()
        for (A : Playspace.GetParticipants()):
            InitParticipant(A)
        Playspace.ParticipantAddedEvent().Subscribe(InitParticipant)
        Playspace.ParticipantRemovedEvent().Subscribe(ForgetParticipant)

    InitParticipant(A:agent):void =
        if (BoundAgents[A]):
            return
        if (set BoundAgents[A] = true) {}
        spawn{BindCharacterEvents(A)}

    ForgetParticipant(A:agent):void =
        if (set StreakByAgent[A] = 0) {}
        if (set LastDamagerByAgent[A] = A) {}

    BindCharacterEvents(A:agent)<suspends>:void =
        loop:
            if (Char := A.GetFortCharacter[]):
                Char.DamagedEvent().Subscribe(OnDamaged)
                Char.EliminatedEvent().Subscribe(OnEliminated)
                break
            Sleep(0.1)

    GetStreak(A:agent)<transacts>:int =
        if (S := StreakByAgent[A]) then S else 0

    OnDamaged(Result:damage_result):void =
        if:
            TargetChar := fort_character[Result.Target]
            Victim := TargetChar.GetAgent[]
            Instigator := Result.Instigator?
            Attacker := Instigator.GetInstigatorAgent[]
            Attacker <> Victim
        then:
            if (set LastDamagerByAgent[Victim] = Attacker) {}

    OnEliminated(Result:elimination_result):void =
        if (Victim := Result.EliminatedCharacter.GetAgent[]):
            if (ResetStreakOnDeath?):
                if (set StreakByAgent[Victim] = 0) {}

            var Killer : ?agent = false
            if (KillerChar := Result.EliminatingCharacter?, KillerAgent := KillerChar.GetAgent[], KillerAgent <> Victim):
                set Killer = option{KillerAgent}
            else if (UseLastDamagerFallback?, LastDamager := LastDamagerByAgent[Victim], LastDamager <> Victim):
                set Killer = option{LastDamager}

            if (K := Killer?):
                AwardKill(K)
            if (set LastDamagerByAgent[Victim] = Victim) {}

    AwardKill(Killer:agent):void =
        NewStreak := GetStreak(Killer) + 1
        if (set StreakByAgent[Killer] = NewStreak) {}
        for (Index -> Threshold : Thresholds, Threshold = NewStreak):
            if (Reward := RewardTriggers[Index]):
                Reward.Trigger(Killer)
            if (Hud := HudMessage?):
                Hud.Show(Killer, StreakMessage(NewStreak))
