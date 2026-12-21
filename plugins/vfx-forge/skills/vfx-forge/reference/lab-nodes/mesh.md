# The mesh half

Besides its texture tabs, the Asset Lab builds 3D meshes for game VFX: a shockwave ring, a slash arc, a swirl, a dome. The mesh half has tabs of its own, each a stack of nodes like a texture tab's. A layer project holds it as tabs of cards; a graph project holds it as mesh tabs of wired nodes (reference/lab-nodes/graph.md, Mesh half). On a web target (the default) the web Lab builds it in the browser; on a Studio target the plugin builds it itself, with no web Lab needed for the shape.

The texture and the mesh are made to go together: a Material node wears texture tabs on the mesh, a Texture node wears one texture tab as the mesh effect's decal, and an export can land the texture as a frame flipbook, the shape as a mesh, or both: the shape and then the Material card's maps as a Material, or the Texture card's tab as a frame flipbook. A Material comes only with its shape, from a `both` export.

## Mesh tabs

A mesh tab's key is `m1`, `m2` and on; a texture tab's is `s1`, `s2`. Every tool that takes a tab takes a mesh tab's key, and `mesh` names the active mesh tab (the one the window shows on the mesh half). A document starts with one mesh tab, `m1`, named Mesh.

Each tab is a mesh of its own. Build each part on its own tab (the ring, the cutter, the spikes), named for what it is, and bring them together on one tab with Input nodes, as texture tabs come together through Input stages.

## Nodes

`lab_node_catalog` with `half: "mesh"` lists them, each with its `kind` and its picker folder (`category`); with `ids`, their props, in the same shapes a texture stage's take (reference/lab-nodes/document.md, Prop values).

- Generators make the shape (Shapes: plane, box, sphere, cylinder, ring, torus, polygon, sweep, a ribbon or tube along a circle, spiral, helix or cone spiral), and Input (below) brings in another tab's. A stack starts with one.
- Modifiers change what is above them, in order: Combine (array; Input is filed here too), Trim (mask, erode), Deform (transform, taper, twist, bend, wave, noise, inflate, spherify, subdivide), Surface (surface: one or two sided, smooth or faceted; project: lays the UVs out again; color; material; texture).
- Material and Texture (`kind: "material"`) dress the mesh and change no geometry.
- `custom: true` marks a custom generator, a `.luau` file in the account. Read reference/lab-nodes/generators.md to write one with the lab_mesh_ tools when no built-in makes the shape.
- Recipes (`kind: "recipe"`, folder Recipes) are one card standing for several: Shockwave Disc, Slash Crescent, Tornado Funnel, Vortex Orb and the rest each build a ready effect shape from a short stack of the cards above, with a few knobs of their own. `imports` lists the cards a recipe can use. Reach for a recipe first when one matches the effect; read reference/lab-nodes/generators.md, Recipes, to write one.

### Input

`mesh.tab`, named Input, brings in another mesh tab's shape, built as that tab builds it, as a generator: its `stack` prop is that tab's key. Only the geometry comes in; the tab it lands on wears its own material. A tab may bring in a tab that brings in another, but never itself, directly or around a loop: an edit that would close a loop is refused and names the tabs.

### Mask

`mesh.cut`, named Mask, cuts the mesh with a cutter and keeps one side of it.

- `cutter`: `Sphere`, `Box`, `Cylinder` (standing along y), `Plane` (cutting away what lies under its y = 0), or `Tab`, another mesh tab's shape, named by `tab`.
- `position` and `rotation` (degrees about x, y and z) place a shape cutter; `size` is a sphere's, box's or cylinder's extent. Each is `[x, y, z]`.
- `keep`: `Outside` (the default: what lies outside the cutter stays) or `Inside`.

A Tab cutter must be a closed shape: one over 4096 triangles fails with "The cutter has more than 4096 triangles", and a tab whose surface shows both sides has no inside, so it cuts nothing. The cut follows the mesh's own vertices, so a mesh with few of them (a plane of one column and one row) is cut coarsely or not at all: give what is cut enough sides and steps for the edge you want.

