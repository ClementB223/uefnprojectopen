# MCP recipes for everyday UEFN work

Concrete recipes built on the [MCP protocol](01-mcp-protocol.md), using the [`tools/uefn_mcp.py`](../../tools/uefn_mcp.py)
client. Commands assume `python tools/uefn_mcp.py ...` (or `py` on Windows).

## Build Verse and read the errors

```
python tools/uefn_mcp.py build
```

Prints `BUILD OK` or each error as `file:line  message`. I build after every Verse change: it is much faster than
switching to the editor and reading the Verse panel.

## Find a device and change a setting

```
python tools/uefn_mcp.py find "Round Timer"                 # label | class | actor path
python tools/uefn_mcp.py list "Round Timer"                 # every Verse/device property it exposes
python tools/uefn_mcp.py props "Round Timer" Duration
python tools/uefn_mcp.py set "Round Timer" Duration 420
```

Devices are addressed by their **exact label**: give every important device a unique, readable label in the
Outliner. It makes scripts and checklists possible.

## Pre-publish checklist

Every test switch (`TestGiveOnJoin`, `DebugPrints`, short timers...) is a device property. List them in a JSON file
with the value they must have when publishing:

```json
[
  ["Game Manager", "RoundSeconds", 390],
  ["Game Manager", "DebugPrints", false],
  ["Shop", "TestFreeItems", false]
]
```

```
python tools/uefn_mcp.py checklist checklist.json
```

Each line prints `OK` or `/!\` with the current value. Run it before every publish: forgetting a test switch in a
live island is the most common (and most embarrassing) mistake.

## Run editor Python

For anything the toolsets don't cover (placing hundreds of actors, batch material changes, importing a folder of
meshes), run Python inside the editor:

```json
{"script": {"content": "import unreal\nprint(unreal.Paths.project_dir())"}}
```

```
python tools/uefn_mcp.py call <PythonScriptingToolset> execute_python script.json
```

(The exact toolset name depends on your UEFN version: run `toolsets` to find it.)

### Save what you changed

Changes made from Python live in memory until saved. With **One File Per Actor** levels, every actor is its own
package: mark it modified **before** changing it, then save the dirty packages, otherwise nothing is written:

```python
actor.modify()
actor.set_actor_location(loc, False, False)
unreal.EditorLoadingAndSavingUtils.save_dirty_packages(True, True)
```

## Capture the viewport to check your work

Placing things by script is blind. After each batch, move the camera and take a viewport capture, then look at it
before calling the job done. I keep a small script `see.py x y z pitch yaw out.png` that positions the editor camera
and saves a capture. Tip: drop a temporary marker actor named `TEST_...` where you want to look, and delete all
`TEST_` actors at the end.

## Validate assets before a session

```
python tools/uefn_mcp.py call EditorToolset.AssetToolset ValidateAssets '{"assetPaths": ["/MyIsland/Textures/T_Logo"]}'
```

A single validation error makes the whole "push changes" fail, and you see nothing new in game. See
[validation errors](../07-debugging-and-performance/validation-errors.md).

## Read the editor log

```
python tools/uefn_mcp.py call ConsoleToolset.LogsToolset GetLogEntries '{}'
```

Search for `UEFNValidation` and `Error`. The in-game log (Verse `Print`, runtime errors) is a different file on
the client: `%LOCALAPPDATA%\FortniteGame\Saved\Logs\FortniteGame.log` (written with a delay).

## Workflow rules I follow

- **Read freely, change carefully.** Scripts that only read (find, props, logs) are safe to run anytime.
- **One script per job, kept in the project's source folder**, not in a temp folder: you will need it again.
- **Scripts that rebuild a whole area must be idempotent**: delete what they created before (by label prefix),
  then create again, so re-running never duplicates actors.
- **Never copy an `actorGuid`** from one actor to another.
- **Before deleting a device**, set to `null` the Verse fields that reference it.
- **Close UEFN before reverting files** with git or a backup: the editor would overwrite them on save.
