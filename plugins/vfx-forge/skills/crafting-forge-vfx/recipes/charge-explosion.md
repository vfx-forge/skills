# Charge, implosion, explosion

For a charge-and-release effect: a power charge, an energy bomb, a big blast. Values are for a blast about 30 studs wide; scale Size, Speed, Acceleration and ZOffset together. A realistic explosion is `realistic-blast.md`.

When the user points at another effect, take its timing, roles and order and rebuild each idea with fresh textures and your own numbers; never clone its emitters.

## Timeline

One emit plays everything, each phase's offset in its layers' `EmitDelay`.

| Phase | Time | Job |
|---|---|---|
| Charge-up | 0 to 0.55 s | everything flows into the core and turns one way |
| Implosion | 0.6 to 0.8 s | a multi-step inward flash, each step smaller |
| Dark pause | to 1.04 s | near nothing on screen; it sells the blast |
| Explosion | 1.04 s | flash, shape, ground, specks, fire, then smoke |
| Aftermath | to about 2.4 s | only the scorch and a faint haze |

Preview it at `[0.2, 0.5, 0.7, 0.95, 1.06, 1.1, 1.2, 1.4, 1.8, 2.4]`.

## Charge-up

- **The form is a swirl:** thin crescent and swirl textures, flat (VelocityPerpendicular, Top, Speed 0.01); one soft, nearly transparent ink swirl carries the shape. Every swirl, wisp and arc turns the same way, each at its own speed.
- **Bright arcs are accents:** life 0.1 to 0.15, Rate about 4, only a 0.25 s window, RotSpeed -1000 to -1600. Long frequent arcs stack into bright rings that fight the core.
- **Inward specks:** a Sphere Part host about 35 studs wide, Inward, Speed 60 to 100, Drag about 7.6 so they slow as they arrive, Rate 25 to 40 for only the first 0.28 s. A flat ring host reads as a decal on the floor.
- **Specks leaking out of the core:** a small Sphere host, Outward, Speed 4 to 14, slight rise, Size about 0.4 (smaller never registers).
- **Spiral comets:** comets into a core (`../meshes.md`, Moving it), on a host Part of its own.
- **Core light:** one growing orb, a widening horizontal glare, a small glint, and PointLight flashes from `animator`s, each brighter toward the implosion.
- **Light pillars** around a caster: 8 vertical beams from below the ground to above the head, Width 10, TextureLength 0.3, TextureSpeed 1.5, Transparency [[0,1],[0.1,0.18],[0.25,0.15],[0.5,0.43],[0.75,0.72],[1,1]], LightEmission 0, Brightness 1, deep tone.
- **Floor:** dust rolls out (Left, spread 15 x 180); charge mist invisible for its first 18% of life so the center stays clean.

## Implosion

After the swirl collapses: a thin horizontal line (Squash to -0.5), a soft star, a quick burst and a glow, then a smaller orb and a tiny twinkle. A light shake and a light flash. ZOffset 7.5 to 9 lifts these over the mist and swirls; keep it under the nearest camera's distance.

## Explosion

- **Flash, first 0.1 s:** a blurred star, a thin horizontal line, short rays (0.08 s), a soft bloom, ZOffset 8 to 10.
- **Fire body right after it:** about 6 dense, shaded smoke puffs in one deep color at LightEmission 0, Brightness 10 (`../color.md`), life 0.5 to 0.75, rising. Without it the center is a hollow dark ring.
- **Shock:** a ring dead by 45% of its life, a blurred sphere, a floor ring.
- **Ground, all flat:** a rim flash then the fill, a fractured shockwave and a burst at LightEmission -2, thin light outline rings, a dark scorch that fades in.
- **Lightning:** `forge_lightning` for bolts; for crackle, sparse camera-facing arcs on a Disc host (Rate about 15) over 0.3 to 0.4 s.
- **Specks in three tiers** inside the footprint: fast short sparks (Speed 110 to 220, Drag 16), slower ones and embers (Sphere host, Speed 50 to 110, Drag 6), a few falling motes.
- **Fire into smoke:** bright layers first; dark layers start 0.1 to 0.2 s later, fade in over their first 30% of life and end at Transparency 0.85 to 0.95.
- **Debris:** a few mesh rocks with short trails, low arcs; `shockwave_debris` on solid ground.
- **Never one ball:** a main burst plus 2 or 3 smaller jets on hosts turned to other angles, a frame or two later, balanced but not mirrored.
- **Contact:** `camera_shake` exactly at the blast, sized to the charge.
