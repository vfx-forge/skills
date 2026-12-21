# The document

This is a layer project's document, the same on a web target and a Studio target. A graph project's is in reference/lab-nodes/graph.md.

`lab_node_read` answers:

```json
{
  "type": "Sprite", "fps": 24, "duration": 1, "frames": 24,
  "source": { "kind": "none" },
  "active": "s1",
  "tabs": [
    {
      "key": "s1", "name": "Texture", "kind": "color", "export": true,
      "entries": [
        { "key": "e1", "stage": "circle", "enabled": true, "props": { "size": 40, "position": [0, 0], "falloff": [[0, 1], { "at": [0.6, 0.8], "out": [0.8, 0.5] }, [1, 0]] } },
        { "key": "e2", "stage": "tint", "enabled": true, "props": { "colour": [1, 0.5, 0], "amount": 100 }, "modifiers": { "amount": [{ "kind": "tween", "from": 0, "to": 100, "duration": 1 }] } }
      ]
    }
  ],
  "project": { "id": "p1", "name": "Fire burst" },
  "unsaved": false,
  "export": { "rendering": false, "row": "r9", "rows": [{ "id": "r8", "type": "flipbook" }, { "id": "r9", "type": "sequence" }] }
}
```

- `type` is Sprite (one sheet), Frames (one image per frame) or Image (one frame, the texture's playhead frame). `frames` is `fps` times `duration`, rounded, at least 1. These are the project clock. Every tab plays at its `fps`; a tab may keep a length of its own, and such a tab answers `timing` (`duration`). Every tab answers its own `frames`.
- A tab is one sheet of the texture. Its `kind` is `color`, `data` or `normal`. Keys are what ops name: `s1` for a tab, `e1` for an entry. Entry keys are unique across all tabs.
- Entries run in order: the first is drawn first and each later one works on what is under it.
- `modifiers` holds each animated prop's modifiers, in the format `animate` takes (see below).
- `orphaned` lists, in order, the props an entry keeps that its node no longer has: what a card kept of a knob a node file renamed or dropped. They still read in `props` (and `modifiers`), but nothing renders from them. Carry a value over to the knob that took its place if you want it, then `set` each orphan to `null`, which clears it and its modifiers. It is left out when there are none, and on a card of a node the library does not name.
- `folded` is true on an entry whose card the window shows folded shut. Folding is how the window looks, not the document: `lab_node_fold` changes it, a project keeps it when saved and puts it back when opened, and it is not an undo step. Fold the cards you are done with so the user sees the ones that matter.
- The mesh half's tabs come in `mesh_tabs`, and the active one again in `mesh` (read reference/lab-nodes/mesh.md). The mesh half plays on a clock of its own, `mesh_timing`.
- `project` is the project the document is linked to, if any. `unsaved` is true when the user has work that no project holds.
- A long document reads whole as thousands of characters. To read part of it, pass `tabs` (tab keys from either half, `mesh` for the active mesh tab), `keys` (entry keys: only those cards, and only the tabs holding them; with `tabs`, those cards of those tabs) or `props: false` (each card as its key, stage, enabled and folded alone). A mesh tab left out is not built, so its counts are not read. A tab or key the document does not hold comes back in `missing` (`tabs`, `keys`), never as a refusal. Settings, `project`, `unsaved` and `export` always come back.
- `export` (a Studio target only) follows the last export: `rendering` while one runs (with `done` of `frames` rendered), `rows`, each row it landed (`id`, `type` and `project`, or `project: null` with `project_why`, as `lab_node_export` answers them, in the order landed; a lab export lands one row, or two for `both`, the shape then its Material: a flipbook, a `material`, a mesh or a mesh sequence), and `row`, the last of them.

## Prop values

Each prop's type is in `lab_node_catalog` with the stage's id in `ids`:

| Type | Value |
|---|---|
| `number` | A number within `min` and `max`, whole when `int` is true. |
| `seed` | A whole number from 0 to 9999. |
| `boolean` | true or false. |
| `vector2` | `[x, y]`, each within `min` and `max`. |
| `vector3` | `[x, y, z]`, each within `min` and `max`. A mesh node's alone. |
| `Color3` | `[r, g, b]`, each from 0 to 1. |
| `dropdown` | One of its `options`, by name. |
| `gradient` | A list of stops in time order, each `{ "time", "r", "g", "b", "a" }` from 0 to 1. |
| `stack` | Another tab's key: on a texture stage, a texture tab's picture as an input; on a mesh node, a tab of the half the node reads (`mesh`). The catalog gives that half as `stacks`. |
| `image` | The Image node's picture (`source`). It reads as `{ "label", "chosen" }`: what the card shows (a file name, `10 images`, or `None`) and whether one is chosen, never the image's id. A person chooses one in the web Lab tab. To set it, load the files from your project folder with `lab_image_import` and pass the `image` it answered whole, `{ "id", "count", "name", "width", "height" }` (its `kind` is ignored); `{ "image": "<id>" }` alone takes an image another card of the document already holds. It works the same in Studio and in the web Lab. Refused as `bad_request`, the code in the message: an image the open Lab tab does not hold (`not_held`: import it again), and a clip of several pictures on a card whose Type is Image or Sprite (`wrong_count`: set `kind` to `Frames` in the same op). On a Sprite or Frames card the tab takes the clip's length as its own (its frames over Rate, a Sprite's frames being its Grid's cells; one frame gives the default 1 s), as a person's pick does, from the Type, Grid and Rate the op leaves; an Image card leaves the tab's length alone. A card you `add` starts its Rate at the project's `fps`. The node's other rows (Type, Grid, Rate, End, Delay, Fit, Edges) are set like any other; Grid is a sheet's `[columns, rows]`, and every cell plays. |
| `range` | None: no card can set a `@range` knob yet. The catalog marks it `readonly` and says why in `readonly_why`; the node's default renders whatever a card stores, so a read leaves a stored value out of `props`. A node the Asset Lab must drive takes two `@number` knobs instead. |
| `curve` | `"linear"`, `"easeIn"`, `"easeOut"`, `"easeInOut"`, or 2 to 64 points from x 0 to x 1 in order, each `[x, y]` (a sharp corner) or `{ "at": [x, y], "in": [x, y], "out": [x, y] }` (a smooth one; each handle optional, where it stands, not an offset). y is the value, 1 at the top; y and the handles run from -2 to 3. The first point has no `in` and the last no `out`. It reads back the same way, so read, change and write it back. It reads `""` when it holds none (set `null` for the start); a curve the format cannot say reads as `{ "$curve": true }` and can only be reset. |

A prop's `default` is what a card that never set it draws: an older card, or a sparse document such as a preset, that lacks a row reads its `default`. Where a new card starts somewhere else, the catalog also gives `start`, and a card added now gets it. A prop set to `null` goes to its `start`, or to its `default` where it has none; an `orphaned` one is cleared. `null` on a name the card never held is refused like any name the stage lacks, and that refusal lists the stage's props. So read an existing card by its props and the `default` of each one it lacks, never by `start`.

## Edit ops

`lab_node_edit` takes `ops`, applied in order: a later op sees what the earlier ones did. Every op is checked before anything is written; one bad op refuses the call and nothing changes. The document holds at most 16 texture tabs and 64 entries across them, and at most 16 mesh tabs.

```json
{ "op": "add", "stage": "circle", "tab": "s1", "at": 1, "props": { "size": 40 }, "enabled": true }
```
Adds a stage, starting each prop on its `start`, or its `default` where it has none, under `props`. `tab` defaults to the active tab, `at` (a position from 1; a position past the end is the end) to the end, `enabled` to true. Its key is in the answer's `added`.

```json
{ "op": "add", "stage": "tint", "after": "e1" }
```
`after` puts the card right after the entry it names, in that entry's tab, in place of `at`: give one of the two. A `tab` beside it has to be that entry's.

```json
{ "op": "remove", "key": "e2" }
{ "op": "move", "key": "e2", "at": 1, "tab": "s2" }
{ "op": "set", "key": "e1", "props": { "size": 55, "invert": true, "softness": null } }
{ "op": "enable", "key": "e1", "enabled": false }
```
`move` takes the entry to position `at` in `tab` (default its own), or right `after` another entry, keeping its key and props. `enable` switches a card on or off with `enabled`, the name `add` and `lab_node_read` use; `on`, its old name, is still taken.

```json
{ "op": "add_tab", "name": "Mask", "kind": "data" }
{ "op": "rename_tab", "tab": "s2", "name": "Alpha" }
{ "op": "remove_tab", "tab": "s2" }
```
```json
{ "op": "open_tab", "tab": "s2" }
```
```json
{ "op": "aspect", "tab": "s1", "aspect": "16:9" }
```
`aspect` sets a texture tab's shape, one of 1:1, 16:9, 2:1, 4:1, 8:1 (landscape) or 9:16, 1:2, 1:4, 1:8 (portrait); `lab_node_read` answers it on every tab. A tab that is not 1:1 renders and exports at that shape, with `size` as its long side. A sprite sheet needs a square texture, and a Material needs square maps, so those exports refuse a tab of another shape; Frames takes any. `lab_node_render` draws a non-square tab at its shape but cannot `compare` it (a compare scores square pictures). A mesh tab has no aspect.

```json
{ "op": "tiling", "tab": "s1", "tiling": "Both" }
{ "op": "tiling", "tab": "s1", "tiling": "Sphere", "from": 0, "to": 90, "sweep": 360 }
```
`tiling` sets how a texture tab wraps at its edges: Off, Both, Horizontal, Vertical or Sphere. Every card in the tab renders under it, so a node that can wrap draws a picture whose opposite edges meet without a seam; a card that keeps a tiling of its own (a beam preset's) keeps it. Sphere wraps horizontally and maps the tab onto a band of a sphere: `from` and `to` are its latitudes in degrees (-90 to 89, and a degree past `from` up to 90) and `sweep` the degrees of longitude it goes around (1 to 360). Each is taken only with Sphere, and one left out keeps the tab's band, or the whole sphere's (-90, 90, 360). `lab_node_read` answers `tiling` on a tab that wraps, and `sphere` (`{ from, to, sweep }`) beside Sphere; a tab with neither is Off. A mesh tab has no tiling.

A new tab's key is in the answer's `tabs`. The last tab cannot be removed. Adding a tab does not make it the active one; `open_tab` does, the way clicking it in the window would, and is one step in the lab's undo history like any other op.

## Building with tabs

When one picture feeds several places, a Mask result or a UV chain is reused, or two branches are blended, a graph project wires it directly (reference/lab-nodes/graph.md). In a layer project, tabs do what a node graph does. A stage with a `stack` prop reads another tab's picture, so a tab is a node whose output can be wired into others:

| Stage | Reads a tab as |
|---|---|
| Input (`Source`) | A layer, blended over what is under it like any other. |
| Dissolve (`Map`, Source set to Tab) | What eats the image away, darkest first. |
| Mask (`Map`, Source set to Tab) | Where the image is kept, by brightness or coverage. |
| Scatter (`Source`, Shape set to Tab) | The shape it scatters. |
| Directional Blur (`Guide`, Source set to Tab) | The field it smears along. |

Build each part on a tab of its own and keep every tab short: a few stages that make one thing (the main shape, its erosion map, a ring, the sparks), named for what they make. Then one tab puts them together with Input stages and the stages that read a map. A single tab of twenty stages is hard for the user to follow and to change; the same look as five named tabs reads like the graph it is, and each part can be rendered on its own while you work on it.

- `add_tab` with a name for each part, then `add` with `tab` to fill it.
- `lab_node_render` takes `tab` to render a part in place without opening it, and `lab_node_export` takes `tab` to open it and export it. The open tab is what the window shows and what is exported by default: `open_tab` the tab that puts the parts together when you are done.
- A tab can read a tab that reads another; it cannot read itself, directly or around a loop.
- A tab read through a `stack` prop is drawn at the reading tab's size and shape. Its shapes stay round, but a wide tab reading a square one sees more of it at the sides than that tab's own preview shows, and a square tab reading a wide one sees only its middle. Scatter stamps the middle square of its Source.
- Every built-in stage draws in frame space (centered, 1.0 is the shorter side), so a circle stays round and noise cells stay square on any tab shape. A node you write with the lab_shader_ tools must do the same (vfx-forge skill, reference/shaders/overview.md, Space and units).

```json
{ "op": "settings", "type": "Frames", "fps": 30, "duration": 2 }
```
`type` is Sprite, Frames or Image.
`fps` is a whole number from 1 to 60, `duration` 0.05 to 60 seconds. `settings` sets the texture half's, the project clock; `timing` sets either half's, each left as it is when not given:

```json
{ "op": "timing", "half": "texture", "fps": 30, "duration": 2 }
```

A texture tab can keep a length of its own, for a loop shorter or longer than the rest (a 0.5 s noise loop beside a 2 s flash). Every tab plays at the project's `fps`; only the length is the tab's. `timing` with `tab` sets that tab's `duration`, starting from the project's, and `inherit` puts it back on the project's length. A tab takes no `fps`:

```json
{ "op": "timing", "half": "texture", "tab": "s2", "duration": 0.5 }
{ "op": "timing", "half": "texture", "tab": "s2", "inherit": true }
```

A tab with its own length renders, exports and goes onto emitters (`lab_texture`) over that length, at the project's rate. A tab it reads through a `stack` prop is sampled at the reader's rate, at the same second, repeating over its own length when that is the shorter clip; nodes that read the clip's time still run over the reader's clip. A mesh's Material card plays all its maps over the length of the tab it shows (its color map, else its first map), and a Texture card over its tab's. The mesh preview steps the maps at the texture's rate and the shape at the mesh's, each on its own, as the two flipbooks Studio gets do.

## Animating

A prop changes over the clip through its modifiers. Every stage in the catalog is still on its own; modifiers are what make the frames differ.

```json
{ "op": "animate", "key": "e1", "props": {
  "rotation": [{ "kind": "tween", "from": 0, "to": 360, "duration": 1 }],
  "size": [{ "kind": "delay", "wait": 0.25 }, { "kind": "tween", "to": 80, "duration": 0.5, "curve": "easeOut" }],
  "scale": null
} }
```

Each named prop's list replaces the modifiers it had; `null` or `[]` takes them away. Entries play one after another from the clip's first frame, and past the last one's end the value holds.

- `tween`: `to`, optional `from`, optional `duration` (seconds, or a percentage of the clip as a string, `"25%"`; without one it runs for the rest of the clip), optional `curve` (`"linear"`, `"easeIn"`, `"easeOut"`, `"easeInOut"`, or points as `[x, y]`, x from 0 to 1 in order), optional `fps` (a number: the tween moves in steps at that rate). Without `from` it starts from the prop's own value, or where the entry before it left off.
- `delay`: `wait` before the next entry, seconds or a percentage of the clip.
- `randomizer`: `from`, `to`, optional `weight` (a curve), optional `duration`. It draws once per clip, so a re-render draws the same value.

Endpoints are values of the prop's own type and held to its bounds: a `number` or `seed` within `min` and `max` (whole when the prop is), a `vector2` as `[x, y]`, a `Color3` as `[r, g, b]` from 0 to 1. A `curve` or `gradient` prop is animated in Studio's editors only; it reads back as `[{ "kind": "unsupported", "text": "..." }]`, and so does any entry the format cannot say. A `boolean`, `dropdown`, `stack` or `vector3` prop takes no modifiers.

The clip is `duration` seconds at `fps`, the tab's own when it keeps one: render frames across it (or `times`) to see the animation.

The answer is `{ "added": ["e3"], "tabs": ["s2"], "saved": { "id": "p4", "name": "Untitled project" } }`; `saved` is there only when the user's work was saved first (see reference/lab-nodes/saving.md).

## Rendering and exporting

`lab_node_render` takes `frames` (indices from 0) or `times` (seconds), at most 16, `size` (64 to 512) and `backdrop`. It answers `{ "frames": [{ "index": 0, "drawn": true }], "columns": 2, "backdrop": "dark" }` and the picture, tiled left to right and top to bottom. A frame that did not come back has `drawn: false` and a `problem` saying why.

The picture is opaque, so each frame is laid over `backdrop`: `dark` (the default) for white and light textures, `light` for dark ones, `checker`, or `alpha`, which draws each pixel's coverage as gray and is the clearest read of a shape and its soft edges. Never add a stage of your own just to see a texture against something.

To judge a texture against the part of a reference it will play, pass `reference` instead of `compare`: `{ "tree": "Workspace.BlackHole", "rect": [0.3, 0.3, 0.4, 0.4], "at": [0.4, 2] }`. `tree` is a pinned effect (or a container holding one), `rect` is the crop of its reference frame the texture is for, as fractions `{ x, y, width, height }`, and `at` is one to four effect times, each matched to the nearest reference frame within half a frame at the block's `fps` (1/60 s at 30 fps); a time with no frame that near is refused `bad_request`, naming the span the frames cover. Each rendered frame lands beside the crop of the frame its time in `at` picked (the clip's progress picks which, as with `compare`), fitted square, and answers `compare` as before plus `numbers: { render, reference }`, the reference's color and shape numbers read on the render as shown over the `backdrop` (so a texel counts by its alpha: pick the backdrop nearest the reference's background; `alpha` reads coverage; `dark` is not black, so against a reference shot on black `black_pct` and low brightness do not compare: the crop's background counts as black and the render's backdrop does not) and on the crop as drawn, without the bars that square it. `rect` is the same fractions of the frame a node's `rect` is in the effect file, and only the frames `at` picks are read. The frames are read at the tab's size, so a small `rect` is drawn up from few pixels and looks soft. Judge the texture by what the crop shows, not by the whole frame. It is refused with `compare`, on a wide tab, and as `reference_unavailable` when the tree pins no reference.