### Material

`mesh.material` is how the mesh is dressed: its maps are texture tabs, worn on the mesh as the effect will wear them.

- `color_map`, `emissive_map`, `normal_map`, `roughness_map`, `metalness_map`: each a texture tab's key (`s1`), or none. A normal map reads best from a tab of kind `normal`.
- `color` (`[r, g, b]`): multiplies the color map, and so the glow, which is the color map's own light. To make a glow read as a color in the world, tint the map with `color`: `tint` alone washes toward white as `strength` rises, since the engine clamps a bright emission to white.
- `alpha_mode`: `Auto` (Transparency under a color map, Overlay without one), `Overlay`, `Transparency`, `TintMask` (the map's alpha says how much `color` tints it) or `Opaque`.
- `double_sided`: draw each triangle from behind as well (the part's DoubleSided), for a ribbon or a card seen from both sides. It hides faces wound the wrong way, so turn it on for a shape meant to be seen from both sides, never to make a missing face appear.
- `strength` (0 to 10 on the slider, up to 1000) and `tint` (`[r, g, b]`): the glow of the emissive mask. A glow needs a nearly opaque color map under the mask; the plugin raises the map's opacity where the mask is bright.
- `glass`: the part is glass, refracting what lies behind it; `distortion` (1.01 to 4) is how far.

### Texture

`mesh.texture`, named Texture, wears one texture tab as the mesh effect's decal, played frame by frame over the texture half's fps and duration, as the game draws a flipbook on a SpecialMesh's decal. Its rows are the decal card's:

- `color_map`: the texture tab's key (`s1`), or none.
- `color` (`[r, g, b]`) and `transparency` (0 to 1): the decal's Color and Transparency.
- `alpha_mode`: `Transparency` (the default: the part is clear and the decal alone draws, as the game's mesh effect draws it) or `Overlay` (the decal over the part's color). Glass hides it.
- `double_sided`, `glass` and `distortion`: as the Material card's, off by default.
- `glow_mode`: `None`, `Color` (`color` times `strength`, a glow that brightens the picture's own colors) or `Emissive` (the engine's emissive glow, with `tint` and `mask_map`).
- `strength` (0 to 10 on the slider, up to 1000): the glow's strength, under `Color` or `Emissive`.
- `tint` (`[r, g, b]`) and `mask_map`: an `Emissive` glow's tint, and the texture tab's key (`s2`) whose picture masks it: bright and opaque texels glow, dark or clear ones do not. Only its first frame is used, in the lab and in the export, since the game cannot change a decal's mask; for a glow that moves, use a Material card's `emissive_map`. With none, the glow covers the whole picture. An export of the card renders the mask once beside its frames and uploads it with them. `mask` is not a prop: a card saved before `mask_map` keeps an id it typed there, and it applies until a tab is picked.

Pick Texture over Material for a flipbook on a SpecialMesh mesh effect, and for a decal's glow. Pick Material for normal, roughness or metalness maps, or for a MeshPart.

Only the last enabled Material or Texture card on a tab dresses it; one on a tab another brings in dresses nothing there.

## Editing

The same `lab_node_edit` ops, on this half:

```json
{ "op": "add_tab", "half": "mesh", "name": "Cutter" }
{ "op": "add", "tab": "mesh", "stage": "mesh.ring", "props": { "radius": 6 } }
{ "op": "add", "tab": "m2", "stage": "mesh.sphere", "props": { "radius": 3 } }
{ "op": "add", "tab": "m1", "stage": "mesh.cut", "props": { "cutter": "Tab", "tab": "m2" } }
{ "op": "set", "key": "e7", "props": { "inner_radius": 4.5 } }
{ "op": "open_tab", "tab": "m2" }
```

`add_tab` with `half: "mesh"` makes a mesh tab (a mesh tab has no `kind`); its key is in the answer's `tabs`. `remove_tab` and `rename_tab` take a mesh tab's key or `mesh`; the half keeps at least one tab. `remove`, `move` (within this half, between its tabs; never to a texture tab), `set`, `enable` and `animate` find a mesh entry by its key, as on a texture tab, and an `add` or a `move` `after` a mesh entry lands right after it in its mesh tab. `open_tab` with a mesh tab's key or `mesh` turns the window to this half on that tab, and with a texture tab back to that tab.

A `stack` prop names a tab of the half its node reads, which `lab_node_catalog` gives as the prop's `stacks` (`mesh` or `texture`): an Input node's `stack` and a Mask node's `tab` a mesh tab, a Material's maps and a Texture's `color_map` a texture tab. Any other key is refused, and so is the tab the card sits on.

`lab_node_read` answers every mesh tab in `mesh_tabs`: each one's `key`, `name`, `entries` in order (with `modifiers` and `folded`, as a texture tab's), `tris` and `verts` it builds at the first frame, and `problem`, the bench's own sentence, when it builds nothing, passes the limit, holds a card that is not installed, brings itself in, or wants its UVs unwrapped. `mesh` is the active mesh tab's view again, with `limit` (Roblox's 20,000 triangles). `mode` says which half the window shows, and `mesh_timing` is the mesh half's own clock: `{ "fps": 12, "duration": 1, "frames": 12 }`.

## Animating

The mesh plays on a clock of its own, apart from the texture's: its own `fps` and `duration` (`mesh_timing`), 12 fps for 1 second in a new document, which suits most meshes. Set them with the `timing` op:

```json
{ "op": "timing", "half": "mesh", "fps": 12, "duration": 2 }
```

A mesh node's row is animated with `animate` exactly as a texture stage's prop is (reference/lab-nodes/document.md, Animating), its tweens running over the mesh half's clip:

```json
{ "op": "animate", "key": "e7", "props": {
  "radius": [{ "kind": "tween", "from": 2, "to": 8, "duration": 0.5, "curve": "easeOut" }],
  "arc_sweep": [{ "kind": "tween", "from": 30, "to": 360 }]
} }
```

- A `number`, `seed` or `Color3` row takes modifiers, a custom generator's too, unless its schema opts out. A `curve` row's modifiers are drawn in Studio's editors only: `animate` refuses it, and one the user drew reads back as `[{ "kind": "unsupported", "text": "..." }]`. A `vector3`, `boolean`, `dropdown` or `stack` row takes none, and neither does Material's `distortion`: `animate` refuses them and says so.
- Each frame is built whole with that frame's values, so a frame may have more or fewer triangles than the last (an animated `sides`). A tab that animates nothing is built once.
- An Input node brings in the other tab at the same frame, so animated parts stay in step.
- Material's `strength`, `tint` and `color` animate the look alone, without building the shape again. A mesh or mesh sequence export does not carry them: it is shape only, and keeps just the card's `double_sided`, glass and distortion. A Material export carries them with the card's `color` and `alpha_mode`: applied onto a mesh effect, it writes the effect's own rows (SurfaceColor, EmissiveStrength and EmissiveTint, with their lanes), and its maps play on their own clock at the flipbook's fps, whatever the mesh's clock: a 12 fps mesh wears 24 fps maps smoothly.
- A Texture card's `color`, `transparency`, `strength` and `tint` animate its decal the same way. Its flipbook export carries them as the flipbook's decal look, their lanes included; a lane the look cannot say (a drawn curve) refuses the export.

## Looking at it

`lab_node_render` with a mesh tab's key (or `mesh`) draws that tab from four sides, as Studio draws it, and answers its counts with the picture. `frame` (counted from 1 to `mesh_timing`'s `frames`, default 1) picks the frame an animated tab is built at: render a few frames across the clip to see it move. `preview` is what the surface wears:

- `checker` (the default) shows how the UVs run.
- `flat` shows the shape alone.
- `material` wears the tab's Material card: its maps at that frame, and the glow. The maps are rendered by the web Lab from the texture tabs as they stand; the render waits for them up to `wait` seconds (default 20, at most 90), warming them for this tab whether or not it is open, and answers at once when the web Lab cannot render (closed or asleep). A map that never came leaves the mesh drawn flat, and the answer's `note` says why. A map rendered before the texture tabs' last edit is still worn, but named in the answer's `stale` (its slots: color, emissive, normal, roughness, metalness) with a `note`: do not judge an edit by such a picture; render again, with a longer `wait` if the stack is heavy. A Texture card is drawn as the game draws it: that frame of its tab on the decal of a SpecialMesh, at the card's resting glow. A shape the engine cannot make into one is refused as `failed`, "the preview mesh could not be made: " and the engine's reason.

`wireframe: true` draws every edge over the views, whatever the preview: an edge on the near side whole, one only the far side uses faint. Use it to see how dense the mesh is and where its triangles run, and the checker beside it to see how its UVs run.

On a Studio target it needs the `screenshots` permission; a web target asks for none. Either way it takes no `frames`, `times`, `backdrop` or `size`.

Glass never shows in this picture: it refracts only in the world. The lab's own mesh half draws the mesh in the world, behind its square, so glass bends the square's checker there: ask the user to open the mesh half and look when glass matters.

## Making meshes that work in a game

- Keep it light. Most VFX meshes are a few hundred to a few thousand triangles; the readout says when a node is the heavy one.
- Let the texture do the fading. A mesh effect fades and scrolls through its texture (a gradient or a flipbook on the mesh), so lay the UVs out so the gradient runs the way the effect should fade: around a ring, along a slash. Leave the color node's fades at 0 unless the user asks for vertex alpha: any vertex alpha makes Roblox draw the whole part transparent, and a transparent mesh that crosses itself (a spiral of more than one turn, a swirl folded over) is drawn with its far side over its near side in a sawtooth where it overlaps, in the bench and in a game alike.
- Open shapes (a ring band, a slash, a ribbon) are seen from both sides in an effect: set surface to two sided, or the back disappears.
- Name the shape after what it is for, and render it before exporting.

## Exporting

`lab_node_export` takes `lands`: `texture` (the default), `mesh` or `both` (its `target` is your Lab handle, as on every lab_ tool; `target` with one of these three is still read as `lands` for now). Each lands its own rows:

- `texture` renders the open texture tab as a Sprite or Frames flipbook, as before (a frame flipbook is a `flipbook` row), or as one Image: a single frame at the playhead, answered with its `frame`. With `mesh_tab`, it exports that mesh tab's Texture card instead: the texture tab the card names as one frame flipbook (a `flipbook` row, even for one frame) over the texture half's fps and duration, carrying the card's glow. It takes `name` and `size` (256, 512, 1024 or 2048, default 1024) and `type` `Frames` or none: any other `type`, a `tab` or a `cell` is refused, a mesh tab wearing no Texture card naming a texture tab answers `not_applicable`, and it needs the web Lab open.
- `both` lands the mesh tab's shape first (a mesh row, or a mesh sequence row when its shape moves, as `mesh` does) and then a Material, the Material card's maps: a `material` row for one frame, called a Material, or for more a Material flipbook: every texture tab the card names, one map per slot (color, emissive, normal, roughness, metalness), frame by frame over the texture half's fps and duration, at `size` (256, 512, 1024 or 2048). It takes `mesh_tab` and `size` (no `type`), lands the shape row and then one `material` row, and needs the web Lab open, since the maps render through it. A card that is not enabled or names no texture tab lands the mesh alone; `size` is then checked and ignored. A slot whose tab does not move is one frame. The Material row carries the card's `color`, `alpha_mode` and glow. Over a Texture card, `both` lands the shape and then that card's frame flipbook, sized as a `texture` export with `mesh_tab` is (`type` `Frames` or none, `size` default 1024), its `rows` the shape (`mesh` or `sequence`) and then the `flipbook`.
- `mesh` exports the shape alone and takes `name` beside `mesh_tab`: a still tab lands a mesh row built at one frame, the one the mesh half's transport shows, which the answer names as `frame` (counted from 1), and needs no web Lab whatever it wears, a Material included; a tab whose shape moves lands a mesh sequence row of every frame of the mesh half's clock, wearing no maps (the Material card's `double_sided`, glass and distortion are kept), and needs the web Lab open, since the Lab draws a sequence's preview pictures (`no_engine` otherwise).

A mesh export builds the active mesh tab, or `mesh_tab`. A sequence's library picture shows each frame's shape under the checker. The answer's `rows` lists each landed row's `id` and `type` in the order they landed (for `both`, the shape first), and `row` is the last of them. A tab that builds nothing, or passes the limit, is refused with the readout's sentence and lands nothing.

A mesh or mesh sequence wears nothing until it is dressed. Afterward, apply a frame flipbook or a Material onto the mesh effect with `library_apply` (read vfx-forge skill, reference/library/overview.md): a frame flipbook puts its color on the effect's surface (one carrying a Texture card's decal look writes that look onto the effect's decal), and a Material puts every map and the glow on it. The effect keeps its mesh sequence when a flipbook is applied, and its flipbook when a sequence is.

Every row an export lands is temporary and queued for upload: nothing uploads until the user presses Upload all in the library's uploads, or `library_upload` uploads each row. `library_jobs` lists them under `queued` with `conversion: "export"`. A mesh sequence applies onto a mesh effect with `library_apply` once it is uploaded, and builds the effect's authored frames (read vfx-forge skill, reference/library/assets.md). A row lands with no description, and one still without a description uploads with "Uploaded with VFX Forge"; set one first with `library_edit` to say something else.

On a web target an export goes through the web Lab's Save in Studio into the library of a connected Studio (`no_studio` when none is), and every row answers `project: null` with `project_why` "a save from the web Lab links no layer project". The rest of this paragraph is a Studio target's.

On a Studio target, each landed row answers `project`, the lab project it reopens, when the document was that project, saved with no edits since, as the export started. Otherwise it answers `project: null` and `project_why`: no project linked (save one with `lab_node_project` first), the project's saved copy not loaded in Studio yet, edits the project has not saved, the export's own type change, or the Asset Lab not linking the row as the export started although the document read as its saved project (export it again with `replaces` to link it). An export whose `type` differs from the document's sets the type first as one lab undo step, as the export dialog's Type does, and a project saved with another type is then unsaved: save the project with the new type and export again to link the rows. `library_read` answers a row's `project` later too. A plugin from before these answers still exports, its rows without `project`, and a line after the answer says so: ask the user to update VFX Forge from the launcher.

### Exporting again

`replaces` works on a Studio target only: a web target refuses it as `unavailable`, "replaces works on a Studio target for now: export without it, then delete the rows you no longer want".

To change an export still queued, export again with `replaces`: a row id, or for `both` one per row, matched by type (the mesh or sequence row, then the `material` or `flipbook` row). Each must be a row `lab_node_export` answered you in this plugin session that is still queued and not uploading; any other row is refused `not_agent_export`, one uploading `busy`, a row of a type this export does not land `bad_request`, all before anything renders. Each new row lands with the old row's name (unless you pass `name`), folder, tags, favorite and place in the upload queue, and the old row is deleted, as one step in the library's undo history: the user's undo brings the old row back. The new row answers `replaced` (the old id) and `wearing`: how many instances still wear the old row, which keep its frames until you `library_apply` the new row to them. Should the old row have started uploading by the time the new one lands, the new one lands beside it and answers `replace_failed` with why. A plugin from before `replaces` refuses it `plugin_old`, and the user updates VFX Forge from the launcher.
