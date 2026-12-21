# Graph projects

A graph project is a texture project built as a node graph instead of a stack of cards. Nodes sit on a canvas and wires run between their ports, so one picture can feed several places, a Mask result or a UV chain can be reused, and two branches can be blended. It has tabs, each its own graph, and a Tab Input node lets one tab read another tab's output.

Graph projects live in the web Lab (lab.zili.dev) alone. Studio lists them in the asset library but never opens, renders or edits one. A graph project has a texture half and a mesh half, each with tabs of its own, so it builds meshes as well as textures (see Mesh half). A layer project (reference/lab-nodes/document.md) is the other kind, the one Studio's Asset Lab opens too.

The graph tools are `lab_graph_read`, `lab_graph_edit` and `lab_graph_render`. `lab_node_catalog`, `lab_node_project` and `lab_node_export` take a graph target too. `lab_node_read`, `lab_node_edit`, `lab_node_render` and `lab_node_fold` refuse one as `bad_request`: "this target holds a graph project: use lab_graph_read, lab_graph_edit and lab_graph_render". The graph tools on a layer target are refused the same way, naming the lab_node_ tools.

`lab_node_catalog` on a graph target answers every stage with its ports (`inputs` and `results`, as `lab_graph_read` lists them), so read a stage's ports there before you add it. Without `ids` it lists the Tab Input first: `{ "id": "graph.tab_input", "name": "Tab Input", "category": "Graph", "props": [{ "key": "output", "name": "Output", "type": "string" }], "inputs": [], "results": [...] }`; with `ids`, it lists it only when `ids` names it. `half: "mesh"` answers the mesh half's stages the same way, with the Merge (`graph.merge`) and the Tab Input listed first.

## Getting a graph target

A graph tool needs a web target on a graph project:

- A new one: `lab_target` with `{ "project": "new", "name": "Smoke puff", "type": "graph" }`. `editor` can be left out: the web Lab is the default. It starts with one empty texture tab, `g1` named "Graph", holding one output, `o1` named "Texture".
- A saved one: `lab_target` with `{ "project": "<row id>" }`. Find ids with `library_list` and `place: "projects"`; a graph project's row has `type: "graph"`, a layer project's `type: "project"`.
- The one on screen: `lab_target` with `{ "project": "open" }`, or no target at all while you hold none.

`type` matters only with `project: "new"`. With `open` or a row id the project's own kind decides, and a `type` that disagrees is refused as `bad_request`, "this project is a graph project" (or layer). `lab_node_project` follows the same rule on `open`, and refuses as `bad_request` a `save` or `save_as` whose `type` disagrees: "this target holds a graph project". A graph tool on a Studio target is refused as `bad_request`, saying graph projects are made and edited in the web Lab.

## The document

```json
{
  "format": "graph", "version": 1,
  "texture": { "type": "Sprite", "fps": 24, "duration": 1 },
  "tabs": [
    { "id": "g1", "name": "Erosion", "nodes": { "n1": { "stage": "gradient-noise", "props": { "scale": 95 } } }, "wires": [],
      "outputs": [{ "id": "o1", "name": "Erosion", "from": ["n1", "out"], "kind": "data", "export": false }], "layout": { "n1": [0, 0] } }
  ]
}
```

- `texture` is the project clock: `type` (Sprite, Frames or Image), `fps` and `duration`, as a layer project's. No graph op changes it: the user sets the fps and duration in the web Lab's preview, and a new graph project starts at Sprite, 24 fps, 1 s, so read it from `lab_graph_read` before you time anything. Give an output its own length with `set_output` `timing`, at the project's fps: its frames are the duration times the fps, rounded, so a 4x4 sheet (16 frames) at 24 fps is `{ "duration": 0.667 }`, and an 8x8 sheet (64 frames) is `{ "duration": 2.667 }`. Tween durations and delays are seconds of that clip: scale them with it.
- `mesh` is the mesh half: `{ "fps": 12, "duration": 1, "tabs": [...] }`, its own clock beside `texture`'s. A project with no mesh tab at the default clock has no `mesh` key. No graph op changes the clock either: read it from `lab_graph_read`'s `mesh`, and the user sets it in the web Lab's preview. A mesh frame is counted from 1 to fps times duration.
- A tab holds `nodes` (by id: `stage`, `props`, and `modifiers`, `enabled: false` or `label` when set), `wires` (`{ from, to }`, each end `[node id, port]`), `outputs` and `layout` (canvas positions, whole numbers, never part of a render).
- Ids: tabs `g1`, `g2`, ..., nodes `n1`, ..., outputs `o1`, ..., counted across both halves. Tab, node and output ids are unique across the whole project, so a node or an output is named by its id alone, whatever tab holds it. A new id is one past the highest of its kind in the project: in a project whose highest node is `n4`, the next `add` makes `n5`. An edit answers the ids it made.

