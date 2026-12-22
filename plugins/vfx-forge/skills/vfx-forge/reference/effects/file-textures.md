# Textures and meshes in an effect file

A file holds an address, never pixels. `rbxassetid://<id>` lasts. `rbxtemp://<n>` shows only in the Studio session that imported it, and the sync line lists it as `stale` when it shows nothing: make the texture again and write its new address.

Instead of an address, name where it comes from:

- **A Lab output:** `{ "lab": "<project id>", "output": "<tab key or graph output id>" }`. Studio wears the project's current picture at each sync, so nothing has to be exported while you iterate. Optional: `type` (Sprite, Frames or Image), `size` (256 to 2048), and `asset` (`"rbxassetid://..."`) to hold one upload while the project moves on.
- **A library row:** `{ "library": "<row id>" }`, applied as `library_apply` applies it, your node's own values winning over the row's playback.

They go on the `Texture` of a ParticleEmitter, Beam, Trail or Decal, the `MeshId` of a MeshPart or SpecialMesh, and an effect node's texture values. Only an emitter's `Texture` plays a sheet: elsewhere a Lab output is worn as one picture, its first frame. A mesh row brings its mesh alone.

**What is worn for a Lab output:** `asset` when given, else the uploaded export made from the project as it is now, else the Lab tab's own rendering, a session look. A look that was never uploaded is lost with a saved place and comes back at the next sync, so export and upload it before the effect ships.

## waiting

A value that is not ready keeps the old picture and never fails the file. The line says why: `waiting <path>: lab <project> <output> (<why>)`. Fix the cause and save again.

| Why | Do |
|---|---|
| `needs_lab` | no web Lab tab answers: ask the user to open it |
| `later` | past this sync's 128 new frames: save again |
| `upload` | the field takes only an asset id (a Trail, a frame flipbook, a custom effect's texture): export and upload, or give `asset` |
| `loading` | the library is loading: save again |
| `unknown_project`, `unknown_output` | wrong id: `lab_node_read` or `lab_graph_read` |
| `unrenderable` | a graph whose wires loop, or too big to render from Studio (reference/lab-nodes/graph.md, Render caps) |
| `unreadable` | that Lab tab cannot read the project's file: ask the user to reload it |
| `unloaded_node`, `no_mesh` | the mesh tab's node did not load, or makes no mesh |
| `failed` | the plugin's output says why |

## What refuses the file

A mesh output on an image field or the other way round; `type` Sprite or Frames on a field that plays no sheet; a library row that cannot go on: `not_uploaded` (export again or upload it), `not_found` (a lab export not uploaded is gone once Studio restarts), `not_applicable` (the field does not take that kind).
