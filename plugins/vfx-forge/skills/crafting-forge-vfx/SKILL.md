---
name: crafting-forge-vfx
description: "Use when building or fixing any Roblox VFX effect, whole or one layer: an explosion, impact, slash, beam, aura, portal, orb, black hole, shield, charge, projectile, lightning, fire, smoke, sparks or weather, from a short request, a reference video or picture, or an effect in the place that looks weak, flat, cluttered or wrong from some angle. Covers meshes, beams, lightning, particles, light and camera, through the VFX Forge MCP tools (effect_, library_, studio_)."
license: LicenseRef-VFX-SL-1.0 (see LICENSE.txt)
metadata:
  version: "2026.12.30"
---

# Crafting VFX with VFX Forge

## The build loop

**One added layer:** steps 1 to 5, one row, one version, then its last frame and the report.

1. **Scope,** one line each: what was asked, what the user limited, what exists and stays untouched. With a reference, pin it and rebuild it one main element at a time (`reference-match.md`).
2. **Read `moving-parts.md`,** then **list the elements** in your reply before any library search or layer: element, identity, shape, the line "moves from ... to ..., carried by ...", primitive, width in studs, start and end in seconds. No recipe below fits: first write what it is made of and how it arrives, peaks and leaves. The 2 or 3 identity elements, what a viewer would name the effect by, come first, in build order. In a file the list is its `plan` (`plan.md`*). Past three keep a notes file: scope, versions kept and why, pages in use. After a context summary read it and those pages.
3. **Build one element** and save. Build an identity element twice, as sibling nodes with another texture or primitive.
4. **Look at it,** with exactly these calls, `mid` the element's middle in studs, distance 15 or 1.5 times its width if that is more:

   ```
   effect_preview { "targets": [<root>], "solo": [<element>], "at": [<start>, <peak>, <end>], "camera": { "target": <mid>, "distance": 15, "pitch": 8, "yaw": 0 } }
   the same with "yaw": 90, then once with "solo" naming every element except the other version
   ```

   Something fast: two calls of one moment each, 0.05 s apart (before plugin 3.7.1 several moments in one call cut its trails); its front has to be somewhere else in the second. Then write in your reply: **`<element>`: reads as `<what a viewer would call it>`, fault: `<none, or what>`, kept or changed: `<what>`.** No line, no next element. It passes when it reads as its name from both sides and the effect is worse without it. On a fail change the texture or the shape before any number; after three tries keep the closest and report it. Keep one version, delete the other.
5. **Lint** it: fix each finding, or waive it with what you saw. Next element: back to 3.
6. **Tune** the element furthest off first. A change stays only when that element got better and nothing else got worse. Two failed changes to one element: back to 3 with another primitive or texture. Stop when a round keeps no change.
7. **Finish:** the whole effect from the game camera, the side and pitch 70, a burst's last frame or 3 seconds of a loop, lint and `ground-check.luau`. Once at night: `studio_execute_luau` sets `Lighting.ClockTime` to 0, the same preview, and puts the old value back. A wrong shape goes back to 3.
8. **Report** what was dropped, what still differs and what you could not check.

**Fixing an effect:** keep the old values to undo with. Find the cause first: do flash and shape land within 0.1 s, do the parts of one object share a center, are there darks beside the brights, one clear big shape, a layer it reads better without? Change the fewest values, add only a missing role.

## Shape picks the primitive

Particles and meshes both make solids. Most strong blasts and objects that stay are particles alone; most columns, twisters and projectiles add a mesh or beams.

| Shape | Primitive | Page |
|---|---|---|
| Glow, smoke, sparks, flash, flat rune; a body of layered cards | `particle` | `particles.md` |
| Hard edges, a form that turns in view, something other parts pass behind | a Part, `forge_mesh`, `model_spin` | `meshes.md`; Glass: `glass.md` |
| Something that moves, or a shape left behind by it: swing, thrust, orbit, projectile, coil | one carrier with `trail`s, or emitters for fire | `moving-parts.md` |
| A flat surface that flows: crescent, disk, shield, puddle | 2 or 3 whole torn sheets with Warp | `particles.md` |
| Band: ring, stream, light shaft | `beam`; `trail` behind a mover | `beams.md` |
| Bolt between two points | `forge_lightning` | `lightning.md`* |
| Rocks and cracks on the ground | `shockwave_ring`, `shockwave_line`, `shockwave_debris` | `shockwave.md`* |
| Light flash, color hit | `animator` | `animator.md`* |
| Shake, screen flash, hit-stop | `camera_shake`, `screen`, `controller` | `camera.md`* |

\* in the vfx-forge skill, reference/effects/. No fitting mesh: `crafting-forge-textures`, mesh-craft.md.

