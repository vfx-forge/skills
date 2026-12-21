# Charge, implosion, explosion

For any charge-and-release effect (a power charge, an energy bomb, a spirit-bomb style blast) or a realistic explosion. Values are for a blast about 30 studs wide; scale Size, Speed and Acceleration together.

When the user points at another effect (in a place, or from another engine), take its **timing, roles and order** and rebuild each idea with fresh textures and your own numbers: never clone its emitters, texture ids or parameters. Inventory it element by element and compare against the inventory after every pass, never by overall impression (`../reference-match.md`, Inventory).

## Timeline

One emit plays everything, each phase's offset in its layers' `EmitDelay`. Never fire everything at once.

| Phase | Time | Job |
|---|---|---|
| Charge-up | 0 to 0.55 s | everything flows into the core and turns one way |
| Implosion | 0.6 to 0.8 s | a multi-step inward flash, each step smaller |
| Dark pause | to 1.04 s | near-nothing on screen; it sells the blast |
| Explosion | 1.04 s | flash, shape, ground, specs, fire, then smoke |
| Aftermath | to about 2.4 s | only the scorch and a faint haze |

## Charge-up

- **Swirl (the form):** thin crescent and swirl textures, flat (VelocityPerpendicular, Top, Speed 0.01); one soft, nearly transparent ink swirl carries the shape.
- **Bright arcs (accents):** life 0.1 to 0.15, Rate about 4, only a 0.25 s window, RotSpeed -1000 to -1600. Long frequent arcs stack into bright concentric rings that fight the core.
- **One rotation direction:** every swirl, wisp and arc turns the same way (negative RotSpeed), each at its own speed. A layer that does not turn looks pasted on.
- **Inward specs:** a **Sphere** Part host about 35 studs wide, Inward, Speed 60 to 100, **Drag about 7.6** so they slow as they arrive, Rate 25 to 40 for only the first 0.28 s; streak specs, a few embers, soft dots. A flat ring host reads as a decal on the floor.
- **Mini specs** leak out of the core: a small Sphere host, Outward, Speed 4 to 14, slight rise, Size about 0.4 (smaller never registers).
- **Spiral comets:** a Path mesh on a sphere shell around the core (`../primitives.md`, Meshes, Comets into a core), on a host Part of its own.
- **Core light:** one growing core orb, a widening horizontal glare, a flickering flare streak and a small glint, and PointLight flashes from Property Animators, each brighter toward the implosion.
- **Lens play:** faint lens-flare ghost textures (Rotation -90) and a chromatic ring centered on the core as a halo; a ghost offset in the world reads as a stray object.
- **Edge wisps:** on a Disc host, Inward, a looping line texture at LightEmission -1 plus a light copy, turning with the swirl.
- **Floor:** dust rolls out (Left, spread 15 x 180); charge mist invisible for its first 18% of life so the center stays clean.
- **Distortion:** a flat Ring at Strength 0.5, Scale shrinking 2 to 0.35 over the charge.

## Implosion

A thin anamorphic line (Squash to -0.5), a soft star, a quick burst and a glow, then a smaller orb and a tiny twinkle, after the swirl collapses. A short lens distortion, a light shake and a light flash. **ZOffset 7.5 to 9**, over every mist and swirl.

## Explosion

- **Flash (first 0.1 s):** a blurred star, a thin anamorphic line, short chromatic rays (0.08 s), a soft bloom, **ZOffset 8 to 10.**
- **Fire body right after it:** a bright, dense soft smoke puff at LightEmission 1, Brightness 5, about 6 puffs, life 0.5 to 0.75, rising. Without it the center is a hollow dark ring.
- **Shock:** a chromatic ring dead by 45% of its life, a blurred sphere, a floor ring, and a Bubble distortion with its box clear of the layers' hosts.
- **Ground, all flat:** a rim flash then the fill, a fractured shockwave and an energy burst at LightEmission -2, thin light outline rings, a dark scorch that fades in.
- **Lightning:** sparse camera-facing crackles on a Disc host (Rate about 15) over 0.3 to 0.4 s; flat lightning dissolves into the blob.
- **Specs in three tiers** inside the footprint (travel about 1.44 x Speed / Drag): fast short sparks (Speed 110 to 220, Drag 16), slower specs and embers (Sphere host, Speed 50 to 110, Drag 6), a few falling motes.
- **Fire into smoke:** bright layers first; mist turns from light hue to deep; dark layers start 0.1 to 0.2 s later, **fade in over their first 30% of life** and end at Transparency 0.85 to 0.95.
- **Debris:** a few rocks with short trails, low arcs.
- **Never one ball:** a main burst plus 2 or 3 smaller jets on hosts turned to other angles, a frame or two later, balanced but never mirrored. A circle, an ellipse or a mirror image at the peak fails.

## Realistic fire and smoke

Read the reference's density first.
- **Sparse:** soft, wispy, desaturated mist textures that dissolve in their own frames, never hard-silhouette puffs; specs in three sizes; one focus per phase (flash, a fireball wider than tall with ragged edges, then a translucent smoke column about its size). Main layers hold 6 to 16 particles, about 18 emitters in all.
- **Dense:** a busy, grainy fireball full of sparks, up to about 150 emitters: `../reference-match.md`, What frames hide.
