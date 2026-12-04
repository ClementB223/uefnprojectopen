# Publishing an island: checklist and lessons

## Before every publish

- [ ] **Test switches off**: every `TestXxx` / `DebugPrints` / short timer back to its release value. Keep the list in
      a checklist file and check it by script (see [MCP recipes](../08-uefn-mcp/02-mcp-recipes.md)).
- [ ] **Test-only actors removed**: markers, test buttons, "give everything" pads (name them `TEST_` so they are easy to
      find).
- [ ] **Verse builds** with no error, and no new warning you don't understand.
- [ ] **Validation passes** (no texture / material error), see [validation errors](../07-debugging-and-performance/validation-errors.md).
- [ ] **A full test session** with several players: join, play a whole round, leave, rejoin (rejoin bugs are common).
- [ ] **Persistence**: an existing save still loads (no field renamed or removed).
- [ ] **Translations**: menus checked in a long language.
- [ ] **Controller**: every menu usable with a gamepad.

## Rules that got me refused or that matter

- Don't show the word **"XP"** on screen or in the island description when your island gives custom rewards: my publish
  was refused for it. Use words like "REWARD" or "FREE CHEST".
- **No paid randomness without clear odds**: if V-Bucks buy anything random, the exact odds must be shown before the
  purchase, and it must respect the paid-random-items restriction for players where it's not allowed. Simplest:
  never sell random items.
- Don't sell anything that only skips time or guarantees a random reward if you are unsure about the rules; read the
  current Epic rules before adding a shop item.
- Rate your content honestly in the age-rating questionnaire (crude humor, violence...).
- Thumbnails: no currency symbols or fake rewards.

## Publish rhythm

Each publish restarts some of Fortnite's calibration for the island (for example the XP status stays on "Analyzing"
for a while). Publishing a new version every day keeps the island in that state.

- **Batch changes**: about one update per week.
- Do a last full test session before publishing, to avoid a hotfix the next day.
- Then don't republish for a few days.

## After publishing

- Watch the first sessions in the creator analytics: click-through rate (thumbnail / title), session length, retention.
- Keep a changelog (version number + date + what changed): you will need it to understand changes in the numbers.
