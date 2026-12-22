# The lightning (`forge_lightning`)

Each emit strikes `Count` bolts (1 to 5) from the lightning's Attachment to an end, each with its own shape and timing.

**A strike that reads:** `Jagged` 0.05 to 0.2, `Detail` 8 to 24, `Width` 0.3 to 1.5, `Style` Glow, `Appear` Strike, `Hold` 0.05 to 0.15 with one `Restrikes`, `Disappear` Thin, `Light` 4. Put an impact flash and sparks in `EmitOnImpact` and the riders in `Bolt`. The bolt is thicker than its forks, and every strike has another shape. For crackle on a surface use particle arcs instead (crafting-forge-vfx, particles.md).

`effect_add` makes an Attachment named `ForgeLightning` holding an `End` Attachment 20 studs below it and three folders: `EmitOnImpact`, `Bolt` and `EmitAlong`. Every row below takes `effect_set` values; most take modifiers, so a randomizer gives each bolt its own value. Each row's own description comes from `effect_read` with `targets`.

## Rows

- **Emit:** `EmitDelay` (ranged), `EmitDuration` (seconds the lightning keeps striking at `Rate` when emitted; 0 emits once), `Count`, `Enabled` (keeps striking on a loop), `Continuous` (one bolt that stays and keeps moving while the loop or the duration runs, instead of a new bolt at the rate), `Rate` (emits a second; 2 to 10 crackles).
- **Path:** `Target` says where the bolt ends: `End` runs to `EndPoint` (an Attachment anywhere in the place, followed as it moves) or, without one, to the `End` Attachment inside it; `Ground` strikes the nearest surface within `Reach` studs below (nothing found, it ends in the air); `Direction` shoots `Length` studs along the Attachment's up axis, each bolt tilted up to `Spread` degrees. `Jagged` (0 to 0.5, how far the zigzags stray as a share of the length; 0.05 to 0.2 reads as lightning) and `Detail` (2 to 32 segments; 8 to 24 looks right). `Path` is the curve the bolt follows from start to end, stretched to wherever the end is, written as the mesh's Path is (reference/effects/mesh.md, Motion); two anchors and no handle keep it straight.
- **Shape:** `Shape` None starts every bolt at the Attachment; Box, Cylinder, Disc or Sphere starts each bolt somewhere in the part the lightning sits in, anew on every strike, with `EmissionDirection`, `ShapeStyle`, `ShapePartial` and `ShapeFace` (Direction only: out of the shape, into it, or either).
- **Offset:** `StartOffset` and `EndOffset` move the start and the end in studs along the Attachment's axes; a randomizer scatters them.
- **Motion:** `Motion` Jitter takes a new zigzag `Jitter` times a second (0 keeps one shape); Flow slides the kinks along the bolt at `FlowSpeed` bolt lengths a second (negative flows back).
- **Forks:** `Forks` (0 to 8 branches from the middle of the bolt), `ForkLength` (a share of the bolt's length), `Latch` (branches bend onto a surface within that many studs of their tip and strike it).
- **Look:** `Style` Tube (the bright core alone), Glow (the core in a soft shell of the bolt's color, its strength `Glow` 0 to 1) or Segments (blocky parts, which also work where meshes are not allowed); `Width` (studs where it starts; 0.3 to 1.5 for most bolts) and `Taper` (each tip's width as a share of the start's).
- **Color:** `Gradient` (a ColorSequence from the origin to the tip), `Heat` (0 makes the core the bolt's color, 1 a white center with the color only in the glow), `GradientRestart` (each fork starts the color over).
- **Light:** `Light` (the brightness of a light flashed at the bolt's middle; 2 to 10 lights the scene, 0 none) and `LightColor`.
- **Timing of one bolt:** `Appear` Instant, Grow (drawn from the origin out) or Strike (a faint leader, then the flash), over `AppearTime` with `AppearCurve`; `Hold` (seconds the whole bolt stays) with `Restrikes` (times it blinks out and strikes again in a new shape while it holds; 0 to 3); `Disappear` Thin, Fade, Retract (lets go of the origin first) or Recoil (pulls the tips back), over `DisappearTime` with `DisappearCurve`.
- **Impact:** `ImpactFacing` turns what `EmitOnImpact` plays: Surface lies it on what was hit, Bolt points it along the bolt, Upright keeps it level.

## Folders

What the folders hold plays off a copy when the lightning plays it.

- `Bolt`: rides the bolt. A Highlight (one), PointLights and SpotLights, Beams laid along its segments, ParticleEmitters spread over its joints (up to 5 points a bolt, their Rate split between them), and Trails at its head. Anything else in it is refused.
- `EmitAlong`: ParticleEmitters re-emitted along the bolt; anything else plays once a strike.
- `EmitOnImpact`: effects played at each end that strikes something, turned by `ImpactFacing`.
- `EmitOnStart`, `EmitAtTip` and `EmitOnFinish`, made by hand when wanted: played at each bolt's start as it strikes, at its tip (following it as it grows), and at the lightning's Attachment when the bolt is gone.

An instance that is not Archivable cannot ride: it is left out.
