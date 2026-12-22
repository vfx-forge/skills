# Meshes made in the Lab

A template for `forge_mesh`, `model_spin` or a Part when the library has none. Format and preview modes: vfx-forge skill, reference/lab-nodes/mesh.md.

## Pick a start

Recipe cards (`lab_node_catalog` with `half: "mesh"`; add one like any stage, `recipe.energy_dome`) build a shape from a few knobs:

| Effect | Recipe |
|---|---|
| Ground shockwave | Shockwave Disc, Shockwave Bowl, Impact Wall (stands up around the hit) |
| Slash | Slash Crescent, Rising Slash, Spiral Slash, Flip Slash |
| Tornado, whirl | Tornado Funnel, Tornado Band, Vortex Orb |
| Shield, dome, burst | Energy Dome, Bell Cone |
| Ribbon, coil | Helix Ribbon |
| Volume from cards, a leaf or blade | Crossed Cards, Leaf Blade |

Other shapes start from `mesh.sphere`, `mesh.cylinder`, `mesh.ring`, `mesh.torus`, `mesh.polygon`, `mesh.sweep`, `mesh.shard` (crystals, fragments) or `mesh.spike_burst`, then a modifier.

**A rock:** `mesh.shard` (`stretch` 100 for a boulder, 150 and up for a splinter, `facets` 1, `roughness` 50 to 80, a `seed`). For a rounder one `mesh.sphere` (`sides` 7 to 10, `steps` 5 or 6), `mesh.noise` (`kind` Voronoi or Ridged, `strength` about a quarter of the radius, a `seed`), `mesh.surface` with `shading: "Faceted"`. Export 3 to 5, one `lab_node_export` `lands: "mesh"` for each `seed`.

## Dressing it

- **Name the event in one line.** A shell that bursts and tears away is an effect; a sphere wearing a swirl is a prop.
- **The texture carries the motion** (scroll, dissolve, a threshold sweeping) on a still mesh, and the effect scales and fades the part. A mesh sequence is only for a shape that has to change in a way no texture shows: every frame is a mesh and a load.
- Tabs in grayscale, color on the Material card (`color`, `tint`), one tab as both `color_map` and `emissive_map`. `strength` about 1.3; at 2 the streaks go flat white. `alpha_mode: "Transparency"` for what should see through.
- **Glow needs near-opaque texels:** a halo shows only where the color map's alpha is above about 170 of 255, so keep the texture's core opaque.
- **A closed transparent shell is one-sided** (`mesh.surface` `sided: "One"`, Material `double_sided: false`), or the far side's streaks cross the near side's. Open shapes (a band, a slash, a ribbon) are two-sided.
- **Fade every open edge** to alpha 0 along its UV axis: a slash's tips, a funnel's base, a ring's borders. `preview: "checker"` shows which way the UVs run.
- **A sphere's UVs pinch at the poles:** `mesh.transform` with `rotation_x: 90` turns them to the sides.
- **Fit the texture to the unwrap** with the tab's `aspect` and `tiling` ops, and look for stretching and a seam. A tab that is not square cannot export as a Sprite.
- **Vertex fades at 0:** any vertex alpha draws the whole part transparent. Several recipe cards start with one, so set `fade: 0` on Slash Crescent, Energy Dome, Shockwave Disc, Shockwave Bowl and Impact Wall, `base_fade` and `top_fade` 0 on Tornado Funnel, and fade the edges in the texture.

## A tearing shell

`mesh.sphere` (radius 5, 48 sides, 24 steps), `mesh.transform` (`rotation_x` 90), `mesh.surface` (One, Smooth), `mesh.material` (both maps on the tab below, strength 1.3, Transparency). The tab, as long as the mesh half: `uv-scroll` tweened 0 to 100, `uv-transform` (rotation 45), `streak-noise` (Linear, scale 40, stretch 85, contrast 200, detail 3), `threshold` (`mode` Core and fringe, `source` Alpha, level 72, fringe_level 48, fringe_opacity 12, softness 3), `levels` (Alpha, input_low 0, input_high 40), `dissolve` from a map tab (`edge_width` 0) held at 8 for a quarter of the clip, then to 100, and a small `glow`. The map: `gradient-noise` (scale 70) with a black `fill` Behind and `levels` 15 to 85.

## Judge and export

- `lab_node_render` with the mesh tab: `preview: "flat"` from four sides for the shape, `"material"` at the first, middle and last frame for the look. The web Lab draws the maps flat, so judge the maps on their own tabs.
- **Done** when the outline is uneven and reads as the thing from all four sides, no pole, seam or hard border shows, and the last frame is empty where the effect ends.
- `lab_node_export` `lands: "both"` gives the shape and its Material; `"mesh"` alone wears nothing until `library_apply` dresses it. Meshes and materials are folded in Studio.