To judge a texture against an element of the pinned reference instead of a rectangle you give, pass `reference` as `{ "tree": "Workspace.BlackHole", "element": "lens", "at": [0.4] }`. `element` is the id of one of the reference block's `elements` (effect_reference lists them with their crops), and the crop is the element's own at each time in `at`, following its keyed rect when it has one; leave `at` out and the one time is the element's peak. An element with no `rect` of its own takes its crop from the Lab tab's analysis of the reference (what effect_reference reads), so one the analysis has not covered refuses `reference_unavailable`: `element lens has no crop yet: its proposals' crops come from the Lab tab's analysis (effect_reference)`. Give `rect` or `element`, never both (`bad_request`); the rest is as for `rect`. This form needs Studio's Asset Lab as the target too (`lab_target` with `editor: "plugin"`), like every `reference`.

To judge a texture against a reference sheet or a clip's frames that no effect pins, pass `reference` as `{ "path": "refs/flap/", "cycle": [3, 14] }` or `{ "path": "refs/flap.png", "grid": [4, 3] }`. Studio reads the path from the project folder `effect_sync` serves, through the sync it is connected to, so the sync must be running there (reference/effects/files.md); no effect file is needed. A path ending in `/`, or without an image extension, is a folder of frames numbered as a pinned reference's are (`0001.png`, `0002.png`, as `ffmpeg -i clip.mp4 -vf fps=12 refs/flap/%04d.png` writes them; one name before the numbers, no number twice), taken in number order (a name of one to three digits alone, which a pinned reference refuses, is a number here, since frames pair by position, not time); an image named `plate` (any extension) is left out, as a pinned folder's plate sits beside its frames, and any other image that is not a numbered frame is refused, as for a pinned reference. A `.png`, `.jpg` or `.jpeg` file in a subfolder is a still, or a sprite sheet cut by `grid` (`[columns, rows]`, at most 16 each) whose cells are its frames, row major. `cycle: [first, last]` names one loop of the reference by frame numbers from 1, inclusive (default: all of it), and tab frame k of N (the tab's frame count) sits beside reference frame (first - 1) + floor(k * C / N), C = last - first + 1: each frame beside the reference frame at the same point of the loop, and a still beside every frame. So a clip of one and a half wing flaps pairs with a one flap loop when `cycle` names the flap's frames. The answer is the pinned form's, `numbers` read on the whole reference frame as drawn; each frame's `target` is the reference frame it sits beside, from 0, and the answer's `compare` names the `path` and `cycle`. Only the frames a render pairs are fetched, read at the tab's size (a sheet's cells too). It is refused with `compare`, on a wide tab, as `reference_unavailable` when no sync is running, the path is not in the synced project, a folder is not one numbered run or an image does not decode, and as `bad_request` with both `tree` and `path`, with `grid` on a folder, or with a `cycle` past the reference's frame count (the message names the count). `lab_image_import` is not for this: it loads pictures into the web Lab tab, for an Image card or `lab_shader_render`'s `reference`, and Studio never reads their pixels. Both forms are read in Studio, so they need a Studio target: a web target refuses `reference` as `bad_request` (reference/lab-nodes/overview.md, lab_target).

