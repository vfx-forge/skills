# Primitives

Pick the primitive by the shape, before the role. Particles are flat cards for accents, the small scale and soft volumes (`layers.md`). A band, stream or ring with flow is a beam (particles show gaps). A body with depth (a shell, a dome, a swirl around a core, a rock) is a mesh. A bolt is `forge_lightning`.

`effect_read` with `kinds: true` lists every id; the rows are in the vfx-forge skill's reference/effects pages. This file is the craft.

| Shape | Effect id |
|---|---|
| Soft volumes, sparks, specks, smoke, flashes | `particle` |
| A band between two points: a beam attack, a light shaft, a ring, a wind spiral | `beam` |
| A ribbon behind a moving part | `trail` |
| Pieces with depth: shells, spikes, crescents, rocks, comets, orbiting matter | `forge_mesh` |
| A lightning bolt, an arc between two points, a strike from above | `forge_lightning` |
| A light flash or flicker, a hit color tween, any property over time | `animator` (Property Animator) |
| A whole Model turning and scaling: a rune circle, a rock ring | `model_spin` |
| Rocks or cracks along the ground: a ring, a line, flying debris | `shockwave_ring`, `shockwave_line`, `shockwave_debris` |
| The camera: a shake, something held over the whole view | `camera_shake`, `screen` |
| Slow motion, a speed-up or a hit-stop over a phase | `controller` |
| A sound timed to the effect | `sound` |
| Particles on a UI element | `particle_2d` (vfx-forge skill, reference/effects/overview.md, 2D emitters) |

`mesh`, `lightning` and `bezier` are the legacy Mesh, Lightning and Bezier, kept for places that use them: read and tune them, never add them.

## Particles

Before its numbers, a particle layer needs a host (a Part shaped like the area; an Attachment for one point; a Sphere Part for specs converging or bursting in depth) and an orientation (FacingCamera for soft volumes and sparks, VelocityPerpendicular for flat rings, cracks and slashes, VelocityParallel for streaks and upright sheets, FacingCameraWorldUp for ground fire and smoke).

## Beams

- Start at Width 3 to 30, LightEmission 0.3, Brightness 1 to 10, TextureMode Stretch, TextureSpeed 1 (the way the energy travels; about 0.1 for ambience), Segments 10, FaceCamera false, Transparency fading toward both ends. CurveSize0 and CurveSize1 bend it (10 and -2 bends one way, then back).
- **Never one scrolling texture alone:** 2 or 3 beams on the same Attachments with different textures, the inner one fastest, speeds within 0.7x to 2x of each other, TextureLength ratios that are not whole numbers. Change Width or Transparency over time so the silhouette moves too. A colored beam over a larger black one (ZOffset 1 over -1) gets an inked edge.
- End a beam attack by shrinking its Width to 0, never right as the explosion lands.
- **Beam ring:** N beams around a circle of radius r, each from one attachment to the next in the direction of travel, every attachment's X axis along the ring: CurveSize0 = CurveSize1 = 4/3 x r x tan(90 / N degrees), so 0.552 r for four quarter arcs (Segments about 10 each) and 1.33 r for two halves (20 or more). Recompute CurveSize (studs) when the ring's size changes. `TextureOffset` lines the beams' textures up into one band; rings at several radii, faster inside, make a turning disk.
- Width, CurveSize, Transparency and TextureSpeed take modifiers over the beam's `EffectDuration`: it grows, bends and thins without a script.

**A flat shape vanishes edge-on:** a FaceCamera false beam, and a VelocityPerpendicular ring, disk or slash. One that carries the silhouette gets a partner that reads from the side: a second beam turned 90 degrees about its axis, a camera-facing glow on the same footprint, or a mesh band (a light shaft is two crossed beams and a glow at its base). Ground rings stay flat. Check at pitch 5 and 70.

## Trails

A Trail between two Attachments across a moving body (an orbiting rock, a comet, a weapon); their gap is its widest. Lifetime is its length (about 0.2 s snappy, up to about 1.5 s for a tail); WidthScale 1 to 0; Transparency from the head to 1 with keypoints spread along it (two close keypoints leave a hard edge). TextureMode Wrap with TextureLength in studs keeps a pattern steady while the trail grows; Stretch suits one gradient only. A preview draws a trail: judge its length and fade in still tiles.

## Meshes (`forge_mesh`)

Each emit flies copies (pieces) of a template part (vfx-forge skill, reference/effects/mesh.md). At most 500 pieces are alive in the place.

