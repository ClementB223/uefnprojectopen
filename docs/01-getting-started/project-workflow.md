# A workflow for UEFN projects that ship

How I organize a UEFN project from the first prototype to updates of a live island.

## Folders

- **Verse** in the project's Verse folder, split by system (game manager, shop, input, translations, save...). Files over
  a few thousand lines get slow to edit: split them, or generate one big file from parts with a small script.
- **Source assets** (Blender files, raw images, sounds, scripts) **outside** the UEFN content folders, in a
  `SourceAssets/` or separate folder, so UEFN never imports them by accident.
- **Notes**: one `NOTES.md` per project with the game rules, the device list, the decisions and the
  pitfalls found. Update it the moment you learn something; a week later you won't remember.

## Backups

- Before a big change: copy the Verse files (or the whole project) to a dated backup folder, or commit with git.
- Close UEFN before restoring files: the editor overwrites files it has open.
- Changes made in the editor during a live session are only on disk after saving in UEFN.

## Iteration loop

1. Change Verse -> build (by script, see [MCP](../08-uefn-mcp/01-mcp-protocol.md)) -> fix errors.
2. Push changes / launch a session.
3. Check the logs (validation, Verse `Print`, runtime errors).
4. Note what worked and what didn't.

## Test switches

Every test helper is an `@editable` (free items on join, short day length, debug prints, skip intro). Default them to
the **release** value when possible, and list them in a pre-publish checklist.

## Start from a blank map when you can

Copying a whole existing project to start a new island is fast, but a new island that is a copy of another one can be
treated as duplicate content. Start from a blank project and **copy only the Verse systems and assets** you need.

## Reuse before rewriting

Before building a menu, an animation or a system, check if you already solved it in another project. Port it as-is
(with its animations and details) and adapt, instead of a simplified rewrite that loses what made it work.

## Copy what works

For UI, menus and game feel, study islands in the same genre that have thousands of players: their layouts have been
tested on real players. Match their conventions (where the shop is, how the HUD reads), then add your own identity.
