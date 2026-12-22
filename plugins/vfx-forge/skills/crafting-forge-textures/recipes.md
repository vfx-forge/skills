# Texture recipes

Each is the `ops` of one `lab_node_edit` call on a fresh layer project (`lab_target`, `project: "new"`), whose tab `s1` is empty: new tabs are `s2`, `s3` and so on, new entries `e1`, `e2` in the order added. In a project that already holds something, use the keys it answers. Names here are prop keys; a card's label can differ (`ramp` is Beam Profile, `repeat` is Echo).

`s1` is the tab to render, name in the effect file and export. A sheet here is 4x4: 16 frames at 16 fps, 1 s. 2x2 is 4 frames, 8x8 is 64: `fps` x `duration` equals the count, and the tweens' seconds scale with it. A still takes `{ "op": "settings", "type": "Image" }` first.

After the first render, tune in this order: `seed` (try four, it decides the silhouette), size, softness, then the rest. An op naming a prop the stage lacks refuses the whole call; `lab_node_catalog` with `ids` lists them.

## Smoke puff, stylized (sheet)

A lobed puff with flat lit tops and dark undersides, growing and turning; from frame 9 chunks with their own lit tops break off, and frame 15 is empty. The dissolve sits before the shade, so each torn piece is shaded as a form of its own.

```json
[{ "op": "settings", "type": "Sprite", "fps": 16, "duration": 1 },
 { "op": "rename_tab", "tab": "s1", "name": "Smoke" },
 { "op": "add_tab", "name": "Puff", "kind": "color" },
 { "op": "add_tab", "name": "Erosion", "kind": "data" },
 { "op": "add", "tab": "s2", "stage": "uv-twirl", "props": { "radius": 130, "angle": 0 } },
 { "op": "add", "tab": "s2", "stage": "uv-noise-displace", "props": { "strength": 8, "scale": 180, "mode": "Curl", "detail": 2, "roughness": 45, "seed": 4 } },
 { "op": "add", "tab": "s2", "stage": "puffs", "props": { "size": 55, "count": 8, "puff_size": 52, "size_variation": 45, "merge": 25, "softness": 6, "seed": 7 } },
 { "op": "add", "tab": "s2", "stage": "dissolve", "props": { "source": "Tab", "erode_map": "s3", "amount": 0, "edge_width": 2, "edge_colour": [1, 1, 1], "edge_brightness": 115, "softness": 15 } },
 { "op": "add", "tab": "s2", "stage": "cel-shade", "props": { "tones": "Three", "threshold": 50, "bevel": 10, "light_angle": -90, "elevation": 40, "shadow": 34, "mid": 70, "light": 100, "balance": 30, "softness": 3, "rim": 5, "rim_brightness": 140 } },
 { "op": "add", "tab": "s2", "stage": "levels", "props": { "channel": "Alpha", "input_low": 0, "input_high": 35, "gamma": 50 } },
 { "op": "add", "tab": "s2", "stage": "colorize", "props": { "source": "Down", "blend_mode": "Multiply", "keep_alpha": true, "ramp": [{ "time": 0, "r": 1, "g": 1, "b": 1, "a": 1 }, { "time": 1, "r": 0.55, "g": 0.55, "b": 0.55, "a": 1 }] } },
 { "op": "add", "tab": "s3", "stage": "gradient-noise", "props": { "scale": 95, "detail": 3, "roughness": 45, "contrast": 100, "seed": 21 } },
 { "op": "add", "tab": "s1", "stage": "input", "props": { "source": "s2" } },
 { "op": "add", "tab": "s1", "stage": "outline", "props": { "source": "Alpha", "threshold": 50, "width": 1.5, "position": "Inside", "line_colour": [1, 1, 1], "keep_source": true, "blend_mode": "Screen", "mix": 35 } },
 { "op": "animate", "key": "e1", "props": { "angle": [{ "kind": "tween", "from": 0, "to": 50, "duration": 1 }] } },
 { "op": "animate", "key": "e2", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 60, "duration": 1 }] } },
 { "op": "animate", "key": "e3", "props": { "size": [{ "kind": "tween", "from": 42, "to": 80, "duration": 1, "curve": "easeOut" }], "position": [{ "kind": "tween", "from": [0, 6], "to": [0, -5], "duration": 1, "curve": "easeOut" }] } },
 { "op": "animate", "key": "e8", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 30, "duration": 1 }] } },
 { "op": "animate", "key": "e4", "props": { "amount": [{ "kind": "delay", "wait": 0.25 }, { "kind": "tween", "from": 0, "to": 100, "duration": 0.75, "curve": [[0, 0], [0.5, 0.38], [1, 1]] }] } }]
```

