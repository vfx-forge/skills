# The mesh half

Besides its texture tabs, the Asset Lab builds 3D meshes for game VFX: a shockwave ring, a slash arc, a swirl, a dome. The mesh half has tabs of its own, each a stack of nodes like a texture tab's. A layer project holds it as tabs of cards; a graph project holds it as mesh tabs of wired nodes (graph.md, Mesh half). On a web target (the default) the web Lab builds it in the browser; on a Studio target the plugin builds it itself, with no web Lab needed for the shape.

Which shape to start from and how to dress it: crafting-forge-textures, mesh-craft.md.

## Mesh tabs

A mesh tab's key is `m1`, `m2` and on; a texture tab's is `s1`, `s2`. Every tool that takes a tab takes a mesh tab's key, and `mesh` names the active mesh tab (the one the window shows on the mesh half). A document starts with one mesh tab, `m1`, named Mesh.

Each tab is a mesh of its own. Build each part on its own tab (the ring, the cutter, the spikes), named for what it is, and bring them together on one tab with Input nodes, as texture tabs come together through Input stages.

## Nodes

`lab_node_catalog` with `half: "mesh"` lists them, each with its `kind` and its picker folder (`category`); with `ids`, their props, in the same shapes a texture stage's take (document.md, Prop values).

- Generators make the shape (Shapes: plane, box, sphere, cylinder, ring, torus, polygon, sweep, a ribbon or tube along a circle, spiral, helix or cone spiral), and Input (below) brings in another tab's. A stack starts with one.
- Modifiers change what is above them, in order: Combine (array; Input is filed here too), Trim (mask, erode), Deform (transform, taper, twist, bend, wave, noise, inflate, spherify, subdivide), Surface (surface: one or two sided, smooth or faceted; project: lays the UVs out again; color; material; texture).
- Material and Texture (`kind: "material"`) dress the mesh and change no geometry.
- `custom: true` marks a custom generator, a `.luau` file in the account. Read generators.md to write one with the lab_mesh_ tools when no built-in makes the shape.
- Recipes (`kind: "recipe"`, folder Recipes) are one card standing for several, a ready effect shape with a few knobs. Reach for one first (generators.md, Recipes, to write one).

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

A mesh node's row is animated with `animate` exactly as a texture stage's prop is (document.md, Animating), its tweens running over the mesh half's clip:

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

## Making meshes that work in a game

- Keep it light. Most VFX meshes are a few hundred to a few thousand triangles; the readout says when a node is the heavy one.
- Let the texture do the fading. A mesh effect fades and scrolls through its texture (a gradient or a flipbook on the mesh), so lay the UVs out so the gradient runs the way the effect should fade: around a ring, along a slash. Leave the color node's fades at 0 unless the user asks for vertex alpha: any vertex alpha makes Roblox draw the whole part transparent, and a transparent mesh that crosses itself (a spiral of more than one turn, a swirl folded over) is drawn with its far side over its near side in a sawtooth where it overlaps, in the bench and in a game alike.
- Open shapes (a ring band, a slash, a ribbon) are seen from both sides in an effect: set surface to two sided, or the back disappears.
- Name the shape after what it is for, and render it before exporting.

Looking at it: rendering.md, A mesh tab. Exporting it: exporting.md. On a Studio target the plugin builds the shape itself and `lab_node_catalog` with `half: "mesh"` reads the account's files, both without a web Lab.