- **Pose:** a ring, slash or shell keeps its own pose: Orientation None.
- **Material:** Neon for glowing rings, spikes and crescent swirls (`engine-facts.md`, Color; colors by `color.md`, 0b). A texture switches a Neon MeshPart's glow off, so a glowing textured mesh wears a Decal or a SurfaceAppearance. Glass for a refracting bubble or a shell of shards, kept brief, since particles inside it vanish. CastShadow false on every visible effect part: a glowing body that throws a shadow reads as solid.
- **Growth:** a shape that grows to a size and holds it overshoots: Size about 1.2 at 0.15 of its life, 1.0 by 0.3.
- **Textures:** a mesh's texture cannot scroll. Animate it with frames: a Material or flipbook row through `library_apply`, or a mesh sequence row for per-frame meshes.
- **Path:** `Motion` Path walks each piece along the `Path` curve, written like any value. Free runs it as drawn from each spawn, its drawn forward along EmissionDirection; Center stretches each path from its spawn to the emitter's center; Target to `EndPoint`. `Bend` Swirl turns every path the same way round the emission axis.
- **Comets into a core:** a Part around the core as the host, as big as the start radius, with `Shape` Sphere and `ShapeStyle` Surface, so every comet starts on the shell; `Motion` Path, `PathEnd` Center, `Bend` Swirl, Orientation None, and a Trail inside the template. From an Attachment, or any spawn at the center, the paths have no length and the comets never move; a Volume shape starts some of them next to the core.
- **States:** `Motion` States moves each piece through a list of poses: a rune that unfolds, a blade that sweeps and snaps back.
- **Force:** Orbit circles pieces about the emitter's (or `ForceTarget`'s) up axis. A tornado: `OrbitRise` about 5 and `OrbitRadius` tweened 2 to 10 over the life. Matter spiraling into a core: `OrbitRadius` tweened down, or Gravity with `OrbitLaunch` at an `OrbitLaunchScale` below 1.
- **Ground:** `CollisionMode` Bounce for rocks that land; `SurfaceAlign` lays a landed piece flat.
- **Glass lens:** a Glass part with a Highlight child at Fill and OutlineTransparency 1, Transparency above 1 (`engine-facts.md`, Glass and distortion). What it bends is Neon or decal geometry behind it. Keep it near the frame's center and judge color with it in (about 5 to 7% darker). Move layer hosts out of its box, or waive `glass_over_layers` with what the reference shows.

**Orbiting matter with particles:** a particle spins about its texture's center only, so a dot or short arc drawn near the frame's edge, spun by RotSpeed at Speed 0.001, travels a circle. Several such layers, smaller and faster inside, all turning one way, read as an orbiting disk.

## Lightning (`forge_lightning`)

A mesh bolt from its attachment to an end (vfx-forge skill, reference/effects/lightning.md); `Jagged` 0.05 to 0.2 and `Detail` 8 to 24 read as lightning. Build a strike as a bolt with an impact flash and sparks in its `EmitOnImpact` folder, and its riders (lights, beams, emitters, a Highlight) in `Bolt`. Keep particle arcs for crackle around it (`layers.md`, Arcs).

## Property Animator (`animator`)

Drives one property of its `Target` (empty: its parent) with a modifier stack, played when its parent effect emits (vfx-forge skill, reference/effects/animator.md). It replaces a game script for a light flash (a PointLight's Brightness up fast, down over 0.1 to 0.3 s) or flicker (a randomizer, `Loop`), a hit on a target (its Color tweened and back, never a Highlight fill), an impact frame (a ColorCorrectionEffect's Saturation to -1 and Contrast up for 1 to 3 frames), and any part's Transparency or Color.

## The rest

- **`model_spin`:** a Model that turns by `SpinTurn` over `SpinDuration` and scales by `Scale` (vfx-forge skill, reference/effects/spin.md): a rune circle that turns once, a rock ring that rises and spins.
- **`shockwave_ring` and `shockwave_debris`** raycast the ground and take its look: use them for any slam on solid ground. Their defaults are small and slow; for a slam set the ring to Radius 6 to 12, Segments 10 to 16, Lifetime [1, 1.5], and the debris to Amount [8, 14], Lifetime [1, 1.5], Airtime [0.4, 0.6]. `effect_add` answers the path of the Part it made; set that Part.
- **`shockwave_line`** drops pieces along a sweep of the ground for a dash or a ground slash (vfx-forge skill, reference/effects/shockwave-line.md). Pieces that appear from nothing read cheap: land a shake or a flash on them.
- **`camera_shake`:** heavy impacts only, exactly at contact: Amplitude 1 to 3, FadeInTime 0 to 0.05 (its default ramps in over 0.3 s), SustainTime 0.1 to 0.3, FadeOutTime 0.3 to 0.8.
- **`screen`:** a part held over the whole view while the effects under it play (vfx-forge skill, reference/effects/screen.md): a full-screen flash, a vignette, speed lines during a dash.
- **`controller`:** multiplies the clock of every effect in its `Scope` by `TimeScale` over its `EmitDuration`, and can tween it: a hit-stop or slow motion over one phase. Never per-emitter TimeScale.
- Effects with an `Enabled` row: `Enabled` is the one switch; `EmitDuration` turns it on for that many seconds when emitted.
