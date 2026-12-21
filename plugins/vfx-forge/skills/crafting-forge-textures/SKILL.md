---
name: crafting-forge-textures
description: "Use when making, judging or choosing a texture for Roblox VFX through VFX Forge: writing or editing a WGSL node in the web Lab (lab_shader_ tools), building or changing a texture in the Asset Lab, as a layer project's node stack or a graph project's node graph (lab_node_ and lab_graph_ tools, in the web Lab by default), making a mesh effect in the Asset Lab's mesh half, exporting a sprite sheet or frames, picking between library textures for a particle layer, or when a rendered texture looks like gray mush, blurry noise, a flat sticker, a static jittering flipbook, or has dark fringes, seams or dashes."
license: LicenseRef-VFX-SL-1.0 (see LICENSE.txt)
metadata:
  version: "2026.12.28"
---

# Crafting textures with VFX Forge

The **web Lab** (lab.zili.dev) makes textures in two ways. Its code editor (`lab_shader_` tools) is where a node is WRITTEN in WGSL. Its **Asset Lab** (`lab_node_` and `lab_graph_` tools) is where nodes are BUILT into a sheet and exported into the asset library; it is the tools' default target. Studio's Asset Lab opens layer projects too: for a quick edit there, and for the renders that are read in Studio (a reference crop, `compare`, `lab_texture`). A texture usually takes both: a custom node for the one shape nothing built-in draws, then a build that shades, dissolves, animates and exports it. The effect that wears the texture follows `crafting-forge-vfx`; this skill ends with the texture seen on its real layer and kept.

Files:
- `shader-craft.md`: how to write a node that renders crisp, with `energy-membrane.wgsl` as the worked example. Read it before any node beyond a plain shape.
- `stack-craft.md`: how to build an Asset Lab texture, with a smoke sheet recipe. Read it before any `lab_node_edit` or `lab_graph_edit`.
- `mesh-craft.md`: how to make a mesh effect in the Asset Lab's mesh half (an event, a texture flipbook before any mesh sequence, color usually on the Material card), with an energy burst recipe and debris from one rock. Read it before any mesh tab work.
- `families.md`: what fire, smoke, energy, shockwaves, hits, sparks, slashes, lightning, beams, trails, glows, orbs and debris each must have, and Roblox's flipbook rules. Read the family you are making or judging.

**REQUIRED:** the vfx-forge skill's reference/lab-nodes/document.md (Rendering and exporting) before the first `lab_node_render`, and its reference/lab-nodes/graph.md before the first `lab_graph_` call.

## Layer or graph

A **layer project** when the texture is one chain: each tab a stack of cards, the parts put together on a last tab; it is the only kind Studio's Asset Lab opens. A **graph project** when one picture feeds several places, a Mask result or a UV chain is reused, or two branches are blended: nodes wired on a canvas, in the web Lab only. Both have a mesh half. `stack-craft.md`, Layer or graph, says how to build each.

## The loop

