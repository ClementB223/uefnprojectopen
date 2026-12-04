# uefnprojectopen — Open-source Verse modules for UEFN

Reusable **Verse** code and documentation for **Unreal Editor for Fortnite (UEFN)**, extracted from
the development of my Fortnite Creative islands, published under the creator code **myemerald**.

> 🚧 **Status: early stage.** The repository structure, license and contribution guidelines are in
> place. Verse modules and documentation are being cleaned up and published progressively.

---

## About the map

**Steal Santa's Gifts** (island code **`2234-7755-1615`**) is a casual tycoon / simulator island
built with UEFN and Verse, tagged *casual*, *simulator*, *tycoon* and *just for fun*.

- Play it: [fortnite.com/@myemerald/2234-7755-1615](https://www.fortnite.com/@myemerald/2234-7755-1615)
- Stats: [fortnite.gg/island/2234-7755-1615](https://fortnite.gg/island/2234-7755-1615)
- Creator page: [fortnite.gg/creator/myemerald](https://fortnite.gg/creator/myemerald)

It is one of the five islands I have built with UEFN. Their gameplay relies on systems every
Creative map needs: score, timers, teams, player progression and custom Verse devices.

## About this project

I am an independent Fortnite Creative developer, currently working full-time on my islands during
a sabbatical year. While building five maps, I wrote many Verse systems and notes that are
**not specific to one game**.

This repository shares those **generic building blocks** so other creators don't have to rebuild
them from scratch. It contains **only source code (`.verse`), documentation (`.md`) and a small
dependency-free Python tool** to drive UEFN through its local MCP server: no map, no assets, no binaries. The islands' own content, design and art stay private.

**Goals**

- Give UEFN creators clean, commented, drop-in Verse modules.
- Document Verse patterns and pitfalls learned while shipping real islands.
- Grow a small library maintained together with the community.

---

## Modules

All modules live in [`Verse/`](Verse/). Each module is self-contained and can be copied
independently. The first modules are being extracted from my islands and will be listed here as
they are published, grouped by family:

| Family | Scope |
|---|---|
| **Score** | Per-player and per-team score tracking, score events |
| **Timers** | Countdowns, round timers, cooldowns |
| **Teams** | Team assignment, balancing, team-wide events |
| **Progression** | Player levels, unlocks, upgrades (tycoon / simulator style) |
| **Custom devices** | Reusable `creative_device` classes wrapping common Fortnite devices |

**Published modules**

| Module | Family | What it does |
|---|---|---|
| [`kill_xp`](Verse/Progression/kill_xp/) | Progression | XP for damage dealt and eliminations, stored in a Stat Creator |
| [`periodic_reward`](Verse/Timers/periodic_reward/) | Timers | Gives every player an item at a fixed interval, with an on-screen "+N" |
| [`killstreak`](Verse/Score/killstreak/) | Score | Kills since last death, rewards (triggers) at thresholds |
| [`group_teleport`](Verse/Teams/group_teleport/) | Teams | Sends every player to their own teleporter at once |
| [`player_save`](Verse/Persistence/player_save/) | Progression | Safe template for persistent player data (weak_map + persistable) |
| [`item_refresh`](Verse/CustomDevices/item_refresh/) | Custom devices | Keeps an item "infinite" by swapping it for a fresh copy |
| [`cinematic_freeze`](Verse/CustomDevices/cinematic_freeze/) | Custom devices | Plays a cinematic with the player frozen and hidden |
| [`outlined_text`](Verse/UI/outlined_text/) | UI | Outlined text widget readable on any background |
| [`number_format`](Verse/Utils/number_format/) | Utils | `1250` -> `1.2K`, `3400000` -> `3.4M` |
| [`player_maps`](Verse/Utils/player_maps/) | Utils | Per-player map helpers and leaderboard sorting |

**Tool:** [`tools/uefn_mcp.py`](tools/uefn_mcp.py): build Verse, find actors, read / write device properties and run a
pre-publish checklist from the command line, through UEFN's local MCP server.

---

## Documentation

Verse notes and guides, organized by theme in [`docs/`](docs/):

1. **Getting started**: [a workflow for UEFN projects that ship](docs/01-getting-started/project-workflow.md)
2. **Verse language**: [pitfalls learned while shipping islands](docs/02-verse-language/verse-pitfalls.md) ·
   [time, loops and concurrency](docs/02-verse-language/time-and-concurrency.md)
3. **Devices**: [tags instead of `@editable`](docs/03-devices/tags-instead-of-editables.md) ·
   [device gotchas](docs/03-devices/device-gotchas.md)
4. **Game systems**: [who gets the kill? elimination credit](docs/04-game-systems/elimination-credit.md) ·
   [designing a tycoon / collection loop](docs/04-game-systems/tycoon-loop.md)
5. **UI & HUD**: [per-player UI](docs/05-ui-and-hud/per-player-ui.md) ·
   [UI that survives translation](docs/05-ui-and-hud/translation-friendly-ui.md) ·
   [menus, UMG and player input](docs/05-ui-and-hud/umg-menus-and-input.md)
6. **Persistence & progression**: [persistable data rules for live islands](docs/06-persistence-and-progression/persistable-data-rules.md)
7. **Debugging & performance**: [validation errors](docs/07-debugging-and-performance/validation-errors.md) ·
   [performance lessons](docs/07-debugging-and-performance/performance.md)
8. **UEFN MCP (automation)**: [the local MCP protocol](docs/08-uefn-mcp/01-mcp-protocol.md) ·
   [everyday MCP recipes](docs/08-uefn-mcp/02-mcp-recipes.md)
9. **Assets pipeline**: [from Blender to UEFN](docs/09-assets-pipeline/blender-to-uefn.md) ·
   [custom sounds](docs/09-assets-pipeline/audio.md)
10. **Publishing**: [checklist and lessons](docs/10-publishing/publishing-checklist.md)

---

## Installation in a UEFN project

1. **Download** this repository (`Code → Download ZIP`) or clone it:
   ```bash
   git clone https://github.com/ClementB223/uefnprojectopen.git
   ```
2. **Open your UEFN project** and locate its Verse folder: in UEFN, open **Verse Explorer**,
   right-click your project → **Open in File Explorer**
   (usually `Documents/Fortnite Projects/<YourProject>/Plugins/<YourProject>/Content/`).
3. **Copy the module folder(s)** you need from `Verse/` into that folder.
4. In UEFN, click **Verse → Build Verse Code** (`Ctrl+Shift+B`).
5. **Drag the module's device** from the Content Browser into your level and configure its
   `@editable` properties in the Details panel.

> Requirements: a recent version of UEFN. Each module's header comment lists any Fortnite device
> it depends on.

---

## Usage example

Typical pattern: reference devices from your own game-manager device and drive them from Verse.

```verse
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

# Your own game manager, placed in the level.
my_game_manager := class(creative_device):

    # Drag a Timer device from your level onto this slot in the Details panel.
    @editable
    Timer : timer_device = timer_device{}

    OnBegin<override>()<suspends> : void =
        Print("Game started")
        Timer.Start()
```

Each module folder will include its own short usage example.

---

## Roadmap

- [x] Repository structure, license, `.gitignore`
- [x] Publish the first generic Verse modules (progression, timers)
- [x] Publish score, team, persistence, UI and custom-device modules
- [x] Publish the first method guides (Verse, devices, UI, persistence, MCP automation, assets, publishing)
- [x] Add a usage example for every module
- [ ] Publish more systems: daily rewards, quests, leaderboards, shop
- [ ] Publish the rest of the Verse documentation written across my five islands
- [ ] Add a demo island setup guide (no assets, just device placement steps)
- [ ] Keep modules up to date with new UEFN / Verse releases
- [ ] Accept community-contributed modules

---

## Contributing

Contributions from other UEFN creators are very welcome, whether it's a bug fix, a new module,
a doc improvement or just a question.

1. **Open an issue** to report a bug, suggest a module or ask a question.
2. **Fork** the repository and create a branch: `git checkout -b feature/my-module`.
3. Keep modules **generic and self-contained**: no map-specific logic, no assets, no binaries.
4. **Comment your code** (what the module does, its `@editable` properties, its dependencies).
5. Make sure it **builds in UEFN** without errors.
6. Open a **Pull Request** describing what you changed and how you tested it.

By contributing, you agree that your contributions are licensed under the MIT License.

---

## License

[MIT](LICENSE) © 2026 Clément Bécourt

*Fortnite, Unreal Engine and UEFN are trademarks of Epic Games, Inc. This project is not
affiliated with or endorsed by Epic Games.*
