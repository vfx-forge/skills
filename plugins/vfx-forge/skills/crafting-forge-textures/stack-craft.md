# Building Asset Lab stacks that look painted

vfx-forge skill, reference/lab-nodes/overview.md and vfx-forge skill, reference/lab-nodes/document.md are the format of a layer project: tabs, entries, ops, modifiers; vfx-forge skill, reference/lab-nodes/graph.md is a graph project's. `lab_node_catalog` with `ids` is the truth about a stage's props. This file is the picture: which stages make a texture read, in what order, and what to look at. The stage rules hold in both kinds of project.

For a brief like "a stylized smoke puff flipbook, 4x4, a soft cauliflower puff that rolls and dissolves, lit edge on top, darker underside, grayscale, not a blurry noise blob", an unguided build reaches for Relight and Bevel, a noise on Multiply for tone, softness 22 on the lobes and a dissolve at softness 55, and renders as gray blobs with specular bumps and alpha under 0.5. The recipe below renders as flat lit tops, dark undersides, a crisp cauliflower and chunks tearing off.

## Layer or graph

Pick the kind before the first op (`lab_target` with `project: "new"` makes a layer project; add `type: "graph"` for a graph one):

- **Layer** when the texture is one chain per part: a stack on each tab, put together on a last tab. The recipe below is one.
- **Graph** when one picture feeds several places, a Mask result or a UV chain is reused, or two branches are blended (Blend, with its `mask` result for where they differ). A layer project does these with extra tabs and copies of cards; a graph wires them once.
- In a graph, a picture reused across the project's textures (a noise, an erosion map, a mask) goes in a tab of its own, with an output of kind `data` for a map. Every tab that needs it reads that output through a Tab Input. Each tab stays one part, named for what it makes, as in a layer project.
- Keep shared tabs short: every tab that reads one carries its cost, and anything Studio renders (a Save in Studio, a Lab value on an effect) takes at most 64 renders and 64 render steps (vfx-forge skill, reference/lab-nodes/graph.md, Render caps).

In a graph, card order becomes wires: a node draws over what is wired into its `in`, a UV chain goes into a generator's `uv` input, and a map goes into a side input (Dissolve's `erode_map`, Mask's `mask_map`). Set the choice that reads it too: Dissolve's or Mask's `source` to `"Tab"`, or the map is ignored.

## Order of work