## Ports

A node's ports come from its stage. `lab_graph_read` lists each node's `inputs` and `results` (`{ id, label, type, main }`).

- Every image node has `in`, its main input: the picture it draws over, as a card draws over the cards above it in a layer stack. A generator has one too. Its main result is `out`.
- Every image node has a `uv` input, for a UV chain. A UV node (Twirl, Noise Displace, Scroll, ...) takes `in` and gives `out`, both of type `uv`: wire UV nodes in a row, the last one into a generator's `uv`.
- Each `stack` field of a stage is an image input named by the field's key: Mask's `mask_map`, Dissolve's `erode_map`, Directional Blur's `guide`, Scatter's `area` and `source`, Blend's `foreground` and `weight`.
- Port types are `image`, `uv`, `points`, `mesh` and `look`. A result connects only to an input of its type. One wire per input (a new one replaces the old); a result feeds any number of inputs.
- A node whose stage has a results choice gives more than `out`: Blend gives `out` and `mask`. Which result a wire takes sets that choice, so it is never set as a value.
- A mesh tab's ports are under Mesh half.

Wiring a side input is not always enough. Most stages read their `stack` field only when a choice says so, as their cards do: set Mask's and Dissolve's `source` to `"Tab"`, Directional Blur's `mode` to `"Flow"` and `source` to `"Tab"`, Scatter's `shape` to `"Tab"` (for `source`) or `spread_over` to `"Area"` (for `area`). Blend's two choices follow their wires by themselves. A `stack` field is never set as a value: `set` refuses it ("'erode_map' is an input of 'n5': connect a wire to it.").

## Outputs

