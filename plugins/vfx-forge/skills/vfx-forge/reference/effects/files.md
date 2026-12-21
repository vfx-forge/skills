# Effect files

An effect can live as a file on your disk: `<anything>.fx.json` describes one tree of instances (effects, and the parts, attachments, beams, lights, meshes and anything else that holds them), and Studio builds that tree from it. A custom effect's code can live there too, as `.luau` files under the project's `effects/` folder. A small server runs in your project folder and serves its files on localhost; the plugin in Studio watches it, applies each file you save, and sends the verdict back for the server to print. You change the files with your own edit tools, and no file's text passes through a tool call, so a change costs only the lines you edit.

## Starting

1. Fetch a reference server into the project folder, the one for a runtime the machine has. Each is one file with nothing to install:
   - Node 18 or later: `curl -fsSL https://mcp.zili.dev/sync/server.mjs -o forge-sync.mjs`, run as `node forge-sync.mjs`.
   - Python 3.8 or later: `curl -fsSL https://mcp.zili.dev/sync/server.py -o forge-sync.py`, run as `python3 forge-sync.py` (`python` or `py` on Windows).
   - Windows PowerShell 5.1 or PowerShell 7: `powershell -NoProfile -Command "Invoke-WebRequest -UseBasicParsing https://mcp.zili.dev/sync/server.ps1 -OutFile forge-sync.ps1"`, run as `powershell -NoProfile -ExecutionPolicy Bypass -File forge-sync.ps1`.
2. Run it in the background in the project folder. It prints one line: `forge-sync serving <folder> on localhost:34880; call effect_sync with port 34880 and secret <secret>`. `--port N` picks another port (`--root DIR` another folder); the secret is new each run.
3. Get the `local_sync` permission: call `studio_request_permission` with `["local_sync"]` and wait while the user answers the prompt in Studio. `effect_sync` never asks for it: started without it, it refuses `permission_required` and does nothing.
4. Call `effect_sync` with that `port` and `secret`. Studio then syncs every file in the folder, and each file again whenever it changes.

`effect_sync` with nothing answers the sync's state; `stop: true` stops it. Calling it with another port and secret moves the sync to that server. `no_server` means no forge-sync server holding that secret answered on that port: start one, and give the port and secret it printed.

The same server also serves the web Lab's node files under `lab/` in the folder: call `lab_sync` with the same port and secret (vfx-forge skill, reference/shaders/overview.md, Files on disk). Studio never sees `lab/`. The Lab reads and writes node files only under `lab/`; besides those it reads only PNG and JPEG pictures, in any subfolder of the folder, for `lab_image_import`. Keep backups of node files in `lab/.backups/`, which neither syncs.

## The file

JSON, with `//` and `/* */` comments and trailing commas allowed. One file is one tree. A complete small one:

```jsonc
{
  "vfxforge": 1,                 // the format's version
  "parent": "Workspace",         // where the root goes, an instance path
  "name": "Campfire",
  "class": "Folder",
  "children": [
    {
      "name": "Base",
      "class": "Part",
      "props": { "CFrame": { "position": [0, 0.5, 0] }, "Size": [2, 1, 2], "Anchored": true, "CanCollide": false, "Transparency": 1 },
      "attributes": { "Heat": 0.8 },
      "children": [
        {
          "name": "Flames",
          "effect": "particle",
          "values": { "Rate": 30, "Lifetime": [0.6, 1], "LightEmission": 1, "Texture": "rbxassetid://123456" }
        },
        { "name": "Glow", "class": "PointLight", "props": { "Color": "#ff8a2a", "Range": 12, "Brightness": 2 } },
        { "name": "Low", "class": "Attachment" },
        {
          "name": "Top",
          "class": "Attachment",
          "props": { "Position": [0, 1.5, 0] },
          "children": [{ "name": "Embers", "effect": "particle" }]
        }
      ]
    },
    {
      "name": "Heat",
      "class": "Beam",
      "props": { "Attachment0": "Campfire.Base.Low", "Attachment1": "Campfire.Base.Top", "Width0": 1.5, "TextureContent": "rbxassetid://654321" }
    },
    { "name": "Logs", "class": "MeshPart", "props": { "MeshId": "rbxassetid://789", "Size": [2, 0.6, 2], "Anchored": true } },
    // a MeshPart the user made under Campfire: never written, its children synced
    { "name": "Torch", "class": "MeshPart", "keep": true, "children": [{ "name": "Smoke", "effect": "particle" }] }
  ]
}
```

The root has `vfxforge: 1` and `parent`, an instance path as the effect tools spell them, beside its node fields. Every node has `name` (required, not empty) and may have `children`, a list of nodes, and `note`, a string the sync ignores. A node is one of three kinds:

- **Effect node**: `effect` is an effect id from `effect_read` (built-in or custom). `values` and `modifiers` are exactly `effect_set`'s (reference/effects/values.md), a null resetting a name. It is made as `effect_add` makes it.
- **Plain node**: any `class` Studio can make, with `props` by property name: any property a plugin can write, by the name Studio shows. Studio checks each against its own class data, so a misspelled, hidden, read only or deprecated property is a problem naming why, as is `Name` or `Parent` (a node's name and place are its own fields), `Archivable` (a file never keeps an instance out of the saved place), a property that follows the world (`WorldPosition`, `WorldCFrame`: write `CFrame` or `Position`), and a type the format cannot spell (PhysicalProperties, Faces, Axes). A class needing more than code with the `place` permission may do (a ClickDetector) is refused naming what it takes.
- **Kept node**: any `class` with `"keep": true` and no `props`. It is never made, written or removed; it must already be there, and its children are synced. This is how a file reaches effects on a model it does not own (two files may keep the same model, each adding its own effects, and neither touches the other's), and the only way to reach a script (code syncs as `.luau` files, below), a union (its shape is solid modeling) or a SurfaceAppearance (its maps are read only).

How a plain node's values are spelled, by type:

- A number, a boolean or a string as itself; an enum item by its name (`"Neon"`); a Color3 `"#rrggbb"`; a Vector2 `[x, y]` and a Vector3 `[x, y, z]`; a UDim `[scale, offset]` and a UDim2 `[[sx, ox], [sy, oy]]`; a NumberRange as a number or `[min, max]`; a NumberSequence and a ColorSequence as `effect_set` spells them; a Rect `[minX, minY, maxX, maxY]`; a BrickColor by its name (`"Bright red"`); a Font `{ "family": "rbxasset://fonts/families/GothamSSm.json", "weight": "Bold", "style": "Italic" }` (weight and style may be left out).
- A CFrame `{ "position": [x, y, z], "orientation": [x, y, z] }`, the orientation in degrees as Studio's Properties shows it (left out, it is no turn). Write `CFrame`, or `Position` and `Orientation`: a pull writes `CFrame`.
- A reference to another instance (a Beam's `Attachment0` and `Attachment1`, a Highlight's `Adornee`, a Weld's `Part0` and `Part1`, an ObjectValue's `Value`, a Model's `PrimaryPart`) is the path of a node in the same file, from the root's name: `"Campfire.Base.Top"`, `"Campfire.Base.Low#2"` for the second sibling of that name. It must name a node of the file, a kept node included; one that names anything else is a problem.
- A texture, mesh, sound or image is its address as a string: `"rbxassetid://123"`, `"rbxasset://textures/particles/sparkles_main.dds"`, `"rbxtemp://12"`, or `""` for none. Both spellings Studio has work (`Texture` and `TextureContent`); a pull writes the Content one. A texture or a mesh may instead name a Lab output or a library row (Textures are addresses).
- A **MeshPart** needs `MeshId`, its mesh's address or a Lab output; `RenderFidelity` and `CollisionFidelity` may sit beside it. Studio makes the part from the mesh (it fetches it, so a bad id is a problem naming it), and changing `MeshId` swaps the mesh on the same part. Its `Size` defaults to the mesh's own.
- A value Studio keeps otherwise than written (a Part's `Size` of 0 is kept as 0.001) is synced and named in the answer's notice; one Studio refuses is a problem.

`attributes` go on a plain node (an effect node's attributes are its `values`): a string, number or boolean as itself, anything else as an object of one key naming its type, `{ "Vector3": [0, 1, 0] }`, `{ "Color3": "#ff8000" }`, `{ "EnumItem": "Material.Neon" }`, each spelled as above (Color3, Vector2, Vector3, CFrame, UDim, UDim2, Rect, NumberRange, NumberSequence, ColorSequence, BrickColor, Font, EnumItem). Names starting with `VFXForge` or `RBX` are refused; the plugin keeps those.

A node has exactly one of `effect` and `class`; `props` and `attributes` go only on a class node and `values` and `modifiers` only on an effect node. `"adopt": true` (not on a kept node) is explained below, `reference` under Reference, `waive` under Waivers, and `note` is a string Studio ignores. Any other key is refused. A file holds at most 2000 nodes, 32 levels deep, and at most 800000 bytes, in UTF-8, counting each file it imports again for each import.

## Parts: a file imported by others

A node `{ "import": "parts/ring.fx.json" }` builds another file's tree in its place, anywhere a node can go, the root included. The path is from the project folder, as the server names files, with `/` between names and never `.` or `..`, so it reads the same wherever the importing file sits. An import takes only:

- `name`: the name its root takes there; left out, the imported root's own.
- `at`: where its root sits, a CFrame spelled as above and written as the root's `CFrame`. Only a root that has one takes it (a Part, an Attachment): give a part you place more than once an Attachment or a Part root. A Folder, Model or effect root sits where its parent puts it.
- `note`.

Nothing else: a variant of a part is a file of its own. A part is shared. Change `ring.fx.json` and every effect importing it, directly or through another part, rebuilds, each as its own sync and undo step with its own line from the server, so one importer refused (hand-made work in its way) holds back none of the others.

A file without `parent` is a part: Studio reads and checks it, and builds it only where a file imports it (`ok parts/ring.fx.json: a part, imported by 2`). A part with a `parent` is built there on its own as well.

```jsonc
// parts/ring.fx.json: a part, no parent
{
  "vfxforge": 1,
  "name": "Ring",
  "class": "Attachment",
  "children": [
    { "name": "Glow", "effect": "particle", "values": { "Rate": 20 } },
    { "import": "parts/spark.fx.json" }
  ]
}

// fx/fire.fx.json
{
  "vfxforge": 1,
  "parent": "Workspace",
  "name": "Fire",
  "class": "Part",
  "props": { "Anchored": true, "Transparency": 1 },
  "children": [
    { "import": "parts/ring.fx.json" },
    { "import": "parts/ring.fx.json", "name": "Ring2", "at": { "position": [6, 0, 0] } }
  ]
}
```

- A reference inside a part names a node of that part, spelled from the part's own root name (`"Ring.Glow"`) wherever and under whatever name it is imported. The importing file may name nodes inside what its imports build (`"Fire.Ring2.Glow"`).
- The same file imported twice under one parent needs its own `name` each time. An import cycle is refused naming the chain. The 2000 node and 32 level caps count the tree with every import built. A problem inside a part ends with `(in parts/ring.fx.json)`. A part's root is never kept and never an import itself.
- A part the project does not hold refuses each file importing it; once it is there, they rebuild.
- A part with a `parent` never builds its own tree where another file imports it: a sync of it that reaches that import's root is refused. Give its root another name or parent.
- In Studio an import's root carries the attribute `VFXForgeImport`, the file it was built from.
- A hand edit in Studio inside an imported tree is written back to the part's file, its root named and placed as the part has it, and every other file importing the part rebuilds: the log says `wrote parts/ring.fx.json: Studio's change, rebuilding 2 that import it` and names them. Renaming or moving an import's root is the importing file's `name` and `at`, written back there. When two copies of one part are changed within two seconds of each other, the one changed last is written and the other copy is rebuilt from it, so the earlier change is lost. If the later change comes to nothing (a preview switching a copy off and on again), the earlier one is written.
- A pull writes an import as an import, never what it built: `name` only where it differs from the part's root's, `at` only where the root sits elsewhere than the part places it.

## Reference

A file can name what the effect should look like: a folder of frames from a reference video or image, in the project. Once its tree is synced, every `effect_preview` of it shows the reference at the same moment beside the build, and once its elements are decided, each element's crop beside the build's with the Lab tab's numbers for it (reference/effects/overview.md, Previews). The block goes on the file's root:

```jsonc
{
  "vfxforge": 1,
  "parent": "Workspace",
  "name": "BlackHole",
  "class": "Folder",
  "reference": {
    "frames": "refs/blackhole",   // a folder in the project
    "fps": 30,                    // the rate its numbered frames were cut at
    "start": 0.4,                 // the clip time that is effect time 0
    "camera": { "target": [0, 30, 0], "distance": 26, "pitch": 2, "fov": 40 },
    "plate": "plate.png",         // an image in the folder without the effect
    "elements": [
      { "id": "infall", "proposed": ["a91c07e3.p4"], "nodes": ["BlackHole.Streaks"] },
      { "id": "halo", "name": "photon ring", "proposed": ["a91c07e3.p7", "a91c07e3.p8"],
        "nodes": ["BlackHole.Halo", "BlackHole.HaloGlow"] },
      { "id": "disk_outer", "proposed": ["a91c07e3.p2"],
        "rect": [ { "at": 2.08, "rect": [0.30, 0.40, 0.40, 0.22] },
                  { "at": 2.5, "rect": [0.08, 0.30, 0.84, 0.45] } ],
        "nodes": ["BlackHole.Disk"] },
      { "id": "lens", "from": 2.08, "to": 5.6, "rect": [0.40, 0.33, 0.20, 0.30] }
    ],
    "dropped": { "a91c07e3.p12": "the video player's play button, not the effect" }
  },
  "children": [ ... ]
}
```

- `frames`: a folder of the project, its path from the project folder with `/` between names. The images directly in it (not its subfolders) are the frames: `.png`, `.jpg` or `.jpeg`, numbered as ffmpeg writes them (`0001.png`, `0002.png`, ...). A frame's number is the run of digits at the end of its name before the extension, so `frame_0073.png` is frame 73 as well. A name of one to three digits alone (`4.jpg`, `012.png`) is refused, since such a name could be a time in whole seconds and land at the wrong time: number with four digits (`0004.png`), as `%04d` writes them, or put a name before the number. Every image in the folder but the `plate` is one numbered run: the same name before each number (case ignored) and no number twice. Frame n is at clip time (n - 1) / `fps`, so the first frame ffmpeg writes is clip time 0, and its effect time is its clip time less `start`; frames before `start` or more than 60 s after it are left out of a preview. One folder serves the still moments and the change maps (`effect_preview`'s `motion`, reference/effects/overview.md, Previews): a preview lists the whole folder but fetches only the frames it shows. At most 511 images a folder (17 s at 30 fps): the sync server lists 512 at most, so a folder listing 512 is refused `reference_unavailable` as one that may hold more. Each image at most 8000000 bytes, with a path of at most 256 characters, and one the Lab tab cannot decode refuses the reference `reference_unavailable` naming it.
- `fps` (required with `frames`): the rate the frames were cut at, above 0 and at most 240; 30 for ffmpeg's `-vf fps=30`. A moment shows the frame within half a frame of it (1/60 s at 30 fps), so every moment the frames cover finds one where the numbering skips nothing; a change map wants one within 1/12 s of each capture, which any rate of 12 or more gives; element motion is flowed between the reference's own consecutive frames, and under 24 fps its answer notes that the flow follows only pieces that move a few pixels a step. So cut at 30 fps, or the clip's own rate when it is lower; a clip longer than 17 s at 30 is cut to the stretch the effect plays.
- `start` (default 0): the clip time that is effect time 0. Clip time counts from the first frame of the folder, not from the start of the video: cut from where the effect begins and leave `start` at 0, or cut from earlier and set `start` to how far into the cut it begins.
- `camera`: a camera as `studio_screenshot` takes one, either form. Every preview of the tree takes its pictures from it unless the call gives its own `camera`, so set it to see the effect from where the reference was shot. Without it a preview frames the effect as always, and its `camera_matched` is false.
- `plate`: the file name, with no folder, of one `.png`, `.jpg` or `.jpeg` image in the `frames` folder that shows the backdrop without the effect: a frame from before it starts, or the empty background (a path is refused by the sync). It is left out of the numbered run, so name it `plate.png`. Each element's numbers are measured against it, cut to the element's crop; without it the Lab tab estimates the background from the frames (a backdrop that moves, or one the effect covers for long, reads partly as effect). The build's plate is one capture with every target of the preview hidden, so a stage passed as a target counts as effect pixels: leave the `Stage` out of `targets`, since it shows in every picture anyway.
- `elements`: the parts of the reference you build and judge one at a time, at most 64. Each has an `id` (1 to 32 lowercase letters, digits and `_`, unique in the block), an optional `name`, `proposed` (the analysis ids it stands for: one to accept a proposal, several to merge them into one element, one that another element names too to split it), `from` and `to` (effect seconds), `rect` and `nodes`. `rect` is `[x, y, width, height]` in fractions of the frame from its top left, or keyed over time: at least two `{ "at", "rect" }` in order of `at`, linear between keys and held outside them. Left out, `rect` is the box around its proposals' crops at each time, and `from` and `to` the union of their spans. An element naming no proposal needs `from`, `to` and `rect`, and each element of a split needs its own `rect`. `nodes` are paths of nodes of this file, imported parts included, spelled as references are, from the root's name: a node and everything under it builds the element, and is what its cells show alone. With no `nodes` the element is not built yet and reads absent. A sync fails the file on a path that names no node.
- `dropped`: an analysis id (a proposal, `a91c07e3.p12`, or an uncovered region, `a91c07e3.u3`) and why it is no element, 8 to 200 bytes.
- `camera` is required once the block has `elements`. A `rect` at the root, or a `reference` on any node but a root, is refused naming `elements`: a crop is an element of the root's block.
- Until every decision is made a pinned preview answers no numbers, only `gate: { open: false, left: [{ id?, why }] }`, `why` one of (`effect_reference`, `effect_lint` and the file's sync line answer the same gate):
  - `needs_lab`: no web Lab tab is connected, or the tab refused the analysis's run (it may not reach the sync server, or went silent), which holds for 30 s or until a tab connects; the analysis and the numbers run there. A preview whose tab cannot measure its cells (`lab: { connected: false, why }`) answers its pictures with this reason too.
  - `analyzing`: the analysis of the current frames is still running.
  - `no_camera`: the block has `elements` and no `camera`.
  - `undecided`: a proposal no element's `proposed` and no `dropped` names.
  - `uncovered`: an uncovered region no element covers or names and no `dropped` names.
  - `no_crop`: an element naming no proposal lacks `from`, `to` or `rect`, or a split element lacks its own `rect`.
  - `stale`: an element or drop names an id not in the current analysis: one of another analysis (the frames, `fps`, `start` or the plate changed), or one this analysis does not hold. Recheck it against the list `effect_reference` answers.
  - `no_elements`: no element has a crop yet.
- An imported part inherits its importer's frames. A part whose own root names `frames` is compared against its own: a preview whose first target or `solo` part is in it uses the part's block, its `camera`, its frames and its own `elements`, whose `nodes` are spelled from the part's root name. This holds inside a pinned tree only: the file importing the part needs a `reference` block of its own, or no preview looks for one.

Get frames with your own tools, and look at them as you cut them: they are what the effect is judged against. A video is cut with `ffmpeg` (fetch a link first with `yt-dlp -o clip.mp4 <url>`) into numbered frames at one rate, over the stretch the effect plays:

```sh
mkdir -p refs/<name>
ffmpeg -ss <from> -t <seconds> -i clip.mp4 -vf fps=30 refs/<name>/%04d.png
```

`<from>` is where in the video the cut begins and `<seconds>` how long it runs. For the block above, `-ss 2.0 -t 4` cuts about 120 frames from 2.0 s into the video, `0001.png` at clip time 0; the effect begins 0.4 s into the cut, so `start` is 0.4. Give the block the rate you cut at (`fps` 30 here). The plate is one more frame, cut from before the effect:

```sh
ffmpeg -ss <before> -i clip.mp4 -frames:v 1 refs/<name>/plate.png
```

Stills that are not from one video (screenshots, concept art) are numbered by the moment each stands for at the block's `fps`: at `fps` 10, a picture of the moment 1.5 s in is `0016.png`. A run may skip numbers.

If `ffmpeg` is missing, ask the user to install it.

**The pin.** A sync of a file whose root has a `reference` block sets the attribute `VFXForgeReference` on the tree's root in Studio (the file's path and a hash of the block), and clears it when the block leaves the file. A preview of any target in that tree (the root or anything inside it), or of one holding it (its parent folder, `Workspace`), always comes with the reference; no option leaves it out. The frames are listed and read from the sync server at each preview, so a frame changed on disk shows at the next one. Only the frames a preview shows are fetched and decoded. When they cannot be read the preview is refused `reference_unavailable`, saying what is missing: no sync running (Studio was restarted, or the sync stopped: start it, since only a sync of the file without its `reference` block lifts the pin), the pinning file not among the synced ones (sync the project that holds it, or pull the tree to that path, which writes it without a block), the folder missing, holding no numbered frame, or not one numbered run (an image that is neither a numbered frame nor the `plate`, two names before the numbers, a number twice, or a name that reads as a time, like `2.40.png` or `4.jpg`: delete those images and cut the folder again with the ffmpeg line the refusal gives), a frame too large or one that does not decode, the `plate` not in the folder, a listing entry that is not `{ path, hash, size }`, or a server too old to serve images (one from before these routes answers them with a bare 404: stop it and start the one vfx-forge skill, reference/effects/files.md gives). The pin goes when a sync applies the file without its block; a running sync whose copy of the file holds no block already leaves the tree unpinned. Targets in two pinned trees in one preview, or one holding two, are refused `bad_request`: preview one at a time.

## Waivers

`waive` on any node, an import included, dismisses that node's findings of one `effect_lint` check with your reason: `"waive": { "even_lifetime": "a strobe: every flash lives one frame" }`, the reason 8 to 200 bytes. The checks: `even_lifetime`, `no_fade`, `highlight_fill`, `streak_across`, `squash_long`, `unnamed_texture`, `distortion_in_attachment`, `glass_over_layers`, `ground_cut`. A waived finding moves to `waived` with its reason and never vanishes, and a waiver whose check no longer fires on its node is listed in `stale_waivers`, so take it out. `unpreviewed_change` cannot be waived: preview the element. An import's waivers apply to the root of the tree it builds, over those of the part's own root. A pull keeps every node's `waive` from the file it replaces, matched by the path of names from the root.

## Textures are addresses

A file never holds a texture's pixels, only its address, and Studio never rebuilds a texture from a file. An uploaded texture is `rbxassetid://<id>`. A library texture that is not uploaded yet goes on as `rbxtemp://<n>`, which shows only in the Studio session that imported it: after Studio restarts it shows nothing, and a later session may hand the same number to another picture. A sync still applies such a file, and its answer lists each node whose `rbxtemp://` address shows nothing in this session as `stale <path> <address>`, first among the lines. When you see one, remake the texture (a lab export, or a file through `library_import`), and write the address it gets; upload it (`library_upload`) to keep it for good.

Instead of an address, a texture or a mesh may name where it comes from:

- **A Lab output**: `{ "lab": "9ac9728c", "output": "s5" }`, the Lab project's id and the output's id (a layer project's tab key, `s5`; a graph project's output id; a graph output's name serves only when it is unique in the project and spelled as an id). Both are 1 to 64 letters, digits, `_` and `-`. An image field may add `type` (`Sprite`, `Frames` or `Image`) and `size` (256, 512, 1024 or 2048 pixels a side); left out, they are the project's own export settings. A mesh field takes a mesh tab's output and no `type` or `size`. `asset` (`"rbxassetid://118204763355102"`), when given, is what the sync wears, while `lab` and `output` stay to say where it came from and to make it again: write it to hold one upload while the project moves on.
- **A library row**: `{ "library": "<row id>" }`, applied as `library_apply` applies it, the node's own values winning over the row's playback fields.

Either goes on a ParticleEmitter's, Beam's, Trail's or Decal's `Texture`, a MeshPart's or SpecialMesh's `MeshId` (so a MeshPart may be made from a Lab mesh), and an effect node's texture values. Any other key in the object, or `lab` beside `library`, is a problem. What a sync wears for a Lab output: `asset` when given; else the output's uploaded asset, while that upload was made from the project as it is now; else the Lab tab's own rendering of it, a session look that shows in Studio and in previews without an export. A Lab edit after an upload wears the session look again until the edit is exported and uploaded. A field the runtime reads by asset id (a frame flipbook's frames, a custom effect's texture attribute) keeps what it wore until there is an upload or an `asset`. Only an emitter's `Texture` plays a sprite sheet: on a Beam's, Trail's or Decal's `Texture` or an effect node's texture value, a Lab output with no `type` is worn as an Image, its first frame, and only an Image export of it counts as its upload. A pull writes the Lab or library value back, `asset` included, never the address or session look it was worn as.

A lab tab tried on with `effect_set`'s `lab_texture` is a session look with no address at all. A pull writes the address that sheet replaced, with a `note` on the node: to keep the look in the file, name the output there instead (`{ "lab": "<project>", "output": "<tab>" }`), and the next sync wears it.

## What a sync does

A sync is all or nothing, one undo step ("Sync <root name>"). Every value, modifier and prop is checked first; one problem anywhere writes nothing, and every problem comes back with its instance path, or a line and column for a JSON mistake.

- **Matched by name.** Each node is matched to the child of its parent with that `Name`, in order among siblings of one name (as `Name#2` paths count them), and must be the same kind: the same effect id, or the same ClassName. A mismatch on an instance the file made is replaced; on any other instance it is a problem.
- **Declared means everything.** An effect instance ends as a fresh instance of its id with the file's values over it: a value the file leaves out goes back to a fresh instance's, and a modifier it leaves out is dropped. A plain node's props the file leaves out go back to a new instance's, and attributes it leaves out are cleared. Deleting a line from the file undoes it in Studio, and a pull then a save changes nothing. What a file cannot spell is left as it is unless the file names it: a reference to an instance outside the file, a texture made in this session, a property of a type the format has no spelling for, and what follows the world (a Model's pivot, a part's velocity).
- **Hand-made work is never rewritten by accident.** A node that matches an instance no file made takes it over (adopts it) only when the sync would change nothing on it. If it would change some of its names, the file is refused, saying how many: pull that instance first so your file starts from what it holds, or set `"adopt": true` on its node to take it over with every name the file leaves out reset. The same holds inside an effect no file made or another file made, and for every node of a file whose `parent` is inside one: a node the sync would write there refuses the file, naming it. `"adopt": true` covers the node it is on and everything under it. A removal that would take hand-made instances with it is refused too.
- **Removed and unlisted.** Every instance a file made or adopted carries the attributes `VFXForgeFile` and `VFXForgeOwner`, the path of the file that made it. An instance under the root that this file made and no longer declares is taken out of the place (an undo puts it back) and listed as removed. An unmarked one (made by hand, or by another tool) is left alone and listed as unlisted, except inside an effect instance, where unmarked children are the effect's own.
- **Each file keeps to its own.** A sync removes only what its own file made. An instance another file of the project made is never matched by an effect or plain node (the file is refused, naming the owner; a kept node may reach it), never removed, and listed as unlisted; a removal that would take one with it is refused. An instance whose `VFXForgeOwner` names no file the project holds (renamed or deleted) or no file at all (synced before owners were recorded) is taken by whichever file's node matches it, so a renamed file finds its tree again. No sync removes one: left undeclared, it stays, listed as unlisted, and the line names it (`left <paths>`) so you can delete it in Studio if it should go; a removal that would take one with it is refused. A file's write back never writes one into that file.
- **Renamed or moved roots.** Renaming the root, changing `parent` or removing it (making the file a part) takes the tree the file built before out of the place in the same step, listed as removed. This holds for trees built since the sync started; one from an earlier sync stays, so delete it in Studio.
- **Deleting a file changes nothing in Studio,** and no other file's sync removes the tree it built. Remove the tree there yourself if it should go.
- New instances land where the file puts them, never moved in front of the camera.
- **Lab and library values are worn as the walk reaches them** (see Textures are addresses for the forms). A Lab output resolves in this order: its `asset` when given; else the Lab tab is asked for the output as it is now (once per project and output a sync), and the newest export row of the library made from exactly that is worn, uploaded, by its asset id; else the tab's session look: an image tab's frames rendered as a sheet (at most 128 new frames a sync, the sheets kept for the session, up to 32), a mesh tab folded at its first frame. A library row is applied as `library_apply` applies it: an uploaded row by its asset ids, a texture or sheet imported from files and not uploaded by its `rbxtemp://` ids, a lab export not uploaded yet as its picture in memory. On an emitter a sheet goes on with its grid and its playback (mode, frame rate, start random, a OneShot's Lifetime, a Loop sheet's Lifetime raised to one pass) and the row's LightEmission and Brightness; the node's own props or values win over that playback, never over the picture or its grid, and a file that gives another `FlipbookMode` takes no OneShot Lifetime. A mesh row puts on its mesh alone: not its texture, not its DoubleSided, and the part keeps the file's Size (the mesh's own when the file leaves Size out). An effect node's texture value that the effect reads by asset id takes only an uploaded or imported texture row. A lab export not uploaded yet stays a session look after its upload lands, and a save before the next sync drops it; the next sync puts the uploaded asset on. A pull never writes what a wear put on beside its field (a row's playback, a sheet's grid) unless your file names it, so the next row you name plays its own. A worn value is a write like any other: a plain node needs `place`, and hand-made work refuses it without `adopt`. A look already worn is no write, so an unchanged file syncs `changed 0` and renders nothing.
- **A value not worn yet waits, and never fails the file.** The node keeps the picture it wore, while its grid and anything else the file leaves out go as the file says until the value is worn, and the line says so once, as `waiting <path>: lab <project> <output> (<why>)` or `waiting <path>: library <row> (<why>)`, never also as `unnamed_texture` on that path. `needs_lab`: no web Lab tab answers; open one on this account. `later`: past this sync's 128 new frames; the next sync renders more. `upload`: the field takes only an asset id (a Trail, which draws no session look, a frame flipbook, a custom effect's texture attribute), so export the output and upload it, or give `asset`. `loading`: the library has not loaded yet; the first sync after Studio starts waits up to 20 s for it first. `unknown_project`, `unknown_output`: the Lab does not hold that project or output. `unrenderable`: the graph output's tab will not render (its wires loop, and the Lab's canvas says where), or it is too big to render from Studio ("This graph project is too big to render from Studio. Open it in the web Lab to edit and export it.": past 64 renders or 64 render steps, see reference/lab-nodes/graph.md, Render caps); fix the tab, or download the output from the Lab and give it as an `asset`. `unreadable`: the project's saved file does not read in that Lab tab (damaged, or saved by a newer Lab: reload the tab). `unloaded_node`, `no_mesh`: a mesh tab whose node this Studio has not loaded, or whose shape makes no mesh. `failed`: something broke while it was worked out; the plugin's output says what. Sync again once the cause is gone.
- **What fails the file:** a Lab output of the other half (`<path>: lab <project> <output> is a mesh output, and Texture takes an image`), a Lab output naming `type` `Sprite` or `Frames` on a field that plays no sheet (`<path>: lab <project> <output> is a Sprite, and Beam.Texture takes one picture: give it type "Image" or leave type out`), and a library row this load cannot apply, `<path>: library <row> cannot be applied (<code>): <what to do>`: `not_uploaded` (`export it again or upload it`) for a row with nothing to put on yet or a lab export this Studio no longer holds; `not_found` for an id the library does not hold, which a lab export not uploaded becomes once Studio restarts (export it again and name the new row, from `library_list`); `not_applicable` for a row the field does not take (an emitter's Texture takes a texture or a sprite sheet; a Beam's, Trail's or Decal's, or an effect node's texture value read by asset id, a texture; `MeshId` a mesh; a frame flipbook plays through attributes the file names itself).
- **A rebuilt file wears the same look again.** Delete the tree in Studio, or make it from a fresh file, and the sync puts the same sheet, upload or row back on, a kept sheet without rendering again. The look is the file's: nothing extra has to be applied after a sync.

## What a save does

The server notices a change within half a second and Studio applies the file. The server then prints one line per file with the time, `ok` or `refused` and what happened, for example `12:04:31 ok Campfire.fx.json: made 4, changed 1, removed 0, unlisted 0` (`, stale 1` when a temporary address shows nothing), with problems, stale addresses, a pinned tree's gate, the tree's open `effect_lint` findings (`lint: 3 open: streak_across x2, ground_cut`, waived ones left out, `unpreviewed_change` last) and removed or unlisted paths indented below it, and appends the same lines to `.forge-sync.log` in the project folder. Read the server's output, or the end of `.forge-sync.log`, after each save. A file whose root has a `reference` block also gets its gate (Reference): `gate: open`, or `gate: closed (needs_lab, undecided x3, not in the current analysis)`, each reason once in the gate's order with a count past one, `analyzing 12/48` (frames read of frames) while the Lab tab analyzes, and `stale` written as `not in the current analysis`; `gate: closed, the reference does not read: <why>` when its frames cannot be listed. The line never waits on an analysis: save again or call `effect_reference` to see it move. A file over 800000 bytes or not UTF-8 is refused there.

**Hand edits flow back.** When the user changes a synced tree or a synced module in Studio, Studio writes the change into its file through the server, so the file stays the truth. Only the file's own instances are written: a kept node stays a kept node, and another file's instances, a deleted or renamed file's, or hand-made ones under a kept node, stay out of it. If the file also changed on disk in the meantime, nothing is written and the log says `conflict`: your file wins at its next save, or pull to take Studio's.

## Code files

A `.luau` file is a custom effect's code, written as `effect_code_write` writes it, and answered with its load verdict (`state`, and `problems` at line and column). Code lives only under the `effects/` folder of the project folder; a `.luau` file anywhere else is never synced, so a server started at the top of a game's repository leaves the game's own modules alone. Its path under `effects/` names the module, in Rojo's layout:

- The first name is the effect's id: `effects/rocks.luau` or `effects/rocks/init.luau` is the custom effect `rocks`, made when there is none, its source replaced when there is. Name it after the id its source declares.
- Each later name is a helper inside the module before it, at any depth: `effects/rocks/orbit.luau` or `effects/rocks/orbit/init.luau` is the helper `orbit` inside `rocks`, required as `require(script.orbit)`, and `effects/rocks/orbit/curl.luau` is the helper `curl` inside `orbit`.
- A module with helpers is a folder holding its own code as `init.luau`. A folder is never made as a Folder instance.

```text
project/
  Campfire.fx.json
  effects/
    rocks/
      init.luau          the custom effect rocks
      shard.luau         helper rocks.shard
      orbit/
        init.luau        helper rocks.orbit
        curl.luau        helper rocks.orbit.curl
```

`.fx.json` files may sit anywhere in the project folder, `effects/` included. Studio syncs a module before its helpers and all code before effect files, whatever order the files change in. Read reference/effects/sdk.md before writing one.

## Pull

- `effect_sync` with `pull` (an instance path) and optionally `file` (a path in the project folder, `/` between names; default `<name>.fx.json`): Studio writes the tree under that instance as a file, through the server. Effect nodes carry only the values and modifiers that differ from a fresh instance, plain nodes only the props that differ from a new instance (a CFrame, not the Position it implies) and their attributes, and kept nodes stand for any other instance on the way to those or named by a reference. A `note` on a node says what the file cannot hold: a lab sheet (see Textures are addresses), a texture made in this session, a reference to an instance outside the file, a value the format cannot spell, or a temporary address that shows nothing now. Keys come in one order, the names sorted, two spaces a level, so a pull diffs well against your file.
- `effect_sync` with `pull_code` (a custom effect's id or path, or a helper's path) and optionally `file`: Studio writes the module and its helpers as `.luau` files in the layout above, under `effects/`.

A pull also takes over what it writes: it marks the pulled instances as the file's, so your edits to the file apply without an adopt, and from then on a node you delete from the file removes its instance in Studio. If marking them is refused (it needs `effects`, and `place` for a plain instance), the pull still writes the file and answers a `notice` saying so. A pull writes only what its file made, and what no file made where the file reaches it through its own; another file's instances and what sits under a kept node are written as kept nodes, only on the way to the file's own. A pull of an instance another file built is refused `other_file`, naming that file: pull its root with `file` set to that file. Pull the root of a tree whose file was deleted or renamed (or one synced before owners were recorded) to take it into a file; inside a tree the file already owns, such instances stay out of it. A pull to a file that last built another tree leaves that tree in Studio and says so in its `notice`, unless one of the two trees holds the other. A pull waits for a sync in progress to finish, and a sync waits for a pull. While Studio runs the place (Run, F8), `pull` and `pull_code` answer `busy`, since a pull then would write what the Run changed: pull again after the Run. A pull without `file` refuses `exists` when its default file is already there; name the file to overwrite it. `pull_code` always writes over its files, since a module's path is its name. Pull before you edit an effect the user may have worked on in Studio.

## Permissions

Starting a sync needs `local_sync`, and starting never asks for it: without it `effect_sync` with a port and secret is refused `permission_required`. Call `studio_request_permission` with `["local_sync"]`, wait for the user's answer, then start again. A grant lasts until Studio closes or the user stops the sync in Studio, which takes it back: ask again before the next start. Every effect file then needs `effects`; one that makes, writes or removes a plain node also needs `place`, since a Part belongs to the place, not to an effect. A `.luau` file needs `effect_code`. A missing one refuses the file `permission_required` naming it, before anything is written: ask with `studio_request_permission`, then save again. `permission_blocked` means the user turned that permission off: tell them, do not ask.

Starting a sync, or a `pull` or `pull_code`, while Studio runs the place (Run, F8) answers `busy`: call it again after the Run. A sync already running pauses during a Run: nothing is applied or written back, and when the Run stops every file is applied again, so the files win over whatever the Run changed.

A sync belongs to the agent that started it: another agent's `stop`, `pull` or `pull_code` is refused `other_agent`, its status only says that a sync is running, and once it stops only its own agent hears where it ran and why it stopped. Starting one replaces any running sync. The user sees the running sync in the plugin, with a Stop, and may end it at any time, which also takes back your `local_sync`; `effect_sync` with no input tells you whether it still runs. Setting Sync Local Files to Ask or Blocked in the plugin's settings stops a sync whose agent no longer holds it at once.

## Your own server

Any program that speaks this protocol (version 1) on localhost works in place of the reference servers, so adapt one or write your own.

- The secret never travels. Every request carries `X-Forge-Nonce`, 32 lowercase hex digits new for each request, and `X-Forge-Signature`, the lowercase hex HMAC-SHA256, keyed by the secret's bytes, of these joined by `\n`: `forge-sync request`, the method, the request target exactly as sent (path and query), the nonce, the run (the `run` hello answered, empty for a request to `/forge/v1/hello` itself), and the lowercase hex SHA-256 of the body's bytes (of no bytes when there is none). A request without both, with a wrong signature (compare in constant time), with a nonce a signed request carried before in this run (keep every one the run took), or without a `Host` of `127.0.0.1:<port>` or `localhost:<port>` is answered 403 with no body. So a request seen once is taken by no server again: not this run, which knows its nonce, and not another, even one given the same secret, which has another run. A POST's signature covers its body, and so does a capture PUT's, so their body is read before the signature is checked: one without a `Content-Length` (chunked included) is 411, and a POST over 8000000 bytes or a PUT to `/forge/v1/capture` over 4000000 is 413, judged by its `Content-Length` before any of the body is read, all with no body; nothing else is looked at before the signature.
- Every answer to a signed request carries `X-Forge-Proof`, the same HMAC of `forge-sync response`, the request's nonce, the status in decimal, and the SHA-256 of the answer's body bytes as sent, joined by `\n`. Studio believes no answer without a proof made with the secret over its own nonce, and once a sync runs, such an answer, a refused or dropped connection, or any failure but a slow answer ends it at once, since another program may have taken the port. A refused request (403, 411, 413) gets no proof, except the 413 `too_large` from `/forge/v1/image`, which answers a signed request and carries it.
- Then a method other than GET and POST (and PUT on `/forge/v1/capture`), or the wrong one for a route, is 405 and an unknown path 404, both with no body. Bodies are UTF-8 JSON; one that is not (a BOM included) is 400 `{ "error": "bad_json" }`. Bind the loopbacks only, 127.0.0.1 and ::1 (where the machine has IPv6) on the one port: Studio refuses a request to a raw IP literal, so the plugin asks for `localhost`, which a machine may resolve to either. On Windows take the port exclusively (`SO_EXCLUSIVEADDRUSE`) where the runtime allows it.
- The synced files are every `.fx.json` under the folder and every `.luau` under its `effects/` folder, skipping folders whose name starts with `.`, `node_modules`, and links (symlinks and junctions; any other Windows reparse point, such as a OneDrive folder, is walked). A file name that is not UTF-8 is skipped.
- `GET /forge/v1/hello`: `{ "forge_sync": 1, "root": "<the folder's name>", "server": "<name>", "run": "<run>", "capture": 1 }`, the run being 32 lowercase hex digits drawn at random each time the server starts. Studio refuses a hello without one `unsupported`. `capture: 1` says the server takes the capture routes below; without it a pinned preview's captures read `captures_unavailable` `old_server` and its cells carry no numbers.
- `GET /forge/v1/changes?cursor=<n>&wait=<s>`: for cursor 0, or a cursor this run did not give, every synced file at once; otherwise held up to `wait` seconds (at most 20; empty or not a number means 15) until a file is made, changed or deleted after cursor. Answers `{ "cursor": <n>, "files": [...] }`, one entry per path in its latest state: `{ "path", "text", "hash" }` (path from the folder with `/`, hash the SHA-1 of the bytes, text without a leading BOM), `{ "path", "deleted": true }`, or `{ "path", "error": "too_large" | "not_utf8" }` (over 800000 bytes, or not UTF-8); `files` is empty when the wait ran out. Cursors start at the server's start time in microseconds and count up, so a cursor from an earlier run is always below this run's. Watch by polling the tree every 300 to 500 ms by size and mtime, and hash a file again whenever its mtime is within 2 s of when it was last read: a same-size edit inside one mtime tick keeps both.
- `GET /forge/v1/images?dir=<folder>`: `{ "files": [{ "path", "hash", "size" }] }` for the images directly in a folder of the project (not its subfolders): files ending `.png`, `.jpg` or `.jpeg` in any case, `path` from the folder served with `/`, `hash` the SHA-1 of the bytes, sorted by path by code point, the first 512, an image over 8000000 bytes listed with its size all the same (fetching it is 413). A `dir` that is empty, `.`, absolute, holding `\` or an empty, `.` or `..` name, missing, under a skipped folder, or reached through a link is 404 `{ "error": "not_found" }`.
- `GET /forge/v1/image?path=<file>`: the file's raw bytes with `Content-Type` `image/png` (`.png`) or `image/jpeg` (`.jpg`, `.jpeg`), and `X-Forge-Proof` over those bytes. A path `/images` would not list is 404 `{ "error": "not_found" }`; one over 8000000 bytes is 413 `{ "error": "too_large" }`.
- `PUT /forge/v1/capture?width=<w>&height=<h>`: one of Studio's preview captures, its body the raw RGBA8 pixels, row by row from the top, exactly `w * h * 4` bytes (`w` and `h` whole numbers from 1, at most 7 digits); another length, or a width or height that is not such a number, is 400 `{ "error": "bad_capture" }`. Keep it in memory alone, never on disk, under an id of 16 lowercase hex digits drawn at random, and answer `{ "id" }`. Hold at most 64000000 bytes of captures in all, dropping the oldest past it, and each for 10 minutes, dropping the expired at the next capture request. Only Studio puts: the Lab page's origin may only read one. The first put of a run is Studio's round trip, a 16 by 16 capture of every byte from 0 to 255 that it reads straight back: a server that changes a byte on the way, or refuses the bytes as sent, gets no more captures (`binary_body`).
- `GET /forge/v1/capture?id=<id>`: the capture's raw bytes as `application/octet-stream`, with `X-Forge-Width` and `X-Forge-Height` its size and `X-Forge-Proof` over those bytes. An id not held, expired or dropped included, is 410 `{ "error": "capture_gone" }`.
- `POST /forge/v1/results` `{ "results": [{ "path", "ok", "line", "details": [...] }] }`: append each to `.forge-sync.log` as `HH:MM:SS <line>` with each string detail below it indented two spaces, then print the same, and answer `{}`. A result whose `line` is not a string reads `ok <path>` when `ok` is true, else `refused <path>`, `?` standing for a `path` that is not a string. A lone surrogate becomes U+FFFD.
- The web Lab page's requests come from the origin `https://lab.zili.dev` (an `Origin` header): answer its CORS preflight (`OPTIONS`, 204 allowing that origin, the route's method, the headers `X-Forge-Nonce` and `X-Forge-Signature` and for a POST `Content-Type`, and `Access-Control-Allow-Private-Network: true`), put `Access-Control-Allow-Origin` and `Access-Control-Expose-Headers: x-forge-proof` on its answers (its 403 too, with no proof; a capture's answers expose `x-forge-proof, x-forge-width, x-forge-height`), and from that origin take only the hello, the two image routes, `GET /forge/v1/capture`, `/forge/v1/changes?lab=1` and `/forge/v1/write`; another route, or another method on one of them (a `PUT` to the capture route), is 403. `lab=1` lists the `.wgsl` and `.luau` files under `lab/` alone (no name starting with `.`), with the same entries and cursors, and a full listing (cursor 0 or one this run did not give) also carries `"state"`: the entry for `lab/.sync-state.json`, or null. From that origin a write takes only a `.wgsl` or `.luau` path under `lab/`, the same under `lab/.conflicts/`, and `lab/.sync-state.json`; anything else is 400 `bad_path`. Without `lab=1`, `/changes` leaves `lab/` out, and Studio's writes there are `bad_path`.
- `POST /forge/v1/write` `{ "path", "text", "base", "force"? }`: unless `force`, answer 409 `{ "conflict": true, "hash": <current hash or null> }` when the file's hash is not `base` (`base` null: the file must not exist). A file that is there but cannot be read is 500 `{ "error": "read_failed" }`, never taken as absent. Otherwise make its folders, write it whole (a temporary file, then a rename, tried again for about a second while something holds the file, then 500 `{ "error": "write_failed" }`, never a copy over it) as UTF-8 with no BOM and a lone surrogate as U+FFFD, answer `{ "hash" }`, and leave this write out of `/changes`. A path the walk would not list is 400 `{ "error": "bad_path", "message" }`: absolute, holding `\` or `:`, with an empty, `.` or `..` name, not `.fx.json` or `.luau`, a `.luau` outside `effects/`, a Windows device name (CON, PRN, AUX, NUL, COM1 to COM9, LPT1 to LPT9, with any extension) or a name ending in a dot or a space, through a skipped folder or a link, with a file where a folder goes or a folder where the file goes, or with a name its folder does not list but that is there all the same (a Windows short name such as `NODE_M~1`, which reaches `node_modules` past every check on that name). After making the folders and before writing, resolve the folder written into (realpath): outside the folder served, it is a link made since, and `bad_path` too. A name that differs only in case from one already there is 400 `{ "error": "case_conflict", "exists": "<its path>", "message" }`.

## Looking at the result

`effect_preview` with the file's root as its one target (`"targets": ["Workspace.Campfire"]`) plays everything under it as one emit plays it. `effect_read` with `under` set to the root and `values: true` reads every instance back.

To see one part at its moment in the whole effect, add `"solo": ["Workspace.Fire.Ring2"]`: the whole target still plays on one clock, and only the parts named are drawn, the camera framed on them. Everything else in the target is kept from sight: its parts, decals, emitters, trails, Fire, Smoke and Sparkles are hidden, its lights, highlights and guis switched off, and left out of the preview's copy are its beams, its emitters when it sits outside Workspace, and each mesh, lightning, bezier, shockwave, screen or custom effect, which may draw away from its instance. Its controllers, Property Animators and spin models still play, so the parts keep their timing and motion. One that would be left out but holds a solo part, an attachment a solo beam or trail ends at, an animator driving a solo part, or a controller with Scope Global still draws and is named in `solo.shown`; the originals' lights, highlights and guis, and anything outside the target, still show. To see a part on its own timing instead, preview its root alone.

## The loop

1. Fetch and start a server in the background in the project folder, ask for `local_sync` with `studio_request_permission`, and call `effect_sync` with the server's port and secret.
2. Write a `.fx.json` file, or pull one, and save.
3. Read the server's new lines. Fix problems in the file and save again.
4. `effect_preview` the root, look, change the file, save.