Tune: `bevel` 8 to 16 (narrow hugs each lobe), `shadow` lower for a deeper underside, `merge` up for a rounder cloud, the dissolve's `softness` up to 25 for dust. At `contrast` 120 the erosion map eats nothing until frame 12, then everything at once.

## Smoke or dust, realistic (sheet)

A soft cloud with folds inside that grows, opens and crumbles away. The shape is a mask; the detail is the noise under it.

```json
[{ "op": "settings", "type": "Sprite", "fps": 16, "duration": 1 },
 { "op": "rename_tab", "tab": "s1", "name": "Smoke" },
 { "op": "add_tab", "name": "Shape", "kind": "color" },
 { "op": "add", "tab": "s2", "stage": "uv-noise-displace", "props": { "strength": 12, "scale": 120, "detail": 4, "roughness": 55, "seed": 3, "mode": "Curl" } },
 { "op": "add", "tab": "s2", "stage": "puffs", "props": { "size": 80, "count": 9, "puff_size": 60, "size_variation": 50, "merge": 60, "softness": 70, "seed": 7 } },
 { "op": "add", "tab": "s1", "stage": "gradient-noise", "props": { "scale": 110, "detail": 6, "roughness": 55, "contrast": 110, "warp": 35, "seed": 4 } },
 { "op": "add", "tab": "s1", "stage": "mask", "props": { "source": "Tab", "mask_map": "s2", "channel": "Alpha" } },
 { "op": "add", "tab": "s1", "stage": "levels", "props": { "channel": "Alpha", "input_low": 0, "input_high": 40 } },
 { "op": "add", "tab": "s1", "stage": "dissolve", "props": { "amount": 0, "scale": 60, "detail": 4, "edge_width": 0, "softness": 60, "seed": 2 } },
 { "op": "animate", "key": "e1", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 30, "duration": 1 }] } },
 { "op": "animate", "key": "e2", "props": { "size": [{ "kind": "tween", "from": 62, "to": 88, "duration": 1, "curve": "easeOut" }] } },
 { "op": "animate", "key": "e3", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 40, "duration": 1 }] } },
 { "op": "animate", "key": "e6", "props": { "amount": [{ "kind": "delay", "wait": 0.2 }, { "kind": "tween", "from": 0, "to": 100, "duration": 0.8 }] } }]
```

## Flame (looping sheet)

A soft body with streaked tongues licking out of it, grayscale. The streaks' `flow` is the rise: further below 0 is faster, whole numbers loop. For baked color add `colorize` (`source: "Luma"`, a fire ramp) at the end of `s1`.