1. **New project, settings first.** `lab_target` with `project: "new"` and a `name`: a project of your own, saved as a row at once, beside whatever the user has open. In a layer project, `settings`: Sprite for a ParticleEmitter grid (4 frames 2x2, 16 frames 4x4, 64 frames 8x8: `fps * duration` must equal that), Frames for the plugin's frame rows. A graph project has no `settings` op: a new one plays at 24 fps for 1 s, only the user changes that (in the web Lab's preview), so read `texture` from `lab_graph_read`, and each output takes its length from `set_output` `timing` at that fps (16 frames at 24 fps is `{ "duration": 0.667 }`).
2. **One tab per part**, named for what it makes: `Puff` (silhouette and tones), `Erosion` (the dissolve map, kind `data`), `Smoke` (the composite the sheet exports). Render a part alone with `tab` while building it. The composite's Input stage reads the part tab; Dissolve and Mask read a map tab through `source: "Tab"`.
3. **Silhouette alone first.** Render it on `backdrop: "alpha"`. It must read as the thing with no shading: lobes, licks, spikes, a crescent. Fix the silhouette before adding anything.
4. **Then tones, then motion, then the dissolve**, rendering six frames across the clip on `dark` after each step, two on `alpha`.
5. **Export** with `tab` set to the composite (on a graph project, `output` set to its output's id), at 2048.

## Stage rules

- **UV stages warp the generator directly AFTER them**, and only that one: a second generator further down needs its own UV chain in front of it. Put `uv-twirl` (roll) and `uv-noise-displace` (organic edge, `Curl`, strength 5 to 12 at scale 150 to 250) before the generator they should bend. Strength over 20 smears a shape into streaks.
- **Warp the detail inside a fixed edge, never the silhouette**: the base, the ends and the cell margin stay still and flame tips move more than bases; mix a fine squiggle with a slower, larger wander. Where the stage takes no mask, put an undisplaced base under a Linear `mask`. After any rotate, stretch, warp or blur of a wrapping texture, render it tiled 2x2: no seam line.
- **Silhouettes come from shape generators with low softness**: `puffs` (count 6 to 10, merge 20 to 35, size_variation 50, softness 4 to 8) for smoke; `rays` and `star` for hits and glints; `crescent` for crescents and slashes; `arc` (Taper) for rings and tapered sweeps. Softness 0 to 8. A soft silhouette is a soft texture whatever follows.
- **Tones from Cel Shade, not lighting.** `cel-shade` (Three tones, bevel 12 to 16, light_angle -90 for light from above, elevation 40, shadow about 40, mid about 70, light 100, rim 2 to 4) shades the silhouette into flat lit tops and dark undersides, which is what painted smoke, clouds and slime are. `relight` and `bevel` make glossy photoreal bumps and specular dots: realistic work only, and even then with low specular.
- **A gradient down the form** is `colorize` with `source: "Down"` (or `Radius`) on `Multiply` with `keep_alpha: true`: white at the top to 0.55 at the bottom darkens the underside without touching alpha.
- **Never add tone with a noise on Multiply.** A generator blended Multiply over the chain multiplies alpha as well as color, so the "tone" is a hole in the coverage: the alpha backdrop goes gray inside, and an Outline on Alpha traces contours through the body. When something has eaten alpha, `levels` with `channel: "Alpha"`, input_low 0, input_high 30 to 40 hardens it back to 1 inside while keeping the edge.
- **Depth Shade for a surface, Cel Shade for a form.** `depth-shade` shades the image above as a height (`source` Luma or Alpha), with no light direction: `mode` Occlusion darkens where the ground around a pixel stands higher (the cracks between lava crust, the gaps between rocks), Curvature darkens hollows and brightens ridges (rock, bark, carved stone), Cavity darkens only the creases. Put it on the height picture (a noise, `cellular`, a Flow Erode map) before `colorize`; `output: "Mask"` gives the shading alone as a map. A stylized lit top is still Cel Shade's.
- **Pieces gives every island its own value.** `pieces` gives each separate piece of the image above (`source` Alpha or Luma) a random gray, color or ramp. Feed it a picture already cut into islands: `cell-edges` with its own `invert` on draws the cells as alpha, so `pieces` takes `source: "Alpha"` (a separate `invert` card defaults to Color and leaves alpha as it was). Then `colorize` by Luma. As an erosion map each piece holds one value, so a dissolve takes whole shards one at a time. For shatter, cracked ground, stained glass and debris.
- **Profile draws a silhouette from a noise.** `profile` reads one row of the image above as heights and draws it as a Line, a flat Fill or a Ramp. Over a noise whose `evolution` is tweened it makes flame tongues that rise and change; a horizontal `uv-scroll` before the noise makes them travel; under Tiling Horizontal its two ends meet.
- **Soft Light, Hard Light, Linear Light and Divide act on color, not coverage.** The three Lights leave the image above as it is where the card is 50% gray, lighten it where the card is lighter and darken it where darker (Soft Light gently, Linear Light the most); Divide brightens it where the card is dark. A generator draws white with its value in alpha, so it only lightens there: give it gray tones first (`colorize` by Luma) when it should darken.
- **Posterize** (`source: "Luma"`, steps 3 to 4, softness 5 to 10, channel Color) flattens a continuous shade into bands when Cel Shade is not the right light. Hard cel first, then a dither only if banding shows.
- **A lit edge** is `outline` (source Alpha, position Inside, width 1 to 2, white, `blend_mode: "Screen"`, mix 60 to 80, keep_source) or `edge-sweep` for a burning front. `glow` only on something that will be additive.
- **Equalize a map before it drives a dissolve.** A noise's values bunch in the middle, so a threshold sweeping through it eats nothing, then everything at once. A Dissolve whose `source` is Noise evens out its own noise; a Tab map is read as it is. `auto-level` and `levels` only stretch the range and leave the bunch: equalize with a `curve-map` S-curve on the map, steep through the middle, or the inverse curve on the dissolve `amount` (as the recipe below does). Check by sweeping: at 25, 50 and 75% of the sweep the footprint's `covered` is near 75, 50 and 25% of where it started. Size the erosion noise to the chunks that should fall off; much finer than the shape tears it into specks.
- **Pan a noise through a UV stage, never by animating the generator's `position`.** `uv-scroll` (direction, distance tweened) before the generator moves the finished pattern; a tweened `position` on a tiling noise regenerates the lattice and the sheet swims.
- **Tight on one side, soft on the other**: a `mask` (Linear, rotation toward the soft side, feather 30 to 60) over the shape, so a lick or a slash has a hard lead edge and a dissolving trail.
- **Dissolve from a map tab**: `dissolve` with `source: "Tab"`, `erode_map` the Erosion tab (a `gradient-noise` at scale 100 to 140, detail 2, its evolution tweened a little), edge_width 2 to 4, edge_brightness 120 to 140, softness 10 to 20. Low softness eats chunks with a lit edge; softness over 40 thins the whole alpha into mist. `direction: "OutsideIn"` with a Noise source for smoke that burns from the rim. Let the erosion follow the shape's own density (`OutsideIn`, or the map minus the shape's alpha), so thin, low-alpha parts go first and the core last.
- **A burn edge in a hue other than the body's** cannot come from one gray sheet and one Color. Draw the band alone on a tab of its own: the same shape and the same Dissolve (map, `amount` and its motion) with `draw: "Edge only"`, for a sibling emitter at LightEmission 1 in the hot hue over the body at 0, both with fixed Rotation, Size and Speed about 0 so they line up; or bake the color.
- **Motion by modifiers**: the generator's `size` tweened easeOut (a puff grows fast then slows), `uv-twirl` `angle` tweened 0 to 40 or 60 (the roll), each noise's `evolution` tweened 30 to 60 over the clip (the interior boils; one lap of EvolutionRange 100 crosses two cells, so keep tweens short or the texture churns), the dissolve `amount` held by a `delay` then tweened to 100 easeIn so the sheet ends nearly empty. A randomizer draws once per clip, not per frame. Inside an animated sheet, move two noise samples about 2x apart in scale, at 1.5 to 2.5x different speeds or directions (each with its own `uv-scroll`), under a fixed silhouette mask; the second drives the threshold, the dissolve map or the tone, never a Multiply over the shape. One pan reads as a sliding sheet.
- **Ease the motion inside the sheet.** A OneShot sheet plays its cells evenly over each particle's life, so the ease lives in the tweens' `curve` (families.md, Flipbooks): `easeOut` on a growth snaps it out in the first frames and spends the rest settling; points such as `[[0, 0], [0.5, 0.38], [1, 1]]` start a dissolve gently. Tweens that belong to one move share one curve, or the parts drift out of step.
- **Pull detail out of a soft picture with a high pass.** A soft smoke or cloud picture (an Image card from `lab_image_import`, a blurry render, a soft noise) reads as mush because its broad gradients bury the detail. `sharpen` is the unsharp mask: `radius` (1 to 4 px of the render) picks how fine the lifted detail is, `amount` how much. For broader detail, or to cut the detail into the coverage, write the high pass as a node (`shader-craft.md`, High pass).
- **Grayscale, unless the shape is pale inside and a saturated hue at its rim at the same moment** (fire, energy, plasma, a hot slash, an orb, a burn edge in another hue): then bake it, `colorize` by Luma with a clamped 3 to 5 stop ramp over a three-zone gray (families.md, Fire), or a burn edge as its own tab (above). Otherwise no Tint, Colorize ramps in grays, and color is Studio's.