**An object that stays** (orb, portal, shield) has all its layers on one center. The same round outline from every side is fine. Its surface keeps moving: no single long-lived card standing still.

**ZOffset** is the layer list of an object built on one center: every layer its own value, 0.01 apart is enough. Between layers on different centers the order holds only when the difference is larger than their distance. At the nearest camera's distance the layer is gone.

**Recipes,** for their own subject only: `recipes/objects-that-stay.md`, `recipes/auras.md`, `recipes/slashes.md`, `recipes/impact.md` (a hit, layer by layer), `recipes/charge-explosion.md` (stylized), `recipes/realistic-blast.md`.

## Textures

- A folder the user names limits textures only.
- **Find one per element,** after its primitive, by looking and not by name. In a folder: names first (`library_search`, one word, the `folder`'s id, `thumbnails: false`), then a page of 36 thumbnails.
- **The shared packs,** if `library_search` takes `from: "resources"`, answer without pictures. So: search by role and by name (`type: "flipbook"`: burst, splash, wisp, puff, sphere, orb, swirl, energy, crack), then `library_preview { "from": "resources", "assets": [6 ids] }` three or four times, then the best two on the element itself, step 4 for each. `role: "impact"`, `role: "flash"` and `role: "shockwave"` find a hit's three kinds. `like` with the best one's id finds its kind for a second sheet.
- **A hit has three kinds of picture:** impact (sharp, uneven, broken), flash (a filled bright middle, or a disc of even rays) and shockwave (round, even, open in the middle). One does not stand in for another.
- **Two fit equally:** take the uneven, brushed or broken one with gray inside, over even stars and pinwheels, soft filled discs, plain gradients and pictures with their color baked in. A reference with a star or a disc wants just that.
- **A sheet that looks gray or faint in its thumbnail is not weak:** its shading becomes the light and the dark of the layer. Judge its outline there, its strength in a preview.
- **Pick or make:** against the reference or your idea, are the outline, the edge (hard, soft, torn) and the detail size the same? All: use it. Edge or detail off: only on a small layer. Outline off, in their folder too, or an identity element off: make one (`crafting-forge-textures`) and say so. If they said only that folder, use its closest, go on, and name the gap in the report.

## Rules

- Textures and shapes make an effect good. No setting does: strong and ordinary effects use the same values, so looking at renders and changing the picture is the work.
- Color a shaded sheet by its edge: type that one deep color and let Brightness make the light part (`color.md`). **How much depends on the picture:** a full light one 1 to 3, a shaded one 3 to 10, a thin one 5 to 15, a faint one up to 30, less when the color's weakest channel turns it pale. White sits on one focal point and in a few thin veins, near black between the strands. LightEmission 1 on hot cores and sparks, 0 to 0.35 on colored layers, below 0 to hold a hue against bright sky. Write LightInfluence 0.
- The subject sets the curves: realistic fire and smoke darken, drawn fire keeps its color and its sheet ends it, frost pales; a hit grows fast and settles, a calm effect eases in. Vary Lifetime and Speed. A burst ends invisible.
- One big shape, a few medium, many small. Torn sheets make the body and its outline; a soft dot is only the light behind them (`particles.md`, A body of cards).
- A flat ring or slash vanishes edge-on: give it a partner (`beams.md`).
- **No layer without a picture.** A trail or beam in plain color is a plastic band from near, and so is a shape cut into strips.
- **More parts is not more detail.** Each picture has one job; the same job twice in other numbers is clutter.
- A reference's traits beat every default here. What it does not show is left out.
- A width the user gives is the whole effect's at its widest: check it in a preview.
- Particle Size is a radius in studs; an R6 character is 5 tall.

## Working in Studio

- Before step 1: `guide`, `studio_ping`, then one `studio_request_permission` for all the task needs: `effects`, `screenshots`, `place`, `run_code`, and for a new effect `local_sync`.
- A new effect is a file, `<Name>.fx.json` (vfx-forge skill, reference/effects/files.md). To change one the user built, find it (`selection: true`, else `effect_read`'s `roots`), `effect_read` it (`under`, `values: true`), then `effect_add` with `values` on a fitting host; fix with `effect_set`.
- The root is a Folder holding an invisible anchored Part, 3 studs up, with one named host a layer. `find-clean-zone.luau` finds a clear spot.
- `effect_preview`, one picture call at a time: step 4 has the call. A hit takes `at` `[0.02, 0.05, 0.1, 0.2, 0.4, 0.8, 1.3]` (one moment a call when it leaves a trail, before plugin 3.7.1); with phases, each one's start, peak and end. A pinned root takes 4.
- No Lab tab or permission: say what to open or allow, and go on without it. No sync server: `effect_add` and `effect_set`.