```json
[{ "op": "settings", "type": "Sprite", "fps": 16, "duration": 1 },
 { "op": "rename_tab", "tab": "s1", "name": "Flame" },
 { "op": "add_tab", "name": "Shape", "kind": "color" },
 { "op": "add_tab", "name": "Tongues", "kind": "color" },
 { "op": "add_tab", "name": "Body", "kind": "color" },
 { "op": "add", "tab": "s2", "stage": "uv-noise-displace", "props": { "strength": 5, "scale": 90, "detail": 2, "roughness": 40, "seed": 2, "mode": "Curl" } },
 { "op": "add", "tab": "s2", "stage": "droplet", "props": { "size": 80, "sharpness": 70, "softness": 60, "position": [0, -5] } },
 { "op": "add", "tab": "s3", "stage": "uv-noise-displace", "props": { "strength": 8, "scale": 100, "detail": 2, "roughness": 40, "seed": 1, "mode": "Curl" } },
 { "op": "add", "tab": "s3", "stage": "streak-noise", "props": { "spread_over": "Linear", "scale": 45, "stretch": 55, "contrast": 160, "detail": 2, "flow": -2, "seed": 1 } },
 { "op": "add", "tab": "s3", "stage": "mask", "props": { "source": "Tab", "mask_map": "s2", "channel": "Alpha" } },
 { "op": "add", "tab": "s3", "stage": "threshold", "props": { "level": 50, "softness": 30, "source": "Alpha" } },
 { "op": "add", "tab": "s4", "stage": "uv-noise-displace", "props": { "strength": 4, "scale": 120, "detail": 2, "roughness": 40, "seed": 1, "mode": "Curl" } },
 { "op": "add", "tab": "s4", "stage": "droplet", "props": { "size": 60, "sharpness": 75, "softness": 45, "position": [0, 12] } },
 { "op": "add", "tab": "s1", "stage": "input", "props": { "source": "s4" } },
 { "op": "add", "tab": "s1", "stage": "input", "props": { "source": "s3", "blend_mode": "Lighten" } },
 { "op": "add", "tab": "s1", "stage": "blur", "props": { "radius": 1.5 } },
 { "op": "animate", "key": "e1", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 100, "duration": 1 }] } },
 { "op": "animate", "key": "e4", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 100, "duration": 1 }] } },
 { "op": "animate", "key": "e7", "props": { "evolution": [{ "kind": "tween", "from": 0, "to": 100, "duration": 1 }] } }]
```

## Shockwave ring

A hard leading edge with a long soft trail behind it. Still, for an emitter that grows it by Size; as a sheet, tween the `ramp`'s `offset`, and the edge keeps its width while the ring grows.

```json
[{ "op": "settings", "type": "Image" },
 { "op": "add", "tab": "s1", "stage": "fill", "props": { "colour": [1, 1, 1] } },
 { "op": "add", "tab": "s1", "stage": "uv-noise-displace", "props": { "strength": 3, "scale": 50 } },
 { "op": "add", "tab": "s1", "stage": "ramp", "props": { "axis": "Radial", "radial_from": "Middle", "width": 16, "offset": 30, "profile": [{ "at": [0, 0], "out": [0.3, 0.05] }, { "at": [0.86, 1], "in": [0.66, 1] }, [1, 0]] } }]
```

## Swirl disk

Streaks that wind in, with clear gaps, tight and bright toward the middle: a vortex, a portal, one band of a turning disk. Lay it flat; for a disk around a body make two or three with different `twist`, `scale` and `seed`, so the bands turn at their own speeds. **Hollow middle:** in place of the `circle`, add `mask` with `{ "shape": "Round", "size": 45, "softness": 50, "invert": true }`, then `levels` with `{ "channel": "Alpha", "input_low": 0, "input_high": 60 }`.

```json
[{ "op": "settings", "type": "Image" },
 { "op": "add", "tab": "s1", "stage": "streak-noise", "props": { "spread_over": "Swirl", "twist": -540, "scale": 70, "stretch": 70, "contrast": 260, "detail": 3, "seed": 2 } },
 { "op": "add", "tab": "s1", "stage": "mask", "props": { "shape": "Round", "size": 95, "softness": 70 } },
 { "op": "add", "tab": "s1", "stage": "circle", "props": { "blend_mode": "Add", "size": 34, "softness": 92, "opacity": 60 } },
 { "op": "add", "tab": "s1", "stage": "glow", "props": { "threshold": 45, "radius": 10, "intensity": 120, "softness": 50 } }]
```

## Magic circle

Two rings, a star and a ring of glyphs. Change the glyph on `s2`; for rings that turn apart, make each its own texture.