## Recipe: stylized smoke puff, 4x4

Three tabs. Keys are what `new` plus these ops produced; `add_tab` answers its tab keys, so create the tabs in one call and fill them in the next.

```json
[{ "op": "settings", "type": "Sprite", "fps": 16, "duration": 1 },
 { "op": "rename_tab", "tab": "s1", "name": "Smoke" },
 { "op": "add_tab", "name": "Puff", "kind": "color" },
 { "op": "add_tab", "name": "Erosion", "kind": "data" }]
```

Puff tab (`s2`), in order:

```json
[{ "op": "add", "stage": "uv-twirl", "tab": "s2", "props": { "radius": 130, "angle": 0 } },
 { "op": "add", "stage": "uv-noise-displace", "tab": "s2", "props": { "strength": 8, "scale": 180, "mode": "Curl", "detail": 2, "roughness": 45, "seed": 4 } },
 { "op": "add", "stage": "puffs", "tab": "s2", "props": { "size": 55, "count": 8, "puff_size": 52, "size_variation": 45, "merge": 25, "softness": 6, "seed": 7 } },
 { "op": "add", "stage": "dissolve", "tab": "s2", "props": { "source": "Tab", "erode_map": "s3", "amount": 0, "edge_width": 2, "edge_colour": [1, 1, 1], "edge_brightness": 115, "softness": 15 } },
 { "op": "add", "stage": "cel-shade", "tab": "s2", "props": { "tones": "Three", "threshold": 50, "bevel": 10, "light_angle": -90, "elevation": 40, "shadow": 34, "mid": 70, "light": 100, "balance": 30, "softness": 3, "rim": 5, "rim_brightness": 140 } },
 { "op": "add", "stage": "levels", "tab": "s2", "props": { "channel": "Alpha", "input_low": 0, "input_high": 35, "gamma": 50 } },
 { "op": "add", "stage": "colorize", "tab": "s2", "props": { "source": "Down", "blend_mode": "Multiply", "keep_alpha": true, "ramp": [{ "time": 0, "r": 1, "g": 1, "b": 1, "a": 1 }, { "time": 1, "r": 0.55, "g": 0.55, "b": 0.55, "a": 1 }] } }]
```

