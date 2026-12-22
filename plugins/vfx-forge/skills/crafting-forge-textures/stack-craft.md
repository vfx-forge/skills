# Which stage does what

For a stack that has no recipe, or one that renders soft, gray or still. The rules hold in layer and graph projects. A stage's props come from `lab_node_catalog` with `ids`.

## Silhouette

- **A UV stage warps only the next stage that draws** (a generator, an effect or an Input), so it goes before it; a second generator needs a UV chain of its own. In a graph it goes into the generator's `uv`.
- `uv-noise-displace` (`mode` Curl, strength 5 to 12, scale 150 to 250) makes an edge organic. Over 20 it smears the shape into streaks.
- Silhouettes come from shape generators at softness 0 to 8: `puffs` (count 6 to 10, merge 20 to 35, size_variation 50) for smoke, `rays` and `star` for hits, `crescent` or `arc` with a Taper for slashes, `droplet` for flames, `polygon` for chips.
- Warp the detail inside a fixed edge: the base, the ends and the cell margin hold still, flame tips move more than bases.
- **Multiply never cuts a shape.** A white noise on Multiply changes nothing inside a white shape and draws itself outside it. Cut with `mask` (`source: "Tab"`, `mask_map`, `channel: "Alpha"`); add tone with `cel-shade` or `colorize`. To harden soft alpha: `levels` with `channel: "Alpha"`, `input_low: 0` and `input_high` 30 to 40. A new Levels starts at `input_low` 20, which eats soft edges.
- `threshold` on a generator's output reads `source: "Alpha"`, since a generator draws white with its value in alpha. Follow it with `levels` on Alpha for a hard edge.
- `profile` (`draw: "Fill"`) draws a silhouette from one row of a noise; a tweened `evolution` makes its tongues rise.

## Tones

- **Painted forms:** `cel-shade` (Three tones, bevel 8 to 16, light_angle -90 for light from above, elevation 40, shadow 34 to 40, mid 70, light 100, rim 2 to 5). `relight` and `bevel` make glossy bumps: realistic work, or a hard chip.
- **Down the form:** `colorize` with `source: "Down"` on Multiply with `keep_alpha: true`, white to 0.55.
- **Surfaces:** `depth-shade` on a height picture, before `colorize`: Occlusion for the cracks between crust, Curvature for rock and bark, Cavity for creases only.
- **Islands:** `pieces` gives every separate piece its own gray. As an erosion map it takes whole shards one at a time.
- **Bands:** `posterize` with `source: "Luma"`, 3 to 4 steps.
- **A lit edge:** `outline` (source Alpha, Inside, width 1 to 2, white, Screen, mix 30 to 40, `keep_source`). It rims the dark side too, so let `cel-shade`'s `rim` carry a light from above. `glow` only on what will be additive.
- **Detail out of a soft picture:** `sharpen`, its `radius` the size of the detail.

## Dissolves and tears

- A Dissolve whose `source` is Noise evens out its own noise. A map from a tab (`source: "Tab"`, `erode_map`) is read as it is, and its values bunch in the middle: nothing goes, then everything at once. Give the `amount` tween a curve that starts gently (`[[0, 0], [0.5, 0.38], [1, 1]]`), and check that `covered` falls steadily over the sweep.
- **Dissolve before shading,** so each torn piece gets a lit top of its own. After it, the cut reads as a stencil.
- softness 10 to 20 with `edge_width` 2 to 4 (set `edge_colour` white: it starts orange) eats chunks with a lit edge; over 40 the whole alpha thins into mist.
- `direction: "OutsideIn"` runs from the frame's rim. To eat a shape from its own edge use `edge-sweep`.
- Fire and splashes tear with `flow-erode`, which pulls pieces apart along a direction; a Dissolve leaves round holes. Put `colorize` after it.
- Size the erosion noise to the chunks that should fall off. `scale` is feature size: lower is finer.
- A burn edge in another hue is its own tab (the same shape and Dissolve with `draw: "Edge only"`) for a sibling emitter at LightEmission 1, both with fixed Rotation and Size so they line up.

## Motion

- Tween the generator's `size` easeOut, `uv-twirl` `angle` 0 to 50 for a roll, a noise's `evolution` 30 to 60 over the clip. A loop tweens `evolution` 0 to 100, one whole lap.
- **The ease lives in the tweens,** since a sheet plays its cells evenly over a particle's life. Tweens of one move share one curve.
- Two noises about 2x apart in scale, moving at 1.5 to 2.5x different speeds under a fixed silhouette, read as flow. One pan reads as a sliding sheet.
- Pan a noise with `uv-scroll` in front of it. A tweened `position` on a tiling noise swims.
- A randomizer draws once per clip, not per frame.
- Every tab plays at the project's fps and may have its own length: `{ "op": "timing", "half": "texture", "tab": "s2", "duration": 4 }`.

## In a graph project

Card order becomes wires: a node draws over what is wired into its `in`, a map goes into a side input, and the node's `source` still has to say `"Tab"` or the map is ignored. A picture several tabs need goes in a tab of its own, read through a Tab Input. A new graph plays at 24 fps and no op changes that: read `texture` from `lab_graph_read`, give each output its length with `set_output` `timing` (16 frames is 0.667 s), and scale every tween's seconds to it, or the sheet ends before the motion does.

## When it looks wrong

| What you see | Change |
|---|---|
| A blur that thins into mist | shape softness under 8, dissolve softness 10 to 20 |
| Gray inside on the alpha backdrop | a soft generator or mask left alpha low: `levels` on Alpha, `input_low: 0`, `input_high` 30 to 40 |
| A UV stage does nothing | it sits after the generator |
| A map does nothing | set `source` to `"Tab"` |
| One big cell, one wipe | lower `scale` |
| A seam where it tiles | the tab's `tiling`, not a mask; check a render tiled 2x2 |
| The same shape in every frame | something has to travel: a scroll, a threshold that rises, pieces that drift |
| More cards, no change | set the curve prop itself: points `[[x, y], ...]`, or `{ "at", "in", "out" }` for a smooth one |
