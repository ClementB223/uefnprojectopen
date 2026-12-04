# Driving UEFN from scripts: the local MCP server

Recent UEFN versions expose a local **MCP server** (Model Context Protocol) while the editor is open. Any script
(or AI assistant) can then call editor tools: find actors, read and change device properties, build Verse, run
editor Python, import assets, capture the viewport... This is how I automate most of the repetitive editor work on
my islands.

This page documents the raw protocol, so you can call it from any language without a dependency. A ready-made
Python client is in [`tools/uefn_mcp.py`](../../tools/uefn_mcp.py).

## Endpoint

```
POST http://127.0.0.1:8000/mcp
Content-Type: application/json
Accept: application/json, text/event-stream
```

UEFN must be open **with the project loaded**. "Connection refused" = the editor is closed or still loading.

## Session handshake

1. `initialize` (JSON-RPC). The response carries an `Mcp-Session-Id` **header**: keep it.

```json
{"jsonrpc": "2.0", "id": 1, "method": "initialize",
 "params": {"protocolVersion": "2025-03-26", "capabilities": {},
            "clientInfo": {"name": "my-tool", "version": "1"}}}
```

2. Send the `notifications/initialized` notification with the `Mcp-Session-Id` header.
3. Every later request carries the same `Mcp-Session-Id` header.

Responses can come back as **server-sent events** (`event: ...` / `data: ...` lines): strip the `data:` prefix
and parse the JSON.

## Toolsets

The server groups tools in **toolsets**. Three meta-tools are enough to discover everything:

| Tool | Arguments | Use |
|---|---|---|
| `list_toolsets` | `{}` | names of all toolsets |
| `describe_toolset` | `{"toolset_name": "..."}` | tools of a toolset + JSON schemas of their arguments |
| `call_tool` | `{"toolset_name", "tool_name", "arguments"}` | call one tool |

```json
{"jsonrpc": "2.0", "id": 2, "method": "tools/call",
 "params": {"name": "call_tool",
            "arguments": {"toolset_name": "VerseToolset.VerseToolset",
                          "tool_name": "BuildAll", "arguments": {}}}}
```

Always run `describe_toolset` before using a toolset you don't know: schemas change between UEFN releases.

## Toolsets I use the most

| Toolset | Typical tools |
|---|---|
| `EditorToolset.LevelToolset` | `FindActors` (by label, class, bounds) |
| `EditorToolset.ActorToolset` | set label, add a component, transform |
| `EditorToolset.ObjectToolset` | `ListProperties`, `SetProperties` (values as a **JSON string**) |
| `EditorToolset.AssetToolset` | `SaveAsset`, `ValidateAssets`, delete |
| `EditorToolset.MaterialToolset` / `MaterialInstanceToolset` | build materials, recompile, set parameters |
| `EditorToolset.TextureToolset` | texture settings (group, mips, streaming) |
| `ValkyrieFortniteToolset.DeviceToolset` | `ListDeviceProperties`, `GetDeviceProperties`, `SetDeviceProperty` |
| `VerseToolset.VerseToolset` | `BuildAll` (compile all Verse) |
| `ConsoleToolset.LogsToolset` | `GetLogEntries` (editor log, validation errors) |
| `...PythonScriptingTools` | `execute_python`: run editor Python inside UEFN |

## Things that bite

- **Renames between releases.** One UEFN update renamed toolsets (`editor_toolset.toolsets.scene.SceneTools` ->
  `EditorToolset.LevelToolset`), tools (snake_case -> PascalCase) and arguments (snake_case -> camelCase). Keep a
  small translation table in your client so old scripts keep working.
- **Device references** are objects: `{"device": {"refPath": "<actor path>"}}`. Get the actor path from
  `FindActors` (pass an empty `collisionChannels` list to match everything).
- **`SetDeviceProperty.value` is a JSON-encoded string**: `"420"`, `"true"`, `"\"some text\""`, `"null"`.
- **`BuildAll` success** = an empty diagnostics list (`{"returnValue": []}`). Anything with severity `Error` failed.
- **`@editable` links can't be set by MCP** (device -> Verse field). Use Verse tags instead
  (see [tags instead of editables](../03-devices/tags-instead-of-editables.md)).
- **Long calls.** Imports and builds can take minutes: use a long HTTP timeout (10 min).
- **Never call the MCP from inside `execute_python`.** A script that is itself an MCP client, run inside the editor,
  makes the editor wait for itself: UEFN freezes and has to be killed. MCP clients run outside, editor Python inside.