Erosion tab (`s3`): one `gradient-noise` (`scale` 95, `detail` 3, `roughness` 45, `contrast` 100, `seed` 21). Its histogram decides when the dissolve starts eating: at contrast 120 nothing opens until frame 12 and then the whole puff goes at once; at 100, with the curve below, chunks go from frame 6 to 9 on.

The dissolve sits on the Puff tab BEFORE the cel shade, so each torn fragment is shaded as a form of its own (lit top, dark underside). A dissolve on the composite after shading cuts pieces out of one shading, which reads as cut-outs.

Smoke tab (`s1`), the composite:

```json
[{ "op": "add", "stage": "input", "tab": "s1", "props": { "source": "s2" } },
 { "op": "add", "stage": "outline", "tab": "s1", "props": { "source": "Alpha", "threshold": 50, "width": 1.5, "position": "Inside", "line_colour": [1, 1, 1], "keep_source": true, "blend_mode": "Screen", "mix": 35 } }]
```

`outline` cannot be directed: at mix 70 it rims the dark underside too and fights the light from above. Keep it at 30 to 40 and let the cel shade's `rim` carry the lit top.

Motion (keys from the adds, in the order above: twirl, displace, puffs, dissolve on `s2`; the erosion noise on `s3`). A tween's `curve` may be points `[[x, y], ...]`; a dissolve wants one that starts gently and ends fully, which no named curve gives:

```json
[{ "op": "animate", "key": "<twirl>", "props": { "angle": [{ "kind": "tween", "from": 0, "to": 50, "duration": 1, "curve": "linear" }] } },
 { "op": "animate", "key": "<displace>", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 60, "duration": 1, "curve": "linear" }] } },
 { "op": "animate", "key": "<puffs>", "props": { "size": [{ "kind": "tween", "from": 42, "to": 80, "duration": 1, "curve": "easeOut" }], "position": [{ "kind": "tween", "from": [0, 6], "to": [0, -5], "duration": 1, "curve": "easeOut" }] } },
 { "op": "animate", "key": "<erosion noise>", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 30, "duration": 1, "curve": "linear" }] } },
 { "op": "animate", "key": "<dissolve>", "props": { "amount": [{ "kind": "delay", "wait": 0.25 }, { "kind": "tween", "from": 0, "to": 100, "duration": 0.75, "curve": [[0, 0], [0.5, 0.38], [1, 1]] }] } }]
```

As a graph project the puff is two tabs: Erosion (Gradient Noise into a `data` output) and Puff (Twirl into Noise Displace into the Puffs node's `uv`; Puffs into Dissolve's `in`, a Tab Input of Erosion's output into its `erode_map` with `source: "Tab"`; then Cel Shade, Levels, Colorize and Outline in a row into the output; vfx-forge skill, reference/lab-nodes/graph.md builds the start of it). A new graph project plays at 24 fps and no op changes that, so read `texture` from `lab_graph_read` and retime: both outputs take `set_output` `timing: { "duration": 0.667 }` (16 frames at 24 fps), and every seconds value in the motion is scaled by 2/3 (tweens of 1 s become 0.667, the dissolve's `delay` 0.167 and its tween 0.5). Left at 1 s, the sheet ends two thirds of the way through the motion and the dissolve never clears the puff.

What the layer recipe renders (frames 0, 3, 6, 9, 12, 15 on dark): a small puff, a lobed cauliflower with flat lit tops and a darker underside growing, rising and turning, chunks with their own lit tops breaking off from frame 9, scattered fragments at 12, nothing at 15. Tune: `bevel` 8 to 16 (narrow hugs each lobe as a crescent, wide spreads bands across the body), `shadow` lower for a deeper underside, `merge` up for a rounder cloud, the dissolve `softness` up to 25 for dust rather than smoke. The `puffs` `seed` decides the silhouette more than count, merge or puff_size do: try four or five seeds on the alpha backdrop before touching the numbers.

