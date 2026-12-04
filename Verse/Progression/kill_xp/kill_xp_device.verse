# kill_xp_device
# ------------------------------------------------------------------------------
# Awards XP to players for the damage they deal and for eliminations.
#
# - Damage dealt to a victim is stored per victim and only paid out to whoever
#   gets the elimination (so damage on a player who survives gives nothing).
# - If the victim dies without a direct killer (fall damage, storm, trap...),
#   the last player who damaged them gets the credit.
# - Self-damage can be ignored.
# - The XP is written to a Stat Creator device (e.g. a "Level XP" stat).
#
# Dependencies: one Stat Creator device (optional; without it nothing is stored,
# but you can override AddXP to plug in your own progression system).
# ------------------------------------------------------------------------------
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Verse.org/Simulation }
using { /Verse.org/Verse }

kill_xp_device := class(creative_device):

    # Stat that receives the XP (set it up as a persistent stat if you want XP to be saved).
    @editable
    XPStat : ?stat_creator_device = false
    # Flat XP given for an elimination.
    @editable
    XPPerKill : int = 10
    # XP per point of damage stored on the victim, paid out to the killer.
    @editable
    XPPerDamagePoint : float = 1.0
    @editable
    IgnoreSelfDamage : logic = true

    var LastDamagerByVictim : [agent]player = map{}
    var DamageXPByVictim : [agent]int = map{}
    # Guard: subscribe to a character's events only ONCE per agent.
    # Subscribing again on every respawn duplicates the handlers and multiplies the work per kill.
    var BoundAgents : [agent]logic = map{}

    OnBegin<override>()<suspends>:void =
        Playspace := GetPlayspace()
        for (A : Playspace.GetParticipants()):
            InitParticipant(A)
        Playspace.ParticipantAddedEvent().Subscribe(InitParticipant)

    InitParticipant(A:agent):void =
        if (BoundAgents[A]):
            return
        if (set BoundAgents[A] = true) {}
        spawn{BindCharacterEvents(A)}

    # The character may not exist yet when the player joins: wait for it.
    BindCharacterEvents(A:agent)<suspends>:void =
        loop:
            if (Char := A.GetFortCharacter[]):
                Char.DamagedEvent().Subscribe(OnDamaged)
                Char.EliminatedEvent().Subscribe(OnEliminated)
                break
            Sleep(0.1)

    OnDamaged(Result:damage_result):void =
        if:
            TargetChar := fort_character[Result.Target]
            VictimAgent := TargetChar.GetAgent[]
            Instigator := Result.Instigator?
            InstigatingAgent := Instigator.GetInstigatorAgent[]
            InstigatingPlayer := player[InstigatingAgent]
        then:
            if (IgnoreSelfDamage? and InstigatingAgent = VictimAgent):
                return
            if (set LastDamagerByVictim[VictimAgent] = InstigatingPlayer) {}
            AccumulateDamageXP(VictimAgent, Result.Amount)

    # Tip: don't do heavy work in the same frame as the elimination (other systems react
    # to it too). Deferring by a fraction of a second spreads the cost over several frames.
    OnEliminated(Result:elimination_result):void =
        spawn{OnEliminatedLater(Result)}

    OnEliminatedLater(Result:elimination_result)<suspends>:void =
        Sleep(0.3)
        OnEliminatedNow(Result)

    OnEliminatedNow(Result:elimination_result):void =
        VictimChar := Result.EliminatedCharacter
        if (VictimAgent := VictimChar.GetAgent[]):
            var KillerCandidate : ?player = false
            if (KillerChar := Result.EliminatingCharacter?, KillerAgent := KillerChar.GetAgent[]):
                if (KillerAgent = VictimAgent):
                    ResetDamageForVictim(VictimAgent)
                    return
                if (KillerPlayer := player[KillerAgent]):
                    set KillerCandidate = option{KillerPlayer}

            if (KillerPlayer := KillerCandidate?):
                PayOut(KillerPlayer, VictimAgent)
            else if (LastDamager := LastDamagerByVictim[VictimAgent]):
                if (VictimPlayer := player[VictimAgent], LastDamager = VictimPlayer):
                    ResetDamageForVictim(VictimAgent)
                    return
                PayOut(LastDamager, VictimAgent)
            ResetDamageForVictim(VictimAgent)

    PayOut(Killer:player, Victim:agent):void =
        if (XPPerKill > 0):
            AddXP(Killer, XPPerKill)
        if (Stored := DamageXPByVictim[Victim], Stored > 0):
            AddXP(Killer, Stored)

    AccumulateDamageXP(Victim:agent, Amount:float):void =
        if (XPPerDamagePoint <= 0.0):
            return
        if (XP := Int[Amount * XPPerDamagePoint], XP > 0):
            Current := if (Existing := DamageXPByVictim[Victim]) then Existing else 0
            if (set DamageXPByVictim[Victim] = Current + XP) {}

    ResetDamageForVictim(Victim:agent):void =
        if (set DamageXPByVictim[Victim] = 0) {}

    AddXP(Target:player, Delta:int):void =
        if (Delta <= 0):
            return
        if (Stat := XPStat?):
            Current := if (V := Stat.GetValue[Target]) then V else 0
            if (Stat.SetValue[Target, Current + Delta]) {}