`lab_node_export` takes `type` (Sprite: size 512, 1024 or 2048, the sheet's cap; Frames: size 256, 512, 1024 or 2048, each frame's side; Image: size 256, 512, 1024 or 2048, one frame taken at the texture's playhead frame, which the answer names as `frame`), and `name`. It answers `{ "row": "<id>", "rows": [{ "id": "<id>", "type": "flipbook" }], "name": "..." }` once the row is in the asset library, with `saved` when changing the document's type saved the user's work first. An export of a long clip at a large size can take more than the call's wait; it then answers `{ "rendering": true, "name": "..." }`, or, for a `both` whose shape has landed while its Material still renders, that row in `rows` beside `"rendering": true`. Do not start it again: call `lab_node_read` every half minute or so until `export.rendering` is false, and `export.rows` are the rows. The open tab is what is exported, or `tab` when named (it is opened first); an empty one is refused as `not_applicable`, and a tab that is not there as `not_found`. With `mesh_tab` instead, a `texture` export is that mesh tab's Texture card, a frame flipbook carrying its glow (read reference/lab-nodes/mesh.md, Exporting).

On a web target the export saves through Studio, as the web Lab's Save in Studio does, so VFX Forge must be open in a Studio signed in to the same account (`no_studio` otherwise). There `tab` is exported without being opened, the document's type is not changed, `replaces` is refused as `unavailable`, and the answer names `project: null` with `project_why` "a save from the web Lab links no layer project". A save still going after about 4.5 minutes answers `rendering: true` and carries on; its rows land in the library when done.

## lab_node_render

Each frame of a texture tab answers its footprint, read from alpha (or from brightness on an opaque, black-backed picture): `covered` (the share of pixels above half presence), mean and peak presence, `box` (the shape's width and height as shares of the frame), `detail` (edge per unit of presence; higher is busier), `grain` (the share of edge met going across: above 0.5 the shapes stand upright, below they lie flat), `pieces` (separate patches, specks left out) and `value` (the mean brightness of covered pixels). An emitter's Size and Brightness are tuned to the footprint, so match it before the shape. A tab that is not 1:1 is drawn at its own aspect, and its footprint is scored on each frame stretched square, so `box` keeps its meaning as shares of the frame.

`compare` names the target: `id`, a texture or flipbook row, or `asset`, an image's asset id; `columns` and `rows` cut it into a sheet's cells, overriding a row's own grid (a sheet the library does not know as one, or an asset, is one frame without them). Each frame is laid beside the target's frame at the same point of the clip, pair by pair, and answers `compare`: `match` (1 is the same presence pixel for pixel, 0 nothing shared), `overlap` (shared covered pixels over those either covers), `layout` (match on an 8x8 board: whether the mass sits in the same places), `stats` (how near the footprints are: covered, detail, box, pieces and grain) and the target's footprint. The answer's own `compare` holds the clip's scores, each frame weighed by how much it holds, and the mean overlap. Two wispy textures of one kind seldom line up pixel for pixel, so judge noise, fire and smoke by `stats` and `layout`, and shapes by `match`. A wide tab cannot be compared. `compare` needs a Studio target and its `screenshots` permission: a web target refuses it as `unavailable`, "compare needs a connected Studio to read the asset's pixels."

A texture tab plays over its own length when it keeps one, at the project's fps, and the answer's `clip` names the clip rendered (`frames`, `fps`, `duration`). A mesh tab's render is in vfx-forge skill, reference/lab-nodes/mesh.md, Looking at it.