```json
[{ "op": "settings", "type": "Image" },
 { "op": "add_tab", "name": "Glyph", "kind": "color" },
 { "op": "add", "tab": "s2", "stage": "arc", "props": { "radius": 22, "thickness": 7, "start_angle": -60, "sweep_angle": 200, "caps": "Flat" } },
 { "op": "add", "tab": "s2", "stage": "rectangle", "props": { "size": [8, 70], "blend_mode": "Lighten" } },
 { "op": "add", "tab": "s1", "stage": "circle", "props": { "size": 92, "fill": 2.5 } },
 { "op": "add", "tab": "s1", "stage": "circle", "props": { "size": 70, "fill": 2, "blend_mode": "Lighten" } },
 { "op": "add", "tab": "s1", "stage": "star", "props": { "size": 68, "points": 6, "inner_radius": 58, "fill": 4, "blend_mode": "Lighten" } },
 { "op": "add", "tab": "s1", "stage": "scatter", "props": { "spread_over": "Ring", "wanted": 14, "shape": "Tab", "source": "s2", "size": 50, "scale": 100, "size_variation": 0, "rotation_variation": 0, "align": true, "jitter": 0, "brightness_variation": 0, "blend_mode": "Lighten" } },
 { "op": "add", "tab": "s1", "stage": "glow", "props": { "threshold": 30, "radius": 4, "intensity": 60 } }]
```

## Hit burst

Needles of uneven length. For a soft light under a flash use the second block instead.

```json
[{ "op": "settings", "type": "Image" },
 { "op": "add", "tab": "s1", "stage": "rays", "props": { "count": 21, "width": 34, "ray_length": 88, "length_variation": 68, "width_variation": 80, "tip_style": "Needle", "fan_width": "Squeeze", "softness": 0, "seed": 9 } },
 { "op": "add", "tab": "s1", "stage": "glow", "props": { "threshold": 40, "radius": 6, "intensity": 120, "softness": 35 } }]
```

```json
[{ "op": "settings", "type": "Image" },
 { "op": "add", "tab": "s1", "stage": "streak-noise", "props": { "spread_over": "Radial", "scale": 160, "stretch": 100, "contrast": 240, "core": 6, "reach": 62, "flow": 1, "evolution_range": 50, "seed": 3 } },
 { "op": "add", "tab": "s1", "stage": "glow", "props": { "threshold": 10, "radius": 14, "intensity": 80 } }]
```

## Lightning sheet

A new bolt every frame, a dim wide copy under it. For a few straight runs `detail` 3 or 4, for a crackle 6 or 7.

```json
[{ "op": "settings", "type": "Sprite", "fps": 16, "duration": 1 },
 { "op": "rename_tab", "tab": "s1", "name": "Bolt" },
 { "op": "add", "tab": "s1", "stage": "lightning", "props": { "start": [-10, -42], "finish": [12, 42], "jag": 60, "detail": 4, "forks": 2, "fork_length": 30, "width": 3, "softness": 35, "seed": 1 } },
 { "op": "add", "tab": "s1", "stage": "glow", "props": { "threshold": 20, "radius": 10, "intensity": 90 } },
 { "op": "animate", "key": "e1", "props": { "seed": [{ "kind": "tween", "from": 1, "to": 17, "duration": 1 }] } }]
```

## Cracks

Light leaking out of a break. For dark cracks in the ground leave out `circle` and `glow`, set `softness` 0 and `taper` `[[0, 1], [1, 0]]`, and tint it near black at LightEmission 0.

```json
[{ "op": "settings", "type": "Image" },
 { "op": "add", "tab": "s1", "stage": "lightning", "props": { "arrangement": "Fan", "count": 8, "spread": 100, "start": [0, 0], "finish": [0, 50], "jag": 40, "forks": 5, "fork_length": 40, "fork_angle": 55, "width": 2.6, "softness": 50, "taper": [[0, 1], [1, 0.2]], "detail": 4, "seed": 5 } },
 { "op": "add", "tab": "s1", "stage": "circle", "props": { "size": 10, "softness": 60, "blend_mode": "Lighten" } },
 { "op": "add", "tab": "s1", "stage": "glow", "props": { "radius": 10, "intensity": 90, "threshold": 20 } }]
```

