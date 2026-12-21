# Mesh effects in the Asset Lab's mesh half

The mesh half (`open_tab` with `mesh` or a mesh tab's key; mesh tabs `m1`...) builds a shape from a generator, modifiers and a Material or Texture card that wears texture tabs as maps. vfx-forge skill, reference/lab-nodes/mesh.md has the format (and reference/lab-nodes/graph.md, Mesh half, for a graph project's mesh tabs); this file is what makes it read as an effect rather than a textured ball.

A mesh effect needs an event: something starts, develops and ends. A static sphere wearing a colored swirl texture, or a translucent two-sided shell with a dissolve and nothing happening, reads as a prop however much detail it has. The recipe below has an event.

## Rules

- **Decide the event first, in one line**: what the effect is doing from the first frame to the last. "An energy shell bursts, its streaks tearing away" is an effect; "a sphere with a swirl" is a prop. Every stage then serves that one event.
- **Reach for a recipe first.** Recipes (Shockwave Disc, Slash Crescent, Tornado Funnel, Vortex Orb and the rest, `lab_node_catalog` with `half: "mesh"`) each build a ready effect shape from a short stack, with a few knobs of their own; build from shapes only when none matches.
- **A texture flipbook first; a mesh sequence only when it cannot do the job.** Carry the motion in the texture tabs (scroll, dissolve, threshold sweeps) on a still mesh, and let the effect in Studio scale, spin and fade the part. Animate the geometry itself (a tweened `radius`, `arc_sweep`) only when the shape must change in a way a texture on one mesh cannot show: every frame of a mesh sequence is a mesh and a load.
- **Color usually lives on the Material card**, with grayscale texture tabs as the maps: Material `color` and `tint` give the hue, `color_map` and `emissive_map` both read the grayscale tab. A tab may carry color when the detail needs more than one hue. Pick the Texture card instead for a flipbook on a SpecialMesh mesh effect's decal; pick Material for normal, roughness or metalness maps, or a MeshPart.
- **Material strength about 1.3.** At 2 and above the emissive washes the streaks to flat white and the shape is lost. `alpha_mode: "Transparency"` for anything that should see through.
- **Glow needs near-opaque texels.** In the world, an emissive glow or a Decal Color3 above 1 halos only where the color map's alpha is above about 170 of 255; a soft, wispy map never glows however strong the emissive. The plugin raises a Material's color map opacity where its emissive mask is bright; for any other glow, keep the core of the texture near opaque.
- **One-sided shells.** Surface `sided: "One"` and Material `double_sided: false` on a transparent closed shape. Two-sided draws the far side's streaks through the near side, and the crossing streaks read as diamonds. Open shapes (a ring band, a slash, a ribbon) are seen from both sides: two-sided there.
- **Hide the UV poles.** A sphere's UVs pinch at the poles into a star. A Transform with `rotation_x: 90` turns them to the sides; `rotation_z: 90` points one straight at the camera.
- **Fade every open edge along one UV axis.** One axis runs along the shape's length or sweep (a tornado's height, a shell's arc, a ring's radius): the texture's alpha reaches 0 at each open edge (the base, the tips, a ring's inner and outer border). A growth reveal is a threshold sweeping along that axis with a bright leading edge, not the part scaling. Render the mesh tab with `preview: "checker"` (or a plain gradient tab worn on it) first to see which way its UVs run. Leave the Color card's vertex fades at 0: any vertex alpha draws the whole part transparent.
- **Fit the texture to the mesh's unwrap.** Each shape wants a texture of one shape that wraps one way, both ways or around a sphere. When a Texture card's tab does not fit, the mesh half shows the user a banner (the tab is stretched on this mesh, or shows a seam) whose Fit to mesh sets the tab's `aspect` and `tiling` to what the mesh needs; a tab that stops being square no longer exports as a Sprite. Through the tools, set the same with the `aspect` and `tiling` ops (Sphere with its band for a sphere) and check the render for stretching and a seam.
- **The texture tab is crisp streaks torn by a dissolve**, built by `stack-craft.md`'s rules: `uv-scroll` and `uv-transform` (rotation 45) before a `streak-noise`, `threshold` Core and fringe on Alpha, `levels` on Alpha to harden, then a `dissolve` from a map tab held low for the first quarter and swept to 100 so the shell tears and is gone before the clip ends, and a small `glow`. Give the tab a length (`timing` with `half: "texture"`, `tab`, `duration`) equal to the mesh half's (`timing` with `half: "mesh"`); fps is the project's. The tab's 45 degree `uv-transform` sits before a noise on a sphere whose U wraps: render the tab tiled 2x2 and check the wrap for a seam before wearing it.
- **UV stages warp only the generator directly after them**, not every stage below. A second generator needs its own UV chain in front of it.
- **Judge the event across the clip**: `lab_node_render` the mesh tab at the first, middle and last `frame` with `preview: "material"`, beside the texture tabs' frames. A web target draws the maps flat: judge them on the texture tabs. Glass refracts only in the world: ask the user to look in the mesh half when it matters.
- **Export what the effect wears.** `lab_node_export` `lands: "both"` gives the shape, then its Material (or the Texture card's frame flipbook); a mesh alone wears nothing until `library_apply` dresses the mesh effect (vfx-forge skill, reference/lab-nodes/mesh.md, Exporting).

## Recipe: energy burst (mesh tab "Orb", 24 FPS, 2 s)

Its optional radius tween makes it a mesh sequence that shows off the mesh clock; for a game effect, drop the tween, keep the sphere still and let the effect scale the part. Clocks: the project at 24 fps, the mesh half at 24 fps for 2 s (`timing` with `half: "mesh"`), and each texture tab a length of 2 s.

Mesh tab, in order:

```json
[{ "op": "add", "tab": "mesh", "stage": "mesh.sphere", "props": { "radius": 5, "sides": 48, "steps": 24 } },
 { "op": "add", "tab": "mesh", "stage": "mesh.transform", "props": { "rotation_x": 90 } },
 { "op": "add", "tab": "mesh", "stage": "mesh.surface", "props": { "sided": "One", "shading": "Smooth" } },
 { "op": "add", "tab": "mesh", "stage": "mesh.material", "props": { "color_map": "<Swirl>", "emissive_map": "<Swirl>", "color": [0.55, 0.35, 1], "tint": [0.7, 0.5, 1], "strength": 1.3, "alpha_mode": "Transparency", "double_sided": false } }]
```

The optional radius tween: animate the sphere's `radius`, 1.5 to 6.5 over 1.6 s, easeOut.

Swirl tab (color, its length 2 s at the project's 24 fps): `uv-scroll` (travel tweened 0 to 100 over 2 s), `uv-transform` (rotation 45), `streak-noise` (Linear, scale 40, stretch 85, contrast 200, detail 3), `threshold` (Core and fringe, source Alpha, level 72, fringe_level 48, fringe_opacity 12, softness 3), `levels` (Alpha, input_high 40), `dissolve` (Tab Swirl Tears, Noise, edge_width 2, white edge, edge_brightness 150, softness 8; `amount` tween 8 to 8 over 0.5 s, then 8 to 100 over 1.2 s with curve `[[0,0],[0.5,0.38],[1,1]]`), `glow` (threshold 70, radius 4, intensity 120, white).

Swirl Tears tab (data, the same length): `uv-scroll` (0 to 100 over 2 s), `uv-transform` (rotation 45, stretch 100,250), `gradient-noise` (scale 70, detail 2, contrast 100), `fill` black Behind, `levels` (15/85).

What it plays: a violet shell of diagonal streaks traveling around it, tearing from a quarter of the clip until the last shards are gone; with the radius tween the shell also swells from small to full size.

## Debris from one rock

Rocks that tumble, catch the light and land read better as meshes than as drawn chips, and one stack makes them all:

1. A mesh tab "Rock": `mesh.sphere` at low resolution (`sides` 7 to 10, `steps` 5 or 6), `mesh.noise` (`kind` Voronoi or Ridged, `strength` about a quarter of the radius, a `seed`), `mesh.surface` with `shading: "Faceted"` so every face reads as a cut.
2. Render it with `preview: "flat"` from its four sides: a rock is lumpy and uneven from every side, never a ball with bumps.
3. Export 3 to 5 rocks from it: `set` the noise's `seed`, then `lab_node_export` `lands: "mesh"`, once per seed. A still tab lands a plain mesh row each time.
4. The effect flies them as mesh pieces with random rotation and size (`crafting-forge-vfx`). For a surface, wear a grayscale noise tab under `depth-shade` Curvature as the Material's `color_map` and export `lands: "both"`.

A flat debris sheet for far, small chips is drawn in the texture half instead (families.md, Rocks and debris): the Lab draws no mesh into a texture tab.
