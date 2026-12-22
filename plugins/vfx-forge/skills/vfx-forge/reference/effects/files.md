# Effect files

One `<Name>.fx.json` in your project folder describes one tree of instances: effects, and the parts, attachments, beams, lights and meshes that hold them. A small server serves the folder on localhost, Studio builds the tree at every save, and the verdict comes back in the server's output. You change the file with your own edit tools. Custom effect code can live there too.

| Looking for | Page |
|---|---|
| One part used in several effects | files-parts.md |
| Saying what the effect is made of; `next`, `would_refuse`, `refused` in a save's line | plan.md |
| A reference video or picture | reference-block.md |
| A Lab output or library row as a texture or mesh | file-textures.md |
| Why a sync refused, replaced or left something | sync-rules.md |
| Writing a server of your own | sync-protocol.md |

## Starting

1. Fetch the server into the project folder, for a runtime the machine has:
   - Node 18 or later: `curl -fsSL https://mcp.zili.dev/sync/server.mjs -o forge-sync.mjs`, run as `node forge-sync.mjs`.
   - Python 3.8 or later: `curl -fsSL https://mcp.zili.dev/sync/server.py -o forge-sync.py`, run as `python3 forge-sync.py` (`python` or `py` on Windows).
   - Windows PowerShell 5.1 or PowerShell 7: `powershell -NoProfile -Command "Invoke-WebRequest -UseBasicParsing https://mcp.zili.dev/sync/server.ps1 -OutFile forge-sync.ps1"`, run as `powershell -NoProfile -ExecutionPolicy Bypass -File forge-sync.ps1`.
2. Run it in the background. It prints `forge-sync serving <folder> on localhost:34880; call effect_sync with port 34880 and secret <secret>`. `--port N` and `--root DIR` change those; the secret is new each run.
3. Hold the `local_sync` permission (`studio_request_permission`). `effect_sync` never asks for it by itself.
4. Call `effect_sync` with that `port` and `secret`.

`effect_sync` with nothing answers the state; `stop: true` ends it. `no_server`: no server with that secret answered on that port, so start one and pass what it printed. The same server serves the web Lab's node files under `lab/` (`lab_sync`; reference/shaders/files-on-disk.md).

## The file

JSON, with comments and trailing commas allowed.

```jsonc
{
  "vfxforge": 1,                 // the format's version
  "parent": "Workspace",         // where the root goes
  "name": "Campfire",
  "class": "Folder",
  "children": [
    {
      "name": "Base",
      "class": "Part",
      "props": { "CFrame": { "position": [0, 0.5, 0] }, "Size": [2, 1, 2], "Anchored": true, "CanCollide": false, "Transparency": 1 },
      "children": [
        {
          "name": "Flames",
          "effect": "particle",
          "values": { "Enabled": true, "Rate": 30, "Lifetime": [0.6, 1], "LightEmission": 1, "Texture": "rbxassetid://123456" }
        },
        { "name": "Glow", "class": "PointLight", "props": { "Color": "#ff8a2a", "Range": 12, "Brightness": 2 } },
        { "name": "Low", "class": "Attachment" },
        { "name": "Top", "class": "Attachment", "props": { "Position": [0, 1.5, 0] } }
      ]
    },
    {
      "name": "Heat",
      "class": "Beam",           // a beam or trail names its attachments, so it is a plain node
      "props": { "Attachment0": "Campfire.Base.Low", "Attachment1": "Campfire.Base.Top", "Width0": 1.5 },
      "attributes": { "EffectDuration": { "NumberRange": [2, 2] } }
    },
    { "name": "Logs", "class": "MeshPart", "props": { "MeshId": "rbxassetid://789", "Size": [2, 0.6, 2], "Anchored": true } },
    // an instance the user made: never written, its children are synced
    { "name": "Torch", "class": "Model", "keep": true, "children": [{ "name": "Smoke", "effect": "particle" }] }
  ]
}
```

Every node has a `name` and may have `children` and `note`. It is one of three kinds:

- **Effect node:** `effect` is an id, `values` and `modifiers` are `effect_set`'s (values.md). It is made as `effect_add` makes it, so a new particle is off with `EmitCount` 1. A `forge_mesh` node also takes `props` for its template: `MeshId` or `Shape`, `Size`, `Material`, `CastShadow` (mesh.md, The template). Shockwave pieces go in a folder of their own (shockwave.md).
- **Plain node:** any `class` Studio can make, with `props` by the names Studio shows, and `attributes`. Write a Beam or a Trail as one: before plugin 3.7.1 an effect node cannot name its two attachments. It still plays as an effect: its effect rows go in `attributes`, and modifiers go on with `effect_set` after the sync, which writes them into the file as `ForgeAttrMods_` or `ForgePropMods_` strings about 2 seconds later: read the file again before you save it, and keep those lines.
- **Kept node:** `"keep": true` and no `props`. It has to be there already and is never made, written or removed; its children are synced. This is how a file adds effects to something the user built, and the root itself may be kept. Also for scripts, unions and SurfaceAppearances, which a file cannot make.

Other keys: `plan` (plan.md) and `reference` (reference-block.md) on the root, `waive` (lint.md), `adopt` (sync-rules.md). Any other is refused. A file holds at most 2000 nodes, 32 levels deep, 800,000 bytes.

## How props are written

- Numbers, booleans and strings as they are; an enum by its name (`"Neon"`); a Color3 `"#rrggbb"`; Vector2 and Vector3 as lists; UDim `[scale, offset]`, UDim2 `[[sx, ox], [sy, oy]]`; NumberRange, NumberSequence and ColorSequence as in values.md; Rect `[minX, minY, maxX, maxY]`; BrickColor by name; Font `{ "family", "weight", "style" }`.
- Positions are the local ones: `WorldPosition` and `WorldCFrame` are refused.
- **CFrame** `{ "position": [x, y, z], "orientation": [x, y, z] }`, in degrees.
- **A reference to another instance** in `props` (`Attachment0`, `Adornee`, `Part0`, `PrimaryPart`) is the path of a node of this file from the root's name: `"Campfire.Base.Top"`. An instance row of an effect node (`EndPoint`, `ForceTarget`, an animator's `Target`) takes the full path in the place, `"Workspace.Campfire.Base.Top"`, and may name a node this same save makes.
- **A texture, mesh or sound** is its address: `"rbxassetid://123"`, or `""` for none; or a Lab output or library row (file-textures.md).
- **A MeshPart** needs `MeshId`; its `Size` defaults to the mesh's own.
- `attributes`: strings, numbers and booleans as they are, anything else named by its type, `{ "Vector3": [0, 1, 0] }`.

## Saving

Studio applies a file within half a second. Read the server's output, or the end of `.forge-sync.log`, after each save:

```text
12:04:31 ok Campfire.fx.json: made 4, changed 1, removed 0, unlisted 0
```

Below it come problems with their paths, textures that show nothing (`stale`) or are not ready yet (`waiting`), a pinned tree's gate, open lint findings, and `next`, the step that is due with its exact call (plan.md). A save is all or nothing, one undo step: one problem writes nothing. Only the checks in plan.md may hold back part of a save, and they name it.

**What the file says is everything.** A value you leave out goes back to a fresh instance's, and a node you delete is removed. When the user changes the synced tree in Studio, the change is written into your file, so read the file again before a large edit. `conflict` means both changed: your file wins at its next save, or pull to take Studio's.

## Pull

`effect_sync` with `pull` (an instance's path), and `file` to choose the name, writes that tree as a file and takes it over: from then on, deleting a node from the file removes its instance. Pull before you edit an effect the user has worked on. To add a layer to someone's effect, a kept root or `effect_add` leaves the rest theirs. Without `file` it refuses `exists` when the default name is taken.

A `note` in a pulled file says what it could not hold, such as a texture made in this session.

## Code files

`.luau` files under `effects/` in the project folder are custom effect modules, answered with their load verdict (sdk.md first). `effects/rocks.luau` or `effects/rocks/init.luau` is the effect `rocks`; `effects/rocks/orbit.luau` is its helper `orbit`, required as `require(script.orbit)`. Files elsewhere are never synced. `pull_code` with an effect's id writes its module and helpers out.

## Permissions

`local_sync` to start. Each effect file needs `effects`, `place` too when it makes or changes a plain node, and a `.luau` file `effect_code`. A missing one refuses the file, naming it: ask, then save again. The user can stop a sync in the plugin at any time, which takes `local_sync` back.

## Looking at it

`effect_preview` with the root as its target plays everything as one emit (preview.md).
