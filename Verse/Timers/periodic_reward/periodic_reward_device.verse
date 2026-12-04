# periodic_reward_device
# ------------------------------------------------------------------------------
# Rewards every player in the match at a fixed interval (playtime reward):
# every IntervalSeconds, each player receives RewardAmount of an item through an
# Item Granter device, and sees a short "+N" message at the top of the screen.
#
# - Keeps a per-player running total (GetTotal) you can read from other devices.
# - The on-screen message is per player and replaces the previous one cleanly.
#
# Dependencies: one Item Granter device holding the reward item (gold, coins...).
# ------------------------------------------------------------------------------
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /Verse.org/Verse }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }

periodic_reward_device := class(creative_device):

    @editable
    RewardAmount : int = 10
    @editable
    IntervalSeconds : float = 180.0
    # Item Granter that holds the reward item.
    @editable
    Granter : ?item_granter_device = false
    # If true, grants the item at ItemIndex; otherwise grants the granter's default item.
    @editable
    UseItemIndex : logic = true
    @editable
    ItemIndex : int = 0
    @editable
    ShowMessage : logic = true
    @editable
    MessageDuration : float = 3.0
    @editable
    MessageTextSize : float = 20.0
    # Vertical position of the message (0 = top of the screen, 1 = bottom).
    @editable
    MessageAnchorY : float = 0.12

    var TotalByPlayer : [player]int = map{}
    var MessageByPlayer : [player]canvas = map{}

    RewardMessage<localizes>(Amount:int):message = "+{Amount}"

    OnBegin<override>()<suspends>:void =
        loop:
            Sleep(IntervalSeconds)
            RewardAllPlayers()

    RewardAllPlayers():void =
        if (RewardAmount <= 0):
            return
        for (P : GetPlayspace().GetPlayers(), P.IsActive[]):
            AddReward(P, RewardAmount)
            if (ShowMessage?):
                spawn{ShowRewardText(P, RewardAmount)}

    AddReward(Target:player, Amount:int):void =
        NewTotal := GetTotal(Target) + Amount
        if (set TotalByPlayer[Target] = NewTotal) {}
        if (G := Granter?):
            if (UseItemIndex?):
                G.SetItemGrantCountAtIndex(ItemIndex, Amount)
                G.GrantItemIndex(Target, ItemIndex)
            else:
                set G.DefaultItemCount = Amount
                G.GrantItem(Target)

    GetTotal(Target:player)<transacts>:int =
        if (V := TotalByPlayer[Target]) then V else 0

    # Pattern: one widget per player, stored in a map. Before showing a new one, remove
    # the old one; when the timer ends, only remove the widget if it is still the current one
    # (another reward may have replaced it in the meantime).
    ShowRewardText(P:player, Amount:int)<suspends>:void =
        if (PlayerUI := GetPlayerUI[P]):
            if (Old := MessageByPlayer[P]):
                PlayerUI.RemoveWidget(Old)
            Text := text_block:
                DefaultText := RewardMessage(Amount)
                DefaultTextColor := color{R := 1.0, G := 0.9, B := 0.2}
                DefaultTextSize := MessageTextSize
            Canvas := canvas:
                Slots := array:
                    canvas_slot:
                        Widget := Text
                        Anchors := anchors{Minimum := vector2{X := 0.5, Y := MessageAnchorY}, Maximum := vector2{X := 0.5, Y := MessageAnchorY}}
                        Alignment := vector2{X := 0.5, Y := 0.0}
                        SizeToContent := true
            if (set MessageByPlayer[P] = Canvas) {}
            PlayerUI.AddWidget(Canvas)
            Sleep(MessageDuration)
            if (Current := MessageByPlayer[P], Current = Canvas):
                PlayerUI.RemoveWidget(Canvas)
