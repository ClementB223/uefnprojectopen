# Designing a tycoon / collection loop in Verse

Notes from building collection tycoon islands (collect things, place them in your base, they earn money, upgrade,
rebirth).

## The loop

1. **Get** something (catch, open, roll, buy).
2. **Place** it in your base: it earns currency per second.
3. **Spend** currency on better things / upgrades.
4. **Rebirth**: reset progress for a permanent multiplier.
5. **Come back**: daily reward, playtime gifts, quests, offline earnings.

Each step needs feedback (sound, pop, number flying to the counter) or players don't feel the progress.

## Rarity and "1 in X"

- Give each item a weight; show the odds as **"1 in X"** (players understand it better than percentages).
- Luck multipliers (boosts, rebirths) divide X.
- Escalate the reveal with rarity: common = quick, rare = small fanfare, legendary = camera shake + color flash +
  big sound. Let the player **skip** the animation.

## Numbers

- Use short formats (`1.2K`, `3.4M`, see the `number_format` module).
- Income per second visible in the HUD; prices grow roughly exponentially, income a bit slower.

## Bases

- Fixed number of bases = max players; assign one on join, free it on leave.
- Show the owner's name on the base; some elements visible to the owner only (`MY BASE` sign).
- Animate base content only when someone is nearby (performance).

## Retention features

- **Daily reward** (7-day cycle, streak, bigger reward on day 7).
- **Playtime gifts** during the session (2, 5, 10, 20, 30, 45, 60 min).
- **Daily quests** (3 per day, simple: collect N, earn N, play N minutes).
- **Codes** players can enter (announced on social media).
- **Offline earnings** with a "WELCOME BACK" pop-up.
- **Like / follow reminder** shown at a calm moment (back in the lobby), never during action.

## Monetization (if any)

- Sell permanent conveniences (x2 income, VIP area, extra slots), not random results.
- If anything random is sold, odds must be shown, and the rules about paid random items respected.
- Deliver purchases again on join if the delivery failed (check entitlements on join).
