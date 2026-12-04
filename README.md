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
them from scratch. It contains **only source code (`.verse`) and documentation (`.md`)**:
no map, no assets, no binaries. The islands' own content, design and art stay private.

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

---

## Documentation

Verse notes and guides, organized by theme in [`docs/`](docs/):

Available now:
- [Verse pitfalls learned while shipping islands](docs/02-verse-language/verse-pitfalls.md)
- [Per-player UI in Verse: practical methods](docs/05-ui-and-hud/per-player-ui.md)


1. [**Getting started**](docs/01-getting-started/): setting up UEFN, project structure, first Verse device.
2. [**Verse language**](docs/02-verse-language/): syntax, types, failure contexts, concurrency (`spawn`, `race`, `sync`), classes and interfaces.
3. [**Devices**](docs/03-devices/): writing `creative_device` classes, `@editable` properties, binding to Fortnite devices and events.
4. [**Game systems**](docs/04-game-systems/): score, timers, rounds, teams, spawning, elimination handling.
5. [**UI & HUD**](docs/05-ui-and-hud/): Verse UI widgets, HUD messages, player-specific UI.
6. [**Persistence & progression**](docs/06-persistence-and-progression/): persistable data, player stats, unlocks and levels.
7. [**Debugging & performance**](docs/07-debugging-and-performance/): logging, common errors, profiling and optimization tips.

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
- [ ] Publish score and team modules
- [ ] Publish progression and custom-device modules
- [ ] Publish the Verse documentation written across my five islands, organized by theme
- [ ] Add a usage example for every module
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