1. **Read the brief as a picture.** Family (families.md), how the particle will blend (LightEmission 1 is additive: no dark pixels survive; 0 is alpha: dark tones carry form), still or animated (a Progress one-shot, a Phase loop, or a static sheet), and the style (crisp cel, painterly, realistic). Say these four back in one line before building.
2. **With a reference** (a picture, a sheet, a clip's frames, or an element of a pinned effect), make the texture look like it, not only share its idea:
   - Pair every render with it. On a Studio target (`lab_target` with `editor: "plugin"`, a layer project), `lab_node_render` takes `reference`: `{ tree, element }` or `{ tree, rect, at }` for an element of a pinned effect, or `{ path: "refs/<name>/", cycle }` for a clip's frames in the folder `effect_sync` serves (`{ path, grid }` for a sheet). All are read in Studio through the running sync. A web target refuses `reference`, and a graph project's render takes none: render it and lay it beside the reference yourself. In the code editor, `lab_image_import` loads the reference for `lab_shader_render` (vfx-forge skill, reference/shaders/overview.md, Rendering beside a reference).
   - Before building, write its visible traits as a list: angle and silhouette, proportions, edge softness, outline or none, glow, how it moves in 2 or 3 words (licks rise and detach, holes drift), colors (hex values read off it). Where a trait and the Look rules below differ, the trait wins.
   - Judge each pair by its crop, not by your list, trait by trait.
3. **Reuse before making.** `library_search` the family's words; `library_preview` the closest rows. A row that matches the family's checklist wins over a new node. Make one when nothing fits or the brief wants a specific shape. With a reference, the user asked for its look: when no row matches an element's crop, make the texture without asking; only an upload waits for the user.
4. **Build the silhouette first**, alone, and look at it on the `alpha` backdrop. No shading, no color, no dissolve until the shape reads.
5. **Then tones**: 2 or 3 flat values for stylized, a lit edge, a dark underside or pocket. Then motion. Then the dissolve. Render after each.
6. **Judge against the family checklist**, not against "looks fine": value range, edge mix, focal point, asymmetry, alpha reaching 1, margins, first and last frames.
7. **Then on its layer** (Judge a lab texture on the real layer, below). A texture that matches its crop is done only when it reads on the emitter that will play it.
8. **Keep it.** `lab_node_project` `save` (a project from `lab_target` with `project: "new"` is already its row). Name the output in the effect file. Export at 2048 (Sprite for a ParticleEmitter grid, Frames for the plugin's frame rows); a web export saves through VFX Forge in a connected Studio. `library_upload` only when the user asked for an upload (the `upload` permission and their agreement).
9. **Report** what the texture is, which project and tab or output holds it, the knobs that matter, what you checked, and every row still temporary (the user's Upload all keeps it for good).

## Look rules

- **Crisp by default.** Edges are anti-aliased distances, rims are hairlines, cuts are thresholds. Soft is a chosen knob for smoke and glow, never the default.
- **One field, thresholds, one octave.** A shape is one signed field read in pixels, its edge composited OVER the fill (adding soft terms grays out); holes, tears, licks and cracks are a noise minus a moving level, so they open with real edges; one smooth octave shapes, and octaves only fill (`shader-craft.md`, The method).
- **Three scales at once:** a big silhouette, 2 or 3 medium inner forms or value bands, and small breakup at the edges and cuts, the interior calmer; scales step about 2x (tilings 0.5, 1, 2). Big only is a sticker; small only is noise.
- **Something travels.** A loop shows licks rising and detaching, holes drifting, rims flickering along their length; a Progress sweep pairs growth with rims thinning, holes opening, spikes shortening. Scale alone is a zoom; jitter alone is a stutter.
- **Alpha reaches 1 somewhere**, blacks are real, and the histogram is wide. A texture whose maximum alpha is 0.7 is mist whatever its shape. Under additive blending the grayer a pixel, the less it shows: a mid-gray body is nearly invisible there. One region reaches white (the core or the leading edge), outer forms sit near 50% gray, and the background is exactly 0: under LightEmission 1 even a near-black floor adds haze.
- **A texture that fills its square reads as a square.** Keep the shape inside the frame with air around it, and let the emitter overlap particles for bulk.
- **Flat tones read painted.** Posterize or cel-shade into 2 or 3 bands; no Relight or Bevel on stylized work (they make glossy bumps).
- **Grayscale, unless the shape is pale inside and a saturated hue at its rim at the same moment** (fire, energy, plasma, a hot slash, an orb, a burn edge in another hue): a tint only darkens toward the edge, so bake the color with a 3 to 5 stop ramp over a three-zone gray (families.md, Fire). The emitter then takes Color white, LightEmission 0, Brightness about 1 to 1.3.
- **Asymmetric and varied**: unequal lobes, spikes, cracks and licks. Hash them; never evenly space them.
- **Margins and ends**: inside about 90% of the cell, the first frame small, the last near empty, gutters between cells.

## Picking a library texture

- Pick by the family checklist, from the preview, never by name or thumbnail: names lie and thumbnails hide softness and fringes.
- Blend first: a black-background row only under LightEmission 1; an alpha-blended layer needs a transparent-background row (a dark fringe at the edge in the preview is the sign of the wrong one).
- The primary layer gets the clean silhouette and the high values; a secondary layer gets the softer, dimmer row. Never the same flipbook on two layers of one effect.
- A layer whose dying is on screen (fire, mist, dust, wind, smoke past about 0.3 s) needs a OneShot sheet whose frames erode, holes opening and the last frame near empty: a static texture under a Transparency fade dies as an evenly fading card. Rings, shockwaves, stars, glows, sparks and flashes stay static (a slash is one crescent, sparks are a dot).
- Lit textures (lit tops, shaded undersides) agree on one light direction across the effect, from the top unless the place's sun says otherwise, and their emitter never spins them (Rotation 0 to 15, RotSpeed 0): check in `library_preview`.
- A sheet with a hard rectangular edge, a visible gutter, or frames touching the cell edge draws a box: preview every sheet.

## Judge a lab texture on the real layer

Size, overlap, blending and motion change a texture on its emitter. Look at it there before exporting.

- **In an effect file, name the output.** `{ "lab": "<project id>", "output": "<tab key, or a graph output's id>" }` on an emitter's `Texture` is worn by every sync and preview, from the web Lab tab's rendering until there is an upload, and a pull keeps it; web and graph projects alike. Until it can be worn the sync line says `waiting` and why (vfx-forge skill, reference/effects/files.md, Textures are addresses). This is the route that keeps a lab texture.
- **Otherwise, try it on with `lab_texture`.** `effect_preview` with `lab_texture: { tab, onto }` puts a Studio Asset Lab tab's whole clip, as a sheet, on the preview's copies of `onto` (ParticleEmitters; image and grid only, so set `FlipbookMode` and `FlipbookFramerate` in `values`); nothing is exported or written. While every Lab target you hold is a web target it is refused `web_target`: take a Studio target, or name the output in the file (vfx-forge skill, reference/effects/overview.md, Lab sheets on real emitters).
- Preview with `solo` on that layer, paired with the reference at the element's peak, and once at a much higher count (the layer itself as the target, with a one-off `EmitCount`): overlap shows density and silhouette faults that one particle hides.
- A clip whose frame 0 is empty shows nothing under a Loop flipbook held at frame 0: preview it OneShot. A variety sheet (16 different shapes from a seed tweened 1 to 17) plays as one random shape per particle with `FlipbookMode` Random, which gives each particle one cell and holds it for its whole life.

## Checking (REQUIRED)

- Code editor: the node's sweep as a sheet at 1024, then single frames at 1024 through `frames`, on `backdrop` dark (the default) and once on `alpha`. Check the knobs' ends with `values`.
- Asset Lab: `lab_node_render` six frames across the clip on `dark`, two on `alpha`; render a tab alone with `tab` while building it. In a graph project, `lab_graph_render` an `output`, or a `node` while building a branch. The web Lab tab must be in front, or renders stall.
- Read each frame's `footprint` (covered, presence, box, detail, grain, pieces, value) against the family's (families.md). When remaking a library texture on a Studio target, pass `compare` with its row id or asset id: each frame lands beside the target's at the same point of the clip, scored for match, overlap, layout and stats. Judge fire, smoke and noise by stats and layout, a clean shape (a ring, a star) by match. Fix covered and box first, then pieces and grain, then detail.
- A loop's last frame lands just short of the first: a 16-frame sheet steps Phase from 0 to 93.75, never to 100, or the sheet holds the same frame twice and blinks. Check that the last frame and the first read as neighbors.
- At 64 px the silhouette and 2 or 3 value bands still read; an edge cropped at 2x shows breakup, not a clean line. Say what a viewer would call it (fire, not hair); if it is not the substance, change the shape, not the numbers.
- Look once with the glow off (the `alpha` backdrop, or the layer at LightEmission 0 in a preview): glow hides a mushy texture.
- The verdict must be clean and you must have LOOKED at the final render before saying a texture is done. Never claim a look from the stage list or the source.

## Common mistakes

| Mistake | Fix |
|---|---|
| A node that renders gray, soft, busy or stuttering | `shader-craft.md`, The method and Anti-patterns |
| 16 near-identical frames with edge jitter, or Progress that only scales | Thresholds that travel and detach; rims thin, holes open, spikes shorten |
| Opaque fill with a dark outline on an additive texture | Bright core to clear edge, no dark pixels; dark rims only for alpha-blended layers |
| A compass rose of equal spikes, a flat white center | Hashed lengths, angles and widths; a value falloff into the core |
| Relight and Bevel on stylized smoke (glossy bumps, specular dots) | Cel Shade or Posterize into flat bands, a lit top by Colorize Down |
| Lava, rock or a crust shaded with Relight or Bevel | Depth Shade on the height picture, then Colorize (`stack-craft.md`) |
| Shards or cracked ground with every piece one tone | Cell Edges (Invert on), then Pieces (`stack-craft.md`) |
| Flame tongues drawn as many soft blobs | Profile (Fill) over a noise whose evolution is tweened |
| A noise on Multiply to add tone (it darkens alpha) | Cel Shade or Colorize; Levels on Alpha to harden what it ate |
| Dissolve by thinning the whole alpha (softness 50+) | Dissolve from a Tab map at low softness, with a lit edge |
| A tinted gray fire, white core impossible | Bake the color: a 3 to 5 stop ramp over a three-zone gray (families.md, Fire) |
| A static smoke puff faded by Transparency | An eroding OneShot sheet, the last frame near empty |
| Judged the sheet on `dark` only, or only as a crop | `alpha` backdrop first; then on its layer with `solo` |
| A 4x4 sheet whose last quarter is a fade | Shape the clip so the last frame is nearly empty and nothing hangs |
| Named a texture done from the source | Render, look, then say what you saw |

## Red flags

- "It looks fine" with no render in front of you.
- Every edge made with `smoothstep` over a radius-unit field.
- More than two noise octaves on an edge.
- A sheet whose frames differ only by scale or jitter.
- A dark outline on something that will glow.
- The alpha backdrop never rendered.
- A lab texture exported before it was seen on its layer.
