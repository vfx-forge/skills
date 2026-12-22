---
name: crafting-forge-textures
description: "Use when making or fixing a texture, flipbook, sprite sheet or mesh for a Roblox VFX effect with VFX Forge: a smoke, fire, ring, slash, spark, bolt or rock that the library lacks, a WGSL node or an Asset Lab project (lab_shader_, lab_node_, lab_graph_, lab_mesh_ tools), or a texture that looks like gray mush, blurry noise, a flat sticker or a jittering flipbook, or has dark fringes, seams or a visible box."
license: LicenseRef-VFX-SL-1.0 (see LICENSE.txt)
metadata:
  version: "2026.12.30"
---

# Crafting textures with VFX Forge

Choosing between a library row and a new texture is `crafting-forge-vfx`, Textures. This skill starts at making one and ends with it seen on its real layer.

## Making one

1. **Open a project of your own:** `lab_target` with `project: "new"` and a `name`. The user's open or unsaved project is not touched. It needs lab.zili.dev open in front, signed in to the same account; if it is closed, ask the user to open it and go on with the other layers. If they cannot, use the closest library row and say what it lacks.
2. **Say the brief in one line:** what it is, how it will blend (LightEmission 1 is additive, so dark pixels vanish; at 0 dark tones carry the form), still or animated, crisp or realistic. With a reference, crop the element at 2x and list its outline, edge, detail size and tones.
3. **Start from the closest recipe** in `recipes.md`: one `lab_node_edit` call. Use a layer project; a graph project only when the user asks for one. Nothing close: When no recipe fits, below.
4. **Silhouette first.** Render it alone on `backdrop: "alpha"` until it reads as the thing with no shading. Then tones, then motion, then the dissolve, one render after each, six frames across the clip.
5. **See it on its layer** before exporting: name the output on the emitter in the effect file, `"Texture": { "lab": "<project id>", "output": "<tab key>" }`, save, and `effect_preview` it: with a pinned reference the element's cell shows it beside the crop, else use `solo`. Each sync wears the Lab's current picture, so edit the project, save the file and look again. Without a sync, `lab_node_export` it and `library_apply` the row, which shows for this session.
6. **Judge.** Done means a viewer would name the same thing, the outline, edge and detail size match, there is no box, fringe or seam at 2x, and it still reads at play distance.
7. **Keep it:** the file's `lab` value keeps it. To publish the effect, `lab_node_export` at 2048 and tell the user the row waits for their Upload all; `library_upload` only when they asked for an upload.

Three renders with no visible gain: change the generator, the recipe or the approach, not the numbers. After two failed approaches keep the closer one, say what is off, and go on. A small layer gets one pass.

## When no recipe fits

A magic circle, a feather, a web: build it from parts.

1. Write the outline as a sum of 2 to 4 parts: one big form, what is cut out of it, what repeats along it.
2. `lab_node_catalog` without `ids` lists every stage. Pick a generator for each part by its outline, then read their props with `ids`. Lines and rings: `circle` or `star` with a low `fill`, `arc`, `strands`, `lightning`. Repeats: `scatter` with `shape: "Tab"`.
3. Give a part that repeats or cuts a tab of its own. Join parts on `s1` with `blend_mode: "Lighten"`, cut with `mask` (`source: "Tab"`, `channel: "Alpha"`), bend with a `uv-` stage right before the generator.
4. Go on at step 4 above. `recipes.md`, Magic circle, is this method in one call.

When no sum of stages gives the outline: a WGSL node (`shader-craft.md`), or for a figure such as a skull a picture you draw as a PNG, on an Image card (`lab_image_import`).

## What makes it read

- **Crisp by default.** Edges come from low softness and thresholds; softness is a choice for smoke and glow.
- **Three scales:** one big silhouette, 2 or 3 inner forms or tones, small breakup at the edges.
- **Mixed edges:** hard at the leading edge or core, soft where it dissipates. Uneven lobes, spikes and gaps, never a compass rose.
- **Alpha reaches 1** in the core or lead edge, and the background is exactly 0. Mist, wind and glows may stay lower.
- **Mostly empty cells,** the shape inside about 90% of the cell. A texture that fills its square reads as a square.
- **Grayscale,** so Studio tints it. One deep Color at a high Brightness already makes a gray sheet pale inside and saturated at its rim. Bake color only when the hues are unrelated or the light part sits where the shading cannot put it: a 3 to 5 stop ramp over a gray of three zones. Then the emitter takes Color white, LightEmission 0, Brightness about 1.3.
- **A sheet travels:** licks rise and break off, holes open, rims thin. Frames that differ only by scale or jitter are a still. The first frame is small, the last nearly empty; a loop's last frame lands one step short of its first.
- **Style follows the reference.** With none, flat tones and clean shapes; for realistic work use soft edges and continuous tones, with the detail in the small scale.

## What to open

| Need | Page |
|---|---|
| A stack to start from: smoke, fire, ring, slash, bolt, swirl, burst, cracks, debris | `recipes.md` |
| What a kind of texture must have, and sheet sizes and timing | `families.md`, that heading only |
| Why a stack renders soft, gray or still, and which stage does what | `stack-craft.md` |
| Ops, props, tabs, animating | vfx-forge skill, reference/lab-nodes/document.md |
| Rendering; exporting | vfx-forge skill, reference/lab-nodes/rendering.md; reference/lab-nodes/exporting.md |
| A shape no stage draws: a node in WGSL | `shader-craft.md`, with `energy-membrane.wgsl` as its example |
| A rock, dome, crescent, funnel or animated mesh | `mesh-craft.md` |
| A graph project | vfx-forge skill, reference/lab-nodes/graph.md |

## Checks

- Look at a final render before you call a texture done; a stage list or source proves nothing.
- `footprint` against the crop: `covered`, `box` (under 0.9 on both sides) and `pieces`. Leave the rest.
- Look once on `alpha` and once with the glow off: a glow hides mush.
- `library_preview` draws on dark gray. Gray around the shape is a transparent background; pure black is opaque and works at LightEmission 1 only.
- Two layers a viewer can tell apart never play the same sheet. Siblings of one layer and a dark copy may, with another seed, turn or start.
- `reference` and `compare` in `lab_node_render` are read in Studio's Asset Lab, which holds the document the user has open there: use them only when the user is editing that project.