An output is what a tab gives: what it renders, exports and lets other tabs read. A tab holds 1 to 16 (a mesh tab's outputs are under Mesh half). Each has `id`, `name`, `from` (the image result wired into it; absent when none), `kind` (`color`, `data` or `normal`), `export` (whether the Export dialog offers it), and, when set, `aspect` (the same shapes as a layer tab's, 1:1 by default), `timing` (`{ "duration": 0.5 }`, its own length at the project's fps), `tiling` (`both`, `horizontal`, `vertical` or `sphere`; absent is Off), and `sphere` (`{ from, to, sweep }` in degrees, with tiling `sphere` only; absent there is the whole sphere), each as a layer tab's (reference/lab-nodes/document.md). An output's one input is `in`: wire it with `connect` to `["o2", "in"]`, or give `from` to `add_output`. It takes an image result only.

## Tabs and the Tab Input

Each tab is its own graph: its nodes wire only to nodes of the same tab. A project holds up to 16 tabs. `add_tab` makes an empty tab with one output named like the tab, and answers both ids.

A Tab Input (stage `graph.tab_input`) is how one tab reads another: it has no inputs and one result, `out`, the picture of the output it reads (a mesh, in a mesh tab: see Mesh half). Add it with `props: { "output": "<output id>" }`; the tab follows from the output, so giving `tab` is refused ("'tab' follows 'output'."). It reads only another tab ("A Tab Input reads another tab: wire this tab's own nodes instead."), and never around a circle ("That Tab Input would make tabs read each other in a circle."). `set` with `{ "output": "<id>" }` points it at another output. It has no settings, so `animate` and `enable` refuse it; it takes a `label`. `lab_node_catalog` lists it on a graph target (see above).

Put a picture used in several textures (a noise, an erosion map, a mask) in a tab of its own, and read it with Tab Inputs wherever it is needed.

`lab_graph_read` shows a Tab Input as `props: { "tab", "output" }` and `reads`, the tab and output names (`"Erosion / Erosion"`). One that reads nothing has `problem` instead:

- "Its source output was deleted."
- "Its source tab was deleted."
- "It reads its own tab."
- "It reads a tab that reads this one."

Removing an output or a tab that a Tab Input reads is allowed. The Tab Input then reads nothing and feeds nothing into the node it is wired to, and the edit's answer lists it in `broken`. Point it at another output with `set`, or remove it.

## lab_graph_read

Takes `tab` (default: the tab on the canvas) and `positions: true` to add `layout`. Example payload:

```json
{ "tab": "g2" }
```

It answers the project, every tab in brief, and one tab in full:

```json
{
  "project": { "id": "p7", "name": "Smoke puff" },
  "unsaved": false,
  "texture": { "type": "Sprite", "fps": 24, "duration": 1 },
  "tabs": [
    { "id": "g1", "name": "Erosion", "outputs": [{ "id": "o1", "name": "Erosion" }], "nodes": 1, "reads": [] },
    { "id": "g2", "name": "Puff", "outputs": [{ "id": "o2", "name": "Puff" }], "nodes": 4, "reads": ["g1"] }
  ],
  "tab": "g2",
  "nodes": {
    "n4": { "stage": "graph.tab_input", "name": "Tab Input", "props": { "tab": "g1", "output": "o1" }, "reads": "Erosion / Erosion",
      "inputs": [], "results": [{ "id": "out", "label": "Out", "type": "image" }] },
    "n5": { "stage": "dissolve", "name": "Dissolve", "props": { "source": "Tab", "amount": 0 },
      "inputs": [{ "id": "in", "label": "In", "type": "image", "main": true }, { "id": "uv", "label": "UV", "type": "uv" }, { "id": "erode_map", "label": "Map", "type": "image" }],
      "results": [{ "id": "out", "label": "Out", "type": "image" }] }
  },
  "wires": [
    { "from": ["n2", "out"], "to": ["n3", "uv"] },
    { "from": ["n3", "out"], "to": ["n5", "in"] },
    { "from": ["n4", "out"], "to": ["n5", "erode_map"] }
  ],
  "outputs": [{ "id": "o2", "name": "Puff", "from": ["n5", "out"], "kind": "color", "export": true }],
  "active": "o2"
}
```

(Cut short here: a read gives every node of the tab, `n2` and `n3` too, and every prop, with `modifiers`, `orphaned`, `folded`, `label` and `enabled: false` as a layer card's read does.) This is the Puff tab the lab_graph_edit example below builds. `tabs[].reads` lists the tabs a tab's Tab Inputs read. `active` is the output open on the canvas for that tab, or the tab's first output. A project too large to read whole is refused as `too_large`: read one tab at a time.

## lab_graph_edit

Takes `tab`, the tab that node, wire and output ops act in, and up to 100 `ops`. Every op is checked against the project as the ops before it left it; one bad op refuses the call, naming it by number, and nothing changes. The call is one step in the web Lab's undo history. The user's unsaved work is saved first (reference/lab-nodes/saving.md), and `saved` says so.

```json
{ "op": "add", "stage": "circle", "props": { "size": 40 }, "at": [240, 0] }
{ "op": "add", "stage": "graph.tab_input", "props": { "output": "o1" } }
{ "op": "remove", "ids": ["n4", "n5"] }
{ "op": "connect", "from": ["n2", "out"], "to": ["n3", "uv"] }
{ "op": "disconnect", "to": ["n3", "uv"] }
{ "op": "set", "id": "n3", "props": { "size": 55, "softness": null } }
{ "op": "animate", "id": "n3", "props": { "size": [{ "kind": "tween", "from": 42, "to": 80, "duration": 1, "curve": "easeOut" }] } }
{ "op": "enable", "id": "n3", "enabled": false }
{ "op": "label", "id": "n3", "label": "Puff shape" }
{ "op": "move", "id": "n3", "at": [480, 120] }
{ "op": "add_output", "name": "Mask", "from": ["n6", "mask"], "kind": "data", "export": false }
{ "op": "set_output", "id": "o2", "aspect": "2:1", "timing": { "duration": 0.5 } }
{ "op": "remove_output", "id": "o3" }
{ "op": "add_tab", "name": "Erosion" }
{ "op": "rename_tab", "id": "g2", "name": "Alpha" }
{ "op": "duplicate_tab", "id": "g2" }
{ "op": "move_tab", "id": "g3", "to": 0 }
{ "op": "remove_tab", "id": "g3" }
```

- `add` takes `stage`, `props` (a prop left out starts where a new node starts) and `at`. `remove` takes `ids`; their wires go with them, and an output they fed is left unwired.
- `set` and `animate` take what a layer card's do (reference/lab-nodes/document.md, Prop values and Animating). `null` in `set` resets a prop to its start. `label` takes 1 to 100 characters, or `null` to clear it. `move` places a node or an output.
- `set_output` changes any of `name`, `kind`, `export`, `aspect`, `timing`, `tiling` and `sphere`; `timing: null` puts the output back on the project's length, `aspect: "1:1"` back to square, `tiling: "Off"` stops the wrap. `tiling` takes a name (Off, Both, Horizontal, Vertical, Sphere), `sphere` any of `from`, `to` and `sweep` over the band the output has, only with Sphere. `add_output` takes the same. A tab keeps at least one output.
- `add_tab` takes `half`, `texture` (default) or `mesh`. A mesh tab starts with one output named like the tab; the mesh half may hold no tab at all.
- Tab ops (`add_tab`, `rename_tab`, `remove_tab`, `move_tab`, `duplicate_tab`) name their tab by `id` and need no `tab`. `move_tab`'s `to` counts from 0. `duplicate_tab` copies a tab after itself with fresh ids; its Tab Inputs read what the original's read. A project keeps at least one tab.
- Node, wire and output ops need `tab`, one per call ("Name the tab this op acts in."). To build in a tab you add in this call, add it first, then edit it in the next call with the id `tabs` answered.

The answer is `{ "added": [...], "outputs": [...], "tabs": [...] }`, the node, output and tab ids made, in order, with `broken` (Tab Inputs left reading nothing) and `saved` when they apply.

A full call, building the Puff tab (`g2`, output `o2`) of a project whose highest node is `n1`, the noise on the Erosion tab's `o1`:

```json
{ "tab": "g2", "ops": [
  { "op": "add", "stage": "uv-twirl", "props": { "radius": 130, "angle": 0 }, "at": [0, 0] },
  { "op": "add", "stage": "puffs", "props": { "size": 55, "count": 8, "merge": 25, "softness": 6, "seed": 7 }, "at": [240, 0] },
  { "op": "add", "stage": "graph.tab_input", "props": { "output": "o1" }, "at": [240, 200] },
  { "op": "add", "stage": "dissolve", "props": { "source": "Tab", "amount": 0, "edge_width": 2, "softness": 15 }, "at": [480, 0] },
  { "op": "connect", "from": ["n2", "out"], "to": ["n3", "uv"] },
  { "op": "connect", "from": ["n3", "out"], "to": ["n5", "in"] },
  { "op": "connect", "from": ["n4", "out"], "to": ["n5", "erode_map"] },
  { "op": "connect", "from": ["n5", "out"], "to": ["o2", "in"] }
] }
```

It answers `{ "added": ["n2", "n3", "n4", "n5"], "outputs": [], "tabs": [] }`.

Refusals an op names, word for word:

- "That wire would make a loop." A loop a file or a share brought in is the user's to undo; a render of that tab is refused "'Puff' has wires that run in a loop: disconnect one of them to render it."
- "A tab holds at most 256 nodes.", "A graph project holds at most 1024 nodes across its tabs.", "A tab holds at most 2304 wires.", "A tab holds at most 16 outputs.", "A graph project holds at most 16 tabs." (the texture half), "A graph project's mesh half holds at most 16 tabs."
- "A graph project keeps at least one tab.", "A tab keeps at least one output."
- "An output takes an image result, not a UV one." and "A UV result connects only to a UV input." (and the like for each type)
- "'n7' is in tab 'Erosion', not 'Puff'." when an id is in another tab.

## Mesh half

A mesh tab is a graph of mesh nodes (the stages `lab_node_catalog` lists with `half: "mesh"`: shapes, modifiers, Material, Texture) that ends in an output. Add one with `add_tab` and `half: "mesh"`, then edit it with `tab` set to its id. Its nodes come from the mesh catalog; a texture stage in a mesh tab is refused ("'x' is not a mesh node.").

- A mesh generator and a mesh modifier take `in` (a mesh, the main input) and give `out` (a mesh). A generator's `in` is the mesh it adds its shape to. A `mesh` field of a stage (a stack of meshes) is a mesh input named by the field's key, and a texture field is an `image` input.
- A Merge (`graph.merge`) joins two meshes: `in` (A, main) and `b` (B) in, `out` (a mesh) out. It has no settings, so `set`, `animate` and `enable` refuse it ("A Merge has no settings to animate or disable: disconnect it instead."). It takes `label`.
- A Material or Texture node (`kind` material) has no `in`: it takes one `image` input per map and gives `out`, a `look`. Only a mesh output's `look` port takes a look.
- A mesh output has `id`, `name`, `from` (the mesh wired into `in`) and `look`; no kind, export, aspect or timing. `add_output` takes `name` and `from`, `set_output` only `name`, `connect` into `["o3", "look"]` dresses it. Anything else is refused ("An output of a mesh tab takes only a name.").
- A map is a texture output read through a Tab Input: add a Tab Input in the mesh tab with `props: { "output": "<texture output id>" }`, and wire its `out` (an image) into the Material's or Texture's map input. A texture tab cannot read a mesh output ("A texture tab cannot read a mesh output."). A Tab Input in a mesh tab can also read another mesh tab's output, and gives a mesh then. A Tab Input feeding wires that take the other kind is refused when you point it at a different output ("That Tab Input feeds wires that take another kind of output: disconnect them first."). A mesh stage's Input card (`mesh.tab`) is never added: "Use a Tab Input to bring another tab's mesh in."
- The caps count both halves: 256 nodes a tab, 1024 across the project, 2304 wires and 16 outputs a tab, 16 mesh tabs (their own limit, beside the 16 texture tabs). There is no mesh entry cap.

What it lowers to: each mesh tab becomes the mesh tab of a layer document, one card per node, with a Merge as a mesh Input card for each branch (each branch wired into a Merge ends a tab of its own, unless the branch is a Tab Input, so a mesh built with Merges is several tabs under the hood). An output's `look` node becomes that tab's Material or Texture card, and the texture outputs its maps read lower as texture tabs, as a texture tab renders. A texture output a map reads counts against the render caps (see Render caps), but a mesh adds no cap of its own. A Tab Input that reads nothing gives no mesh, and the wire into a mesh input is left out.

A mesh half has its own clock, 12 fps and 1 s on a new project, read from `lab_graph_read`'s `mesh`. No op sets it: the user does, in the web Lab's mesh preview. A texture on the mesh keeps the project's own fps.

## Render caps

The caps count one render: a tab with what its Tab Inputs read, never the whole project. Such a render splits into at most 1024 renders of its own and takes at most 2048 render steps. Each output splits off a render, and so does a result that feeds more than one place or a side input (such as `erode_map`). Each node is a step, a UV chain counts once for each node it feeds, and a render that starts from another adds a step. A tab another tab reads counts in that render once, however many Tab Inputs read it, so a heavy shared tab adds its work to every tab that reads it.

An edit that would take any render past the caps is refused, naming the op, and a render or an export (`lab_node_export`) past them is refused as `bad_request` with the same sentence:

- "'Puff' would split into 1030 renders (12 of them for what it reads from other tabs), and at most 1024 fit: feed fewer places from one node."
- "'Puff' would take 2060 render steps (20 of them for what it reads from other tabs), and at most 2048 fit: remove nodes, or feed fewer places from one node."

The part in brackets appears only when the tab reads other tabs. A project that arrived past the caps keeps working; only an edit that makes such a render larger is refused.

Studio renders through the relay, which takes at most 64 renders and 64 render steps. A render past those renders, previews and downloads in the web Lab, but it cannot go to Studio:

- `lab_node_export` and the Export window's Save in Studio refuse it (as `bad_request` for the tool): "'Puff' is too big to save in Studio: it would take 80 render steps, and Studio takes at most 64. Download it instead." A mesh output's says "the maps it reads would take". Only the user can download it, from the web Lab's Export window.
- A Lab value on an effect (reference/effects/files.md) waits as `unrenderable`, with "This graph project is too big to render from Studio. Open it in the web Lab to edit and export it."

## Blend

Blend (`blend`) mixes two pictures, the way a card's blend mode does. Its main input `in` is the Background. `foreground` is the picture laid over it; with nothing wired, `foreground_color` is used. `weight` scales the mix by its brightness; with nothing wired, the mix is full. `mode` is one of the 18 card blend modes (Replace, Normal, Behind, Dissolve, Add, Screen, Lighten, Color Dodge, Multiply, Darken, Color Burn, Subtract, Overlay, Difference, Soft Light, Hard Light, Linear Light, Divide), and `cross_mix` (0 to 100) is how much of it shows.

Its results are `out`, the blend, and `mask`, a gray picture of where the blend differs from the Background (or the Foreground, with `mask_source`). `mask_contrast` hardens it: at 100 any difference is white. Wire the `mask` result into a Mask's `mask_map` or another Blend's `weight` to reuse where the blend changed something.

## lab_graph_render

Takes `output` or `node`, one of them, by id. It takes no `tab`: ids are unique across the project, so an id says where it is. With `node`, `result` picks the result (default `out`). Like lab_node_render it takes `frames` or `times` (at most 16), `size` (64 to 512, default 256), `backdrop` (`dark`, `light`, `checker`, `alpha`) and `maxSide`. Example payload:

```json
{ "output": "o2", "frames": [0, 4, 8, 12, 16, 20], "backdrop": "alpha" }
```

It answers `{ "output": "o2", "frames": [{ "index": 0, "drawn": true, "footprint": { ... } }], "columns": 3, "backdrop": "alpha", "clip": { "frames": 24, "fps": 24, "duration": 1 } }` and the picture. The footprint is a layer render's (reference/lab-nodes/document.md, lab_node_render). A node's render answers `node` and `result`; a Tab Input renders the output it reads and answers that `output` too.

- A `uv` or `points` result draws no picture: render a node it feeds.
- A mesh output (or a mesh node's `out`) is built at `frame` (from 1, default 1) and drawn from four sides, as `lab_node_render` draws a mesh tab, with its triangle count. It takes `frame`, `preview` (`checker`, `flat`, `material`), `wireframe` and `wait`, never `frames`, `times`, `size` or `backdrop`. In the web Lab `material` draws a Material's maps flat, and the answer's `note` says so: check the maps by rendering the texture outputs they read. A Material or Texture node's look draws nothing alone: render an output it dresses.
- `compare` is not taken. `reference` is refused as `unavailable`: it is read in Studio through its sync, and a graph project has no Studio target. Render the output and compare it yourself.
- A render past the caps, or of a tab whose wires run in a loop, is refused as `bad_request` with the sentences above.
- It needs the web Lab tab open and in front.

## Exporting

`lab_node_export` on a graph target lands one output: `output` names it by id (default: the output open on the canvas), with `type`, `size` and `name` as for a layer tab (reference/lab-nodes/document.md, Rendering and exporting). Example payload:

```json
{ "output": "o2", "type": "Sprite", "size": 2048, "name": "Smoke puff" }
```

- It renders that output from its own tab, with what its Tab Inputs read.
- `tab` is refused ("a graph target names an output: pass output"). `mesh_tab` is refused ("a graph target names a mesh output by output, not mesh_tab"). `replaces` is refused as `unavailable`.
- A mesh output lands `mesh`, `material` or `both` (`texture` is refused: "'o3' is a mesh output: it lands mesh, material or both"); a texture output lands only `texture`. The default is `both` when a Material or Texture node dresses it with a map wired in, otherwise `mesh`. `material` lands a Material with its mesh (as `both` does), and a Texture card's frame flipbook alone. `material` with no dressing node that has a map wired in is refused (`not_applicable`), as is an output with no mesh wired in. `size` is for the maps or the flipbook.
- The web Lab saves it into Studio, as its own Save in Studio does: VFX Forge must be open in a Studio signed in to the same account (`no_studio` otherwise), and that plugin must know graph saves (`plugin_old`, "Update the plugin to save graph project results."). The row lands in Studio's asset library, temporary and queued for upload, as any lab export does.
- It answers `{ "rows": [{ "id", "type" }], "row", "name", "project": null, "project_why", "graph_project" }`. `graph_project` is the project's row id. In Studio the row's Open project is shown dimmed ("Graph projects open in the web Lab").
- A save still going after about 4.5 minutes answers `rendering: true` and carries on; its row lands in the library when done (find it with `library_list`).

## Saving and projects

A graph project saves as a layer project does (reference/lab-nodes/saving.md): `lab_node_project` `save` and `save_as` on a graph target, the user's unsaved work saved first before an edit, and a project row of `type: "graph"` in the `projects` place. A project keeps the custom nodes it uses and a picture for its tile.

## What Studio does with a graph project

- The asset library shows it under Projects as a tile with its picture and the "graph project" tag (a layer project carries "layer project"). Its Open is dimmed with the tooltip "Graph projects open in the web Lab"; a double click does nothing, and its menu has no Open in lab or Duplicate. Rename, favorite, tags, folders, delete, shares and backups work as for any project.
- Studio's Asset Lab never opens it. On a Studio target, `lab_node_project` refuses `new` with `type: "graph"`, and refuses `open` of a graph project's id with "that is a graph project, which opens only in the web Lab: call lab_target with its id".
- A layer project becomes a graph project only through the web Lab's Projects list: its menu's Duplicate as Graph Project makes a new graph project named "<name> (graph)" that renders as the layer project does: one tab, holding a chain for each texture tab, each ending at an output of its own. The layer project stays as it was, and its mesh half is not copied. No tool does this.
