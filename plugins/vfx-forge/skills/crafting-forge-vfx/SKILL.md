---
name: crafting-forge-vfx
description: Use when making, tuning or polishing Roblox particle effects or their layers (flash, glow, ring, sparks, streaks, dust, smoke, mist, embers, lightning, slashes, aura flames, charge, implosion, explosion, distortion, lens flares, spiral arcs, flickering lights) in Studio through the VFX Forge MCP tools (effect_, library_, studio_), from a short request or on an existing effect, or when a layer looks flat, weak, cluttered, floats, sinks into the ground or cannot be judged in previews.
license: LicenseRef-VFX-SL-1.0 (see LICENSE.txt)
metadata:
  version: "2026.12.28"
---

# Crafting VFX with VFX Forge

## Overview

Most requests are one layer or a few (add sparks to this hit, this flash looks weak); a whole effect is the same work repeated. Pick each element's primitive by its shape, build it from a proven layer recolored and scaled to the effect, give it its darks, judge it alone and in the whole, and keep it only when the effect is better with it.

**REQUIRED:** once per session, call `guide` and read the vfx-forge skill's SKILL.md, reference/effects/overview.md, values.md, files.md and reference/library/overview.md. The tools are the VFX Forge MCP's (load them with ToolSearch if your client defers tools).

Files next to this one:
- `primitives.md`: which effect for which shape, and the craft for each. **Read it before adding anything that is not a particle.**
- `layers.md`: the particle layer kit, the ranges for each role and the ground rules. **Start every particle layer there.**
- `color.md`: palettes, value, and what the renderer does to the colors you set. Color always follows it.
- `engine-facts.md`: how Roblox draws what you set.
- `reference-match.md`: pinning a reference, the element loop and what frames hide. **Read it whenever there is a reference.**
- `recipes/`: slashes, auras (a loop around a body), charge-explosion (charge, implosion, explosion, realistic fire and smoke).
- `find-clean-zone.luau`, `ground-check.luau`: for `studio_execute_luau`.

## Setup

1. **`studio_ping`.** Ask for every permission the task needs in one `studio_request_permission` call: `effects`, `screenshots`, `run_code`, `place`, `library`, `local_sync` (effect files), plus `lab` for the Asset Lab, `effect_code` for a custom effect, and `upload` only when the user asks for an upload.
2. **Work in an effect file.** A new effect, or one you will change over many passes, lives as `<Name>.fx.json` in the project folder: start a forge-sync server and `effect_sync` (vfx-forge skill, reference/effects/files.md, Starting), edit it with your own tools, and read the server's line after every save (problems, `lint: n open`). `effect_sync` `pull` writes a file for an effect built in Studio. A one-value fix can go straight through `effect_set`.
3. **Read what is there.** `effect_read` with `under` the root and `values: true` reads every layer's values and host in a few pages. A new layer matches its neighbors' hue, values, sizes and timing.

## The loop

One layer (one node of the file) at a time:

1. **Pick the primitive** by the shape (`primitives.md`), **then the role** (`layers.md`) **and the texture** (Textures below).
2. **Add one node** on a host of its own named for its role, with the kit's numbers scaled to this effect's size, after the Value checks.
3. **Preview it alone** with `solo`, then with the rest. Say what a viewer would call it alone (fire, not cloudy circles): if it is not the element, swap the texture before touching Size, Color or Brightness.
4. **Give it darks.** Its Color runs from its hue into a deep shade as it dies. A key shape that must keep its hue against a bright sky can also get an inked layer or a dark copy (`layers.md`, How the kit is built).
5. **Lint it.** Fix every `effect_lint` finding, or waive it on its node with a reason (vfx-forge skill, reference/effects/files.md, Waivers), and lint again until `unread` is empty. Run `ground-check.luau` with `ROOT` at your root for what lint does not check; quote `ground check: clean`.
6. **Keep it or delete it.** Keep the layer only if the effect is better with it.
7. **Report** each layer: role, primitive, texture, the values that matter and why it stayed.

To polish what exists, change the fewest values that fix what the user named, preview before and after at the same times, and say what changed. Weak, flat or lacking punch means new layers, still one at a time.

