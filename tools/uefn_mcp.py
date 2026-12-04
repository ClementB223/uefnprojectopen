"""Tiny client for UEFN's local MCP server (http://127.0.0.1:8000/mcp). No dependency, Python 3.8+.

UEFN must be open with your project loaded.

Usage:
  python uefn_mcp.py toolsets                         list the toolsets
  python uefn_mcp.py describe <toolset>               tools + argument schemas of a toolset
  python uefn_mcp.py call <toolset> <tool> [json]     call any tool (json = arguments, or a path to a .json file)
  python uefn_mcp.py build                            build all Verse, print the errors
  python uefn_mcp.py find <text>                      actors whose label contains <text>
  python uefn_mcp.py list <label>                     properties exposed by a device (exact label)
  python uefn_mcp.py props <label> <prop> [prop...]   read device properties
  python uefn_mcp.py set <label> <prop> <json-value>  write a device property (420, true, "\\"text\\"", null)
  python uefn_mcp.py checklist <file.json>            check release values: [["label", "prop", value], ...]

See docs/08-uefn-mcp/ for the protocol and recipes.
"""
import json
import os
import sys
import urllib.request

URL = os.environ.get("UEFN_MCP_URL", "http://127.0.0.1:8000/mcp")
HEADERS = {"Content-Type": "application/json", "Accept": "application/json, text/event-stream"}


def post(body, session=None):
    headers = dict(HEADERS)
    if session:
        headers["Mcp-Session-Id"] = session
    req = urllib.request.Request(URL, json.dumps(body).encode(), headers)
    with urllib.request.urlopen(req, timeout=600) as r:
        raw = r.read().decode("utf-8", "replace")
        sid = r.headers.get("Mcp-Session-Id")
    # Responses may come back as server-sent events: keep the data lines.
    if raw.lstrip().startswith("event:") or "\ndata:" in raw or raw.startswith("data:"):
        raw = "\n".join(l[5:].strip() for l in raw.splitlines() if l.startswith("data:"))
    return (json.loads(raw) if raw.strip() else None), sid


def open_session():
    try:
        _, sid = post({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {
            "protocolVersion": "2025-03-26", "capabilities": {},
            "clientInfo": {"name": "uefn-mcp-cli", "version": "1"}}})
    except OSError as e:
        sys.exit(f"MCP not reachable ({e}). Open UEFN with your project loaded.")
    post({"jsonrpc": "2.0", "method": "notifications/initialized"}, sid)
    return sid


def call(sid, name, args):
    res, _ = post({"jsonrpc": "2.0", "id": 2, "method": "tools/call",
                   "params": {"name": name, "arguments": args}}, sid)
    if "error" in res:
        return json.dumps(res["error"], ensure_ascii=False, indent=1)
    out = []
    for c in res.get("result", {}).get("content", []):
        if c.get("type") == "image":
            import base64, tempfile, time
            ext = c.get("mimeType", "image/png").split("/")[-1]
            path = os.path.join(tempfile.gettempdir(), f"uefn_capture_{int(time.time() * 1000)}.{ext}")
            with open(path, "wb") as f:
                f.write(base64.b64decode(c["data"]))
            out.append(f"[image saved: {path}]")
        else:
            out.append(c.get("text", json.dumps(c, ensure_ascii=False)))
    return "\n".join(out)


# A UEFN update renamed toolsets (EditorToolset.*), tools (PascalCase) and arguments (camelCase).
# Old names are translated on the fly so older scripts keep working.
RENAMED = {
    "editor_toolset.toolsets.scene.SceneTools": "EditorToolset.LevelToolset",
    "editor_toolset.toolsets.actor.ActorTools": "EditorToolset.ActorToolset",
    "editor_toolset.toolsets.object.ObjectTools": "EditorToolset.ObjectToolset",
    "editor_toolset.toolsets.asset.AssetTools": "EditorToolset.AssetToolset",
    "editor_toolset.toolsets.material_instance.MaterialInstanceTools": "EditorToolset.MaterialInstanceToolset",
    "editor_toolset.toolsets.material.MaterialTools": "EditorToolset.MaterialToolset",
    "editor_toolset.toolsets.texture.TextureTools": "EditorToolset.TextureToolset",
    "editor_toolset.toolsets.primitive.PrimitiveTools": "EditorToolset.PrimitiveToolset",
    "ValkyrieToolset.VerseToolset": "VerseToolset.VerseToolset",
    "ValkyrieToolset.DeviceToolset": "ValkyrieFortniteToolset.DeviceToolset",
    "EditorToolset.LogsToolset": "ConsoleToolset.LogsToolset",
}
TOOL_RENAMED = {("EditorToolset.AssetToolset", "SaveAssets"): "SaveAsset"}
ARG_RENAMED = {"snap_to_ground": "bSnapToGround", "collision_channels": "collisionChannels"}


