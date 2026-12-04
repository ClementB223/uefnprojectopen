# UEFN validation errors: why "nothing changed in game"

When you push changes or launch a session, UEFN validates the project. **One** validation error makes the whole
upload fail: the session starts with the old version, and you think your changes don't work.

## How to see it

- Editor log: search for `UEFNValidation` (and `Upload ->` / `Error`).
- MCP: `ConsoleToolset.LogsToolset` -> `GetLogEntries`.
- Before a session: `EditorToolset.AssetToolset` -> `ValidateAssets {"assetPaths": [...]}` on every asset you
  imported or changed.

Warnings such as "only one LOD" or "minimum LOD" don't block. Errors do.

## Texture rules that pass validation

| Problem | Fix |
|---|---|
| Size is not a power of two | Make it 256 / 512 / 1024..., or set `powerOfTwoMode = StretchToPowerOfTwo` |
| Mips set to `NoMipmaps` | `mipGenSettings = FromTextureGroup` (UEFN requires streamable textures) |
| Texture too big for UI | UI-group textures must stay small (a 4096 UI texture was refused); 1024 max is safe |
| Pixel art looks blurry | Filter `Nearest` is fine, **but** keep mips `FromTextureGroup` |

A texture imported with a non power of two size is automatically set to `NoMipmaps`, so it fails twice.

## Sharp panels in the world

Signs, menus on walls and atlases placed in the level go blurry at low graphics quality because of streaming.

- Group `TEXTUREGROUP_UI` + `NeverStream = true` + `LODBias = 0` (BC7 compression): sharp **and** passes validation.
- Group `World` + `NeverStream = true` is **refused** ("must support streaming").
- Keep world atlases at 1024: a 4096 atlas gets downscaled in game and text becomes unreadable.

Watch memory: never-streamed textures stay loaded all the time.

## Overwriting an asset

`import` refuses to overwrite an existing texture. Import under a new name, re-link the material, then delete the old
asset.

## Names that stay blocked

After a failed import, the asset names can stay reserved. Use a new name rather than fighting it.

## Island name moderation

The project / island name goes through moderation: a word judged inappropriate gets the name refused. Pick a neutral
project name; the public title can be set later.