**With a reference,** run `reference-match.md` before the first layer. Where its identity traits and a preset or Look rule differ, the trait wins.

## A whole effect

1. **Place:** in a busy place, find a clear spot for it with `find-clean-zone.luau`. Never build on someone's existing rig or effect.
2. **Anchor:** the root is a Folder named after the effect holding Part `vfx`, Size (4, 1, 2), Anchored, invisible, with no collision, query, touch or shadow, **3 studs above the ground** (where an R6 HumanoidRootPart sits, so the game can CFrame it onto a player).
3. **Character:** for scale, clone an R6 from the place and strip all but its body parts, every CollectionService tag included (a cloned rig can carry an effect tag that plays). For a body effect its HumanoidRootPart goes on the anchor; for an impact it stands beside it.
4. **Phases:** one Attachment per phase under the anchor (`charge`, `release`, `impact`, `aftermath`), each layer on its own child host named for its role. Ground layers sit at local Y -2.8 to -2.9.
5. **Choreography:** a quiet wind-up; the release, where a flash, the shape and the direction of travel land within 0.1 s; travel, then the impact; residue that settles for up to about 1.5 s. One emit of the root plays it all through each layer's `EmitDelay`, or the game fires each phase Attachment's `emit`. To time phases to a character's animation, point the user at VFX Forge's sequencer (no MCP tool drives it).
6. **Plan roles at three scales,** the hero first: big (the silhouette), medium (the main forms), small (sparks, dots, embers). Then build each with The loop; never add a pile of presets up front.
7. **Style:** with a reference, its style wins. Otherwise stylized is the default for anime, simulator and fighting games: clean sharp shapes, smooth gradients, no photoreal element, smoke only as a toon puff that dies by erosion (an opaque cel sheet, OneShot, Transparency near 0). Cartoony on request (chunky shapes, bold colors, snappy timing); realistic only when asked.
8. **Final pass:** nothing open in `effect_lint`, the ground check, a preview from the side and from pitch 70, the last frame, one motion map at the hold, and Keep what you make (Textures).

## Value checks

Check before each add; guessing from a texture and a name misses in these ways:
- **Tint it.** Few layers are white; the typical one is a half-saturated mid value from the palette, and its Color darkens over its life.
- **LightEmission 0 unless the layer is hot** (flashes, sparks, stars, hot cores at 1), below 0 for inked layers; Brightness goes with it (`layers.md`, Ranges by role). LightInfluence 0, except 0.1 on dust and smoke.
- **Color and Brightness are one choice:** pick the on-screen palette, then solve the inputs at the emitter's one Brightness (`color.md`, section 0). A deep shade never reads as black: keep a dark copy mostly transparent (0.65 or more).
- **LockedToPart false** unless the layer rides a moving body or weapon; then lock the layers that draw the shape and leave the wake unlocked at VelocityInheritance 0.1 to 0.3.
- **Size from the effect's scale,** not the texture: guesses run about half the right size. Size is a radius.

## Textures

Pick by eye from the user's library, never a bare default or an id from the place: `library_list` the folders that fit the role with `thumbnails: true`, or `library_search` with synonyms (spark/dot, ring/shockwave, smoke/dust, impact/burst, wind/slash, flame/fire, glow/flare, aura/energy), and `library_preview` every flipbook and any texture you are unsure of. In an effect file name the row on the node (`{ "library": "<row id>" }`); otherwise `library_apply` mode `texture` writes the image and grid alone, and mode `all` also the row's playback and, when the row holds them, its LightEmission and Brightness, so read those back.

A good pick:
- **A layer whose death is on screen dies in its frames.** Fire, mist, dust, wind and smoke past about 0.3 s take a OneShot sheet that erodes to a near-empty last frame: a static texture under a Transparency ramp fades as one card. Rings, shockwaves, stars, glows, sparks and flashes stay static.
- **White or grayscale and sharp,** its grid the emitter's, its frames inside their cells (a sheet whose cells are not whole pixels draws a hard dark rectangle), seamless when it scrolls on a beam.
- **No faint edge:** preview it at the layer's real Brightness, where faint gray near the cell edge turns into a square.
- **Baked color** for a shape pale inside and saturated at its rim in the same frame (fire, energy, a hot slash, a burn edge): one Color tint only darkens toward the edge. A texture with baked bands (core, yellow, orange, red rim) on Color white, LightEmission 0, Brightness about 1.3 reads right.