def _camel(k):
    if k in ARG_RENAMED:
        return ARG_RENAMED[k]
    head, *rest = k.split("_")
    return head + "".join(w[:1].upper() + w[1:] for w in rest)


def _pascal(n):
    return n if "_" not in n and n[:1].isupper() else "".join(w[:1].upper() + w[1:] for w in n.split("_"))


def tool(sid, toolset, name, args):
    if toolset in RENAMED:
        toolset = RENAMED[toolset]
        name = TOOL_RENAMED.get((toolset, _pascal(name)), _pascal(name))
        args = {_camel(k): v for k, v in (args or {}).items()}
        if name == "FindActors" and "filter" not in args:
            args = {"filter": args}
    out = call(sid, "call_tool", {"toolset_name": toolset, "tool_name": name, "arguments": args or {}})
    if name == "FindActors":
        try:
            d = json.loads(out)
            for a in d.get("returnValue") or []:
                a.setdefault("label", a.get("actorLabel") or "")
                if "actorPath" not in a:
                    a["actorPath"] = (a.get("actor") or {}).get("refPath") or a.get("refPath") or a.get("path", "")
            out = json.dumps(d)
        except ValueError:
            pass
    return out


LEVEL = "editor_toolset.toolsets.scene.SceneTools"
DEVICES = "ValkyrieToolset.DeviceToolset"
VERSE = "ValkyrieToolset.VerseToolset"


def find(sid, text):
    out = tool(sid, LEVEL, "find_actors", {"name": text, "collision_channels": []})
    try:
        return json.loads(out)["returnValue"]
    except (ValueError, KeyError):
        sys.exit(out)


def device_ref(sid, label):
    hits = [x for x in find(sid, label) if x["label"] == label]
    if len(hits) != 1:
        sys.exit(f"{len(hits)} actor(s) with the exact label '{label}'. Try: find {label}")
    return {"refPath": hits[0]["actorPath"]}


def load_json(s):
    if os.path.isfile(s):
        with open(s, encoding="utf-8") as f:
            return json.load(f)
    return json.loads(s)


def main(a):
    if not a:
        sys.exit(__doc__)
    sid = open_session()
    cmd = a[0]
    if cmd == "toolsets":
        print(call(sid, "list_toolsets", {}))
    elif cmd == "describe":
        print(call(sid, "describe_toolset", {"toolset_name": a[1]}))
    elif cmd == "call":
        print(tool(sid, a[1], a[2], load_json(a[3]) if len(a) > 3 else {}))
    elif cmd == "build":
        out = tool(sid, VERSE, "BuildAll", {})
        try:
            diags = json.loads(out)["returnValue"] or []
        except (ValueError, KeyError, TypeError):
            sys.exit(out)
        errors = [d for d in diags if d.get("severity") == "Error"]
        print(f"BUILD {'FAILED' if errors else 'OK'}: {len(errors)} error(s), {len(diags) - len(errors)} warning(s)")
        for d in errors:
            print(f'  {d.get("filePath")}:{d.get("span", {}).get("startLine")}  {d.get("message")}')
    elif cmd == "checklist":
        for label, prop, want in load_json(a[1]):
            out = tool(sid, DEVICES, "GetDeviceProperties", {"device": device_ref(sid, label), "propertyNames": [prop]})
            try:
                got = json.loads(json.loads(out)["returnValue"])[prop]
            except (ValueError, KeyError):
                got = out
            print(f'{"OK " if got == want else "/!\\"} {label}.{prop} = {got} (release value {want})')
    elif cmd == "find":
        for x in find(sid, a[1]):
            print(f'{x["label"]}  |  {x.get("class", {}).get("refPath", "").rsplit(".", 1)[-1]}  |  {x["actorPath"]}')
    elif cmd == "list":
        print(tool(sid, DEVICES, "ListDeviceProperties", {"device": device_ref(sid, a[1])}))
    elif cmd == "props":
        print(tool(sid, DEVICES, "GetDeviceProperties", {"device": device_ref(sid, a[1]), "propertyNames": a[2:]}))
    elif cmd == "set":
        json.loads(a[3])  # the value must be valid JSON
        print(tool(sid, DEVICES, "SetDeviceProperty", {"device": device_ref(sid, a[1]), "propertyName": a[2], "value": a[3]}))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(sys.argv[1:])