The same skeleton for other sheets:

| Sheet | Puff tab becomes | Composite adds |
|---|---|---|
| Fire tongue loop | `streak-noise` (Linear, stretch 80, twist 0) under a `mask` (Vertical, feather) that narrows upward, `threshold` Core and fringe for licks, evolution tweened one whole lap | `colorize` by Luma with a fire ramp only if color is wanted; else grayscale |
| Impact burst | `rays` (count 10 to 16, needle, length and width variation 70) over a `circle` core with `radial-gradient` falloff; `arc` ring on its own tab | `repeat` off; Progress by tweening `rays` `ray_length` and `arc` `radius` with the ring outrunning |
| Shockwave ring | `arc` sweep 360 with `roughen-edges` (Distance mode, border 4 to 8, Ridged) on the inner side via a second masked copy | `ramp` Radial on Alpha fading inward |
| Slash | `crescent` (CutOffset 30 to 45), or `arc` with a Taper for a sweep that thins to a point | `directional-blur` Spin, short, at the trail only |
| Flat flame tongues | `profile` (Fill, softness low) over a `gradient-noise` whose evolution is tweened one whole lap, with a horizontal `uv-scroll` before the noise | `outline` thin, Inside, for a slight edge; one flat fill, no cel bands |
| Shatter or cracked ground | `cell-edges` with `invert` on, then `pieces` (`source: "Alpha"`, Gray) | `colorize` by Luma; or the Pieces tab as the erosion map of a `dissolve`, so shards go one at a time |
| Debris chips (variety sheet) | `cell-edges` (`invert` on, a large `scale` so a few cells fill the frame) under a Round `mask`, then `pieces` (`source: "Alpha"`) and `depth-shade` Curvature; the `seed`s tweened 1 to 17 over 16 frames, so every frame is another chip | `colorize` by Luma; play it Loop at `FlipbookFramerate` near 0 with StartRandom |
| Spark sheet | `scatter` (Random, Dot or Sliver, count 1 to 3, size 8, brightness variation) | nothing; keep the frame mostly empty |

Render each of these builds and judge it as above before you call it done.

## Common mistakes

| Mistake | What you see | Fix |
|---|---|---|
| Puffs softness 20+, dissolve softness 50+ | a blur that thins into mist | softness under 8 on the shape, 10 to 20 on the dissolve |
| UV stage after the generator | no visible effect | UV stages first; in a graph, the UV chain into the generator's `uv` |
| A map wired into Dissolve's `erode_map` or Mask's `mask_map` in a graph, `source` left as it was | the map does nothing | set `source` to `"Tab"` on the same node |
| One noise built again on every tab that needs it, in a graph | the copies drift apart as one is tuned and the others are not | one tab for the noise, Tab Inputs read its output |
| Stacked extra stages to fake a falloff or remap | more cards, the same shape | `set` the curve prop itself: points `[[x, y], ...]` from x 0 to x 1, `{ "at", "in", "out" }` for a smooth point; read it first to change a drawn one |
| Threshold on a noise generator's output | nothing changes | noise draws white with its value in alpha: set the threshold's channel to Alpha |
| Threshold alone to cut shapes | edges keep their soft source alpha | follow it with Levels on Alpha |
| A large `scale` for fine detail | one big cell, one wipe (Cell Edges at 300, Dissolve at 450) | `scale` is feature size: lower it for finer detail |
| Dissolve or Threshold to break fire or a splash apart | round leopard-spot holes, one blob left in the middle | `flow-erode` (Flow Erode, built in, in the Color group): tears along a direction, pieces drift apart; Direction, Stretch, Turbulence and Lead shape it, Progress tweened over the clip; for a clip that loops, tween Evolution 0 to 100 with Speed above 0 instead of Drift. Fade thins each piece toward its tears and Breakup splits late pieces into many; put Colorize AFTER it so the fade becomes tone, or every survivor is one flat slab |
| 4x4 and 8x8 sheets in one project on the project clock | half the tabs play at the wrong speed | every tab plays at the project's fps and keeps only a length of its own: `{ "op": "timing", "half": "texture", "tab": "s2", "duration": 4 }` (a 4x4 tab at 16 fps runs 1 s, an 8x8 tab 4 s); `inherit: true` puts it back. A tab another tab reads is sampled at the reader's second and repeats over its own length; a Material or Texture card plays over the length of the tab it shows. In a graph, `set_output` with `timing: { duration }` (`null` puts it back) |