**Making a texture,** judging one (on its real layer too) and picking between close candidates follow the `crafting-forge-textures` skill. Without a reference, offer to make one when nothing fits. With a reference, make it when no row matches an element's crop; only the upload waits for the user.

**Keep what you make:** name a Lab output in the file as `{ "lab": "<project>", "output": "<tab>" }` (vfx-forge skill, reference/effects/files.md, Textures are addresses): every sync wears it and a pull keeps it. A session sheet or an unuploaded export lasts only this Studio session: list rows still `temporary: true` in the report.

## Tool facts

- `effect_add` takes `values` in the same call: the engine's property names plus the effect's own rows (`EmitCount`, `EmitDelay`, `EmitDuration`). Color and Size are sequences (`[[0, "#ffffff"], [1, "#ff8a1e"]]`), never a bare number.
- **Emitting:** a burst is `Enabled` false with an `EmitCount`; a timed stream is `EmitDuration` with a Rate; `EmitDelay` delays either. A new emitter defaults to Enabled true, Rate 20, which loops forever.
- Run `effect_add`, the rename, then `library_apply` one after another, never in parallel. Rename a new emitter from code before applying, or its path stays `ParticleEmitter#n`; `library_apply` takes a row's full id, never a shortened one.
- From code: set an Attachment's local `Position` after parenting; build instances, then `place(child, parent)`, since the sandbox cannot set `Parent` inside the place. **Never call `ChangeHistoryService:Undo`:** it rolls back many steps but not Destroys.

## Preview

Pass the effect's root as the one target: a Folder, Model, part or attachment plays whole as one emit. `solo: [<path>]` draws only that part at its moment in the whole effect; it is the default way to judge one layer.

- **Camera:** on a pinned tree leave `camera` out. Otherwise `{ "target": [x, y, z], "distance": 10 to 30, "pitch": 5 to 12 }`, 45 to 75 for an ultimate, yaw turned until only sky is behind; pitch 70 for flat rings.
- **Times:** bursts `[0.02, 0.05, 0.1, 0.15, 0.25, 0.4, 0.6, 0.9, 1.3]`; a loop at `[1, 1.4, 1.8]` (it previews full from time 0; `warmup: 0` shows it filling). A pinned root takes at most 4 times, or none: leave `at` out.
- **The answer's `others` must come back empty:** every Enabled emitter in view animates. Point the camera away, or work in a clear spot.
- **Motion:** spin, flow and Distortion fades are judged in a motion map (`motion: { at, span }`), never from still tiles. A rigid spin is an even smear.
- **Dark layers:** judge them against a temporary Part 40 x 30 x 1, Neon, Color #5f5f64 behind the subject, then destroy it.
- **A/B against the user's version:** preview their values and your old ones (one-off `values`) from the same camera and time, name what their change does on screen, then change only what they named.

**Check every preview:**
- the flash reads in the first two frames, and by 0.05 s the colored shape shows around it;
- nothing is cut by the ground, nothing large blinks or lines up, and every layer is gone by the end;
- at a quarter size 2 or 3 big shapes and a traceable outline survive, with one crisp shape over the soft ones (mush or confetti means fewer, larger shapes);
- between tiles 0.1 s apart the biggest element changes shape, and the residue still drifts;
- with a reference, the numbers beside the reference's (`brightness_p50`, `p90`, `saturation_p50`, `black_pct`, `white_pct`), and clipped white only on the focal core (`color.md`, section 5).

## Look rules

