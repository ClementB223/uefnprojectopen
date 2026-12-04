# uefn-verse-modules — Open-source Verse modules for UEFN

Reusable **Verse** code and documentation for **Unreal Editor for Fortnite (UEFN)**,
extracted from the development of my Fortnite Creative map **[À COMPLÉTER : nom de la map]**.

> 🚧 **Status: early setup.** The repository structure is in place; Verse modules and
> documentation are being cleaned up and added progressively.

---

## About the map

**[À COMPLÉTER : nom de la map]** ([À COMPLÉTER : island code, e.g. `0000-0000-0000`]) is a
[À COMPLÉTER : genre — e.g. tycoon, PvP arena, deathrun…] experience built with UEFN and Verse.

[À COMPLÉTER : 2–3 sentences on the gameplay and what makes it interesting.]

## About this project

I am an independent Fortnite Creative developer, currently working full-time on my maps during a
sabbatical year. While building [À COMPLÉTER : nombre] maps, I wrote many Verse systems and
notes that are **not specific to my game**: score handling, timers, team logic, progression, custom
devices, and more.

This repository shares those **generic building blocks** so other creators don't have to rebuild
them from scratch. It contains **only source code (`.verse`) and documentation (`.md`)**:
no map, no assets, no binaries. The map's own content, design and art stay private.

**Goals**

- Give UEFN creators clean, commented, drop-in Verse modules.
- Document Verse patterns and pitfalls learned while shipping real maps.
- Grow a small library maintained together with the community.

---

## Modules

All modules live in [`Verse/`](Verse/). Each module is self-contained and can be copied
independently.

| Module | What it does | Status |
|---|---|---|
| [À COMPLÉTER] | [À COMPLÉTER] | 🚧 Coming soon |

<!-- Exemple de ligne une fois les modules ajoutés :
| [`score_manager`](Verse/score_manager/) | Tracks per-player and per-team score, fires events on change | ✅ Stable |
-->

---

## Documentation

Verse notes and guides, organized by theme in [`docs/`](docs/):

1. [**Getting started**](docs/01-getting-started/): setting up UEFN, project structure, first Verse device.
2. [**Verse language**](docs/02-verse-language/): syntax, types, failure contexts, concurrency (`spawn`, `race`, `sync`), classes and interfaces.
3. [**Devices**](docs/03-devices/): writing `creative_device` classes, `@editable` properties, binding to Fortnite devices and events.
4. [**Game systems**](docs/04-game-systems/): score, timers, rounds, teams, spawning, elimination handling.
5. [**UI & HUD**](docs/05-ui-and-hud/): Verse UI widgets, HUD messages, player-specific UI.
6. [**Persistence & progression**](docs/06-persistence-and-progression/): persistable data, player stats, unlocks and levels.
7. [**Debugging & performance**](docs/07-debugging-and-performance/): logging, common errors, profiling and optimization tips.

<!-- Le sommaire détaillé (un lien par fichier .md) sera généré quand les docs seront ajoutées. -->

---

## Installation in a UEFN project

1. **Download** this repository (`Code → Download ZIP`) or clone it:
   ```bash
   git clone https://github.com/[À COMPLÉTER : pseudo GitHub]/uefn-verse-modules.git
   ```
2. **Open your UEFN project** and locate its Verse folder: in UEFN, open
   **Verse Explorer**, right-click your project → **Open in File Explorer**
   (usually `Documents/Fortnite Projects/<YourProject>/Plugins/<YourProject>/Content/`).
3. **Copy the module folder(s)** you need from `Verse/` into that folder.
4. In UEFN, click **Verse → Build Verse Code** (`Ctrl+Shift+B`). Fix any path errors if your
   project uses a different module structure.
5. **Drag the module's device** from the Content Browser into your level and configure its
   `@editable` properties in the Details panel.

> Requirements: a recent version of UEFN. Each module's header comment lists any Fortnite device
> it depends on.

---

## Usage example

Typical pattern: reference a module's device from your own game-manager device.
Names below are placeholders until the first modules are published.

```verse
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

# Your own game manager, placed in the level.
my_game_manager := class(creative_device):

    # Drag the module's device onto this slot in the Details panel.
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
- [ ] Publish the first generic Verse modules: [À COMPLÉTER]
- [ ] Publish the Verse documentation, organized by theme
- [ ] Add a usage example for every module
- [ ] Add a small demo island setup guide (no assets, just device placement steps)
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