## Slash strip for a crescent mesh or a beam

A bright cutting edge down one side whose body tears into streaks beside it, seamless top to bottom.

```json
[{ "op": "settings", "type": "Image" },
 { "op": "tiling", "tab": "s1", "tiling": "Vertical" },
 { "op": "add", "tab": "s1", "stage": "fill", "props": { "colour": [1, 1, 1] } },
 { "op": "add", "tab": "s1", "stage": "ramp", "props": { "axis": "Across", "profile": [[0, 0], [0.06, 1], [0.3, 0.55], [1, 0.05]] } },
 { "op": "add", "tab": "s1", "stage": "dissolve", "props": { "direction": "Right", "amount": 58, "stretch": -100, "scale": 30, "edge_width": 0, "softness": 20 } }]
```

For a flat particle, streaks that follow the arc:

```json
[{ "op": "settings", "type": "Image" },
 { "op": "add_tab", "name": "Streaks", "kind": "color" },
 { "op": "add", "tab": "s2", "stage": "streak-noise", "props": { "spread_over": "Swirl", "scale": 30, "stretch": 95, "contrast": 200, "detail": 3, "seed": 3 } },
 { "op": "add", "tab": "s1", "stage": "crescent", "props": { "size": 90, "cut_offset": 26, "cut_size": 106, "softness": 4 } },
 { "op": "add", "tab": "s1", "stage": "dissolve", "props": { "source": "Tab", "erode_map": "s2", "direction": "Right", "amount": 55, "edge_width": 0, "softness": 15 } }]
```

## Wisp strip for a beam or trail

```json
[{ "op": "settings", "type": "Image" },
 { "op": "tiling", "tab": "s1", "tiling": "Vertical" },
 { "op": "add", "tab": "s1", "stage": "strands", "props": { "count": 12, "spread": 25, "amplitude": 35, "waves": 2, "wander": 80, "width": 1.2, "softness": 90, "brightness_variation": 60 } },
 { "op": "add", "tab": "s1", "stage": "glow", "props": { "radius": 6, "intensity": 70, "threshold": 20 } }]
```

## Debris chips (variety sheet)

A different chip in every frame: play it with `FlipbookMode` Random, so each particle holds one. Chips that tumble in 3D are meshes (`mesh-craft.md`).

```json
[{ "op": "settings", "type": "Sprite", "fps": 16, "duration": 1 },
 { "op": "add", "tab": "s1", "stage": "polygon", "props": { "sides": 5, "size": 80, "irregularity": 80, "seed": 1 } },
 { "op": "add", "tab": "s1", "stage": "bevel", "props": { "width": 26, "profile": [[0, 0], [1, 1]], "elevation": 34, "highlight": 30, "shade": 85 } },
 { "op": "animate", "key": "e1", "props": { "seed": [{ "kind": "tween", "from": 1, "to": 17, "duration": 1 }] } }]
```

## Other starts

| Texture | Stages |
|---|---|
| Spark or ember dot | `circle` (`size` 12 to 26, `softness` 88), `glow` (`threshold` 12, `radius` 16) |
| Rim of a shield or orb | `circle` (`size` 88, `softness` 100, `falloff` `[[0, 0], [0.05, 1], [0.16, 0.25], [0.55, 0.04], [1, 0]]`), `glow` (`threshold` 40, `radius` 4, `intensity` 40); `droplet` in place of `circle` for a pointed one |
| Shatter, cracked ground, stained glass | `cell-edges` with `invert` on, then `pieces` (`source: "Alpha"`); as an erosion map, whole shards go one at a time |
| Flat flame tongues | `uv-scroll` (horizontal) before a `gradient-noise` whose `evolution` is tweened one lap, then `profile` (`draw: "Fill"`) |
| Fire or a splash torn apart | `flow-erode` over the shape, `progress` tweened over the clip, `colorize` after it |