- **Timing:** hit layers short, soft and residue layers longer (`layers.md`). In order from the hit: flash, shape and streaks, ground rings, sparks, residue. Gameplay plays faster than a showcase.
- **Ease out:** an expanding shape grows fast and spends most of its life settling. No linear growth on a hit, no InOut on a projectile; in gameplay a mesh appears at once at near full size.
- **Value:** one hue across every value, white to near-black, and the darks make it read (`color.md`).
- **Enter and exit:** burst layers are born visible (a fade-in belongs to loops and late dark smoke), and every layer ends invisible: nothing holds at full size and opacity.
- **Never uniform:** Lifetime and Speed ranges on every layer (not on a clean ring of dots), envelopes on spark and dust Size, different lifetimes per layer.
- **Rotation follows the texture:** -180 to 180 only on round art; flames -15 to 15; streaks fixed; baked light (lit tops, shaded undersides) Rotation 0 to 15, RotSpeed 0.
- **Motion:** Drag rises with Speed, so a fast layer bursts and stops inside the footprint (travel about 1.44 x Speed / Drag).
- **ZOffset** sorts the layers (the kit's values in `layers.md`); a flash inside large mist or swirls goes to 7.5 to 10.
- **Accents flash; the soft layer carries the form.** Held constantly, bright arcs and sparks stack into rings or blobs.
- **Contrast comes from orientation and sparsity, not brightness:** a camera-facing crackle reads over a flat blob; a flat one dissolves into it.
- **Shape says the idea:** fists for a punch barrage, a cross for a cross slash, a crater that follows the hit's angle. One focal point, the brightest and cleanest part. The hero shape is designed, never a plain glow, a bare Neon sphere or a clean geometric ring. Never one ball: a main burst plus 2 or 3 smaller jets.
- **Budget:** bursts emit tens of particles; a Rate stays under about 100; a loop keeps under about 150 particles alive per character (Rate x average Lifetime, summed). A showcase follows its reference's density.
- **Light:** a loop gets a steady PointLight in its mid color; a flash or flicker is a Property Animator.
- **Payoff:** a big charge needs an impact of matching size; a heavy hit gets `camera_shake` exactly at contact.

## Common mistakes

| Mistake | Fix |
|---|---|
| A layer in a new hue or scale from its effect | Read the effect first; match its values, scale the kit |
| Judged with other effects in view | `solo` the layer; the answer's `others` empty |
| Everything bright | Dark backing glow, gradients into the deep shade, inked layers |
| Fire or energy washed out to cream or yellow | `color.md` section 0 inputs; LightEmission 0 on colored layers; the body hue by 20% of life; a soft haze behind; dark needles and an inked rim |
| Saturated fire or sparks fought with yellower textures | LightEmission below 0 with Brightness 15 to 150 |
| The flash hides the subject the reference keeps visible | ZOffset at or below 0 on the flash core |
| A flash that lingers, or impact layers that each last 1 to 2 s | Short lives (`layers.md`) |
| A ring as a camera-facing sprite, or sunk into the ground | A flat VelocityPerpendicular ring |
| A band, ring or swirl of particles that shows gaps | A beam or a mesh (`primitives.md`) |
| A flat ring, slash or beam that vanishes from the side | An edge-on partner (`primitives.md`, Beams) |
| Sparks at constant speed, or flying far past the effect | High Speed with high Drag, Size to 0 |
| A straight line of particles | A host Part shaped like the area |
| Fire, mist or smoke fading as one card | An eroding OneShot sheet |
| Black squares around a star | LightEmission 1; read it back after an `all` apply |
| Flipbook shows one frame, or a burst of identical puffs | OneShot and the right layout |
| Lightning hand-built from sheets | `forge_lightning`; sheets only for crackle |
| A light flash or hit tint written as a game script | A Property Animator |
| Comets or orbiting rocks faked with particles or code | A `forge_mesh` Path or Orbit |
| A hit flash as a Highlight fill, or particles inside Glass | A Color tween; layers out of Glass and distortion boxes (`engine-facts.md`) |
| Distortion leaves a faint shape after the effect | The clock trap (`engine-facts.md`) |
| Cloned a reference effect's emitters and recolored them | Take its timing and roles; fresh textures and numbers |
| Swirls, wisps and arcs turning different ways | One direction, each its own speed |
| A pass that fixes what it names and breaks the rest | A keep list, rechecked after every pass |
| Fixed a finding and never checked again | Lint and run the ground check again; quote the result |
