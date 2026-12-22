# The mesh effect (`forge_mesh`)

The rows. The craft is crafting-forge-vfx, meshes.md.

Each emit flies copies ("pieces") of the template part for their `Lifetime`. At most 500 pieces are alive at once across every mesh effect in the place. Past that, new pieces are dropped, so a dense effect looks sparser than its `EmitCount` says.

`effect_add` and an effect file make the plain Mesh, its Orientation None: a MeshPart template, a box at first, holding an empty `EmitOnFinish` folder, whose effects play where each piece ends.

## The template

In an effect file its look is the node's `props`, beside the effect's `values`:

```json
{
  "name": "Shell",
  "effect": "forge_mesh",
  "props": { "MeshId": "rbxassetid://123", "Size": [4, 4, 4], "Material": "Neon", "CastShadow": false },
  "values": { "EmitCount": 1, "Lifetime": [0.3, 0.4], "Size": [[0, 0.4], [1, 1.2]], "Color": [[0, "#8fd0ff"], [1, "#2a5bff"]] }
}
```

- **`MeshId`** is an address, a Lab output or a library row (file-textures.md). **`Shape`** (`"Ball"`, `"Cylinder"`, `"Block"`) takes its place, never both. Neither: a box.
- **`Size`** here is in studs, and left out it is the mesh's own; the `Size` in `values` is a factor on it over each piece's life.
- **Color** is the effect's row. A picture goes on a Decal node under it.
- A mesh Studio cannot fetch is `waiting` and the rest is written.
- A prop the file never gave stays as Studio has it, so a mesh put on with `library_apply` survives a save. One it gave and then drops goes back to a new template's.

Outside a file `library_apply` puts the mesh on, and `studio_execute_luau` sets the part's `Material` and `Size`.

## Appearance over a piece's life

`Size` (3 channels, a factor on the template's size or its SpecialMesh's scale per axis), `Squash` (1 channel: s stretches the piece's up axis by 1 + s, or shrinks it to 1 / (1 - s) below 0, and the other axes take the opposite) and `Transparency` (1 channel) are ValueCurves: time 0 is the spawn and 1 is the end of the piece's life. `Color` is a ColorSequence over the same span.

Write a curve as a number (`"Transparency": 0.2`), as pairs (`"Size": [[0, 0], [0.2, 1.4], [1, 0]]`, linear between keys), or in full: `{ "channels": 3, "linked": false, "keys": [{ "time": 0, "value": [1, 2, 1], "envelope": 0, "left": [[0, 0], [0, 0], [0, 0]], "right": [[0.1, 0.5], [0.1, 0.5], [0.1, 0.5]] }] }`. A handle is `[dt, dv]` from its key. `envelope` widens a key's value by up to that much either way, drawn once per piece. `linked` keeps every channel one curve.

A resize scales `Size`'s curve (every key, envelope and handle, and the curves its modifiers hold), never the template part, as it scales a ParticleEmitter's Size; `Squash` and `Transparency` are ratios and stay.

All four take modifiers whose `from` and `to` are whole curves or sequences. Each piece takes the curve its modifiers reach at its spawn time, so a tween across `EmitDuration` changes what later pieces play, and a randomizer gives each piece its own curve.

## Rows

A row left unset rests where a fresh ParticleEmitter's counterpart does: `Rate` 20, `Lifetime` 5 to 10, `Speed` 5, `Orientation` FacingCamera (one `effect_add` or an effect file makes carries None, its own pose), `Shape` Box, `ShapeStyle` Volume, `ShapeFace` Outward, `ShapePartial` 1, `EmissionDirection` Top, `TimeScale` 1, and 0 or off for the rest of the motion. `EmitCount` is 1, `EmitDelay` and `EmitDuration` 0. Three mean something else: `Size` is 1 as on a particle, but a factor on the template, not studs; `Color` is the template's own color, since it replaces the part's color rather than tinting a texture; `Enabled` is off, since on it starts the effect's own loop.

- Emit: `EmitCount` pieces per emit, `EmitDelay`, `EmitDuration` (seconds emitting at `Rate`, with `Enabled` off; 0 emits `EmitCount` once), `DestroyDelay`. `EmitDelay`, `DestroyDelay` and `FlipbookChangeDuration` are ranged (reference/effects/values.md).
- Emission: `Speed` (a NumberRange, the launch speed along `EmissionDirection`; it is not the clock; hidden and unused under Orbit, which places pieces on the ring, and under Gravity with `OrbitLaunch`, which picks the launch speed itself), `SpreadAngle`, `Lifetime` (a NumberRange, seconds per piece; the effect's duration is its max), `Rotation` (degrees per axis; for a random start, a randomizer on it, `perAxis: true` to draw each axis apart), `RotSpeed`, `Orientation`, `Enabled`, `Rate`. Shape: `Shape`, `ShapeFace`, `ShapeStyle`, `ShapePartial`.
- Motion: `Acceleration`, `Drag`, `TimeScale` (the clock: a multiplier on the effect's time, 0 freezing it; to play a whole effect faster, forces included, raise this), `LockedToPart`, `VelocityInheritance`, `WindAffectsDrag` (`Acceleration`, `Drag`, `VelocityInheritance` and `WindAffectsDrag` are hidden and unused under Orbit), `Turbulence` (studs a piece wanders off its path) and `TurbulenceFrequency` (how fast the wander changes; shown when `Turbulence` is above 0).
- Force (its own card in the Properties window, listed with the effect's rows): `Force` is None, Gravity or Orbit. `ForceTarget` is optional: with none set the force centers on the emitter (the part or attachment the template sits in, or the template itself when loose), about its up axis; set it to an Attachment, BasePart or Model path to center on that instead. With None it is ignored. A target that is gone when the effect emits leaves the force on the emitter, as if none were set; only a target that leaves while pieces fly stops pulling those pieces. To switch a pull off, set `Force` to None. Each force has its own rows, hidden until chosen but still settable:
  - Gravity: `GravityMass` (the pull is mass / d squared, in studs per second squared; it takes modifiers read at each piece's age, and whatever a modifier reaches it never goes below 0), `GravitySoftening` (studs; smooths the pull close to the center so a piece passing through is not flung; at 0 one passing through the center is flung), `OrbitLaunch` (launch each piece sideways at the speed of a circular orbit around the center, in place of `Speed`), `OrbitLaunchScale` (shown with `OrbitLaunch`; the share of that circular speed each piece launches at, default 1: below 1 it falls inward, from about 1.41 it escapes). A piece that spawns at the center, or under a mass of 0, has no circle to fly and keeps its `Speed` launch.
  - Orbit: `OrbitRadius` (studs), `OrbitSpin` (turns per second; negative goes the other way), `OrbitRise` (studs per second the ring climbs along the axis; negative sinks), `OrbitCapture` (how quickly a piece settles onto the ring). Each piece's ring starts at the height it spawned at, and a piece that spawns on the axis takes an angle of its own around it, so the ring fills. `OrbitRadius`, `OrbitSpin` and `OrbitRise` take modifiers read at each piece's age: a tween over the life widens or speeds the ring as the piece flies, a randomizer gives each piece its own. For a tornado set `OrbitRise` to about 5 and tween `OrbitRadius` from 2 to 10 over the life, so each piece spirals up and out.
- Collision: `CollisionMode` Off, Kill, Stop or Bounce. Bounce uses `Bounce` (the share of the speed into the surface that is kept) and `Friction` (the share along it that is lost). `CollisionFilter` is None, Exclude Tag or Include Tag, read with `CollisionFilterTag`; an Include Tag naming no tag acts as None. Also `CollisionGroup` and `CollisionRespectCanCollide`. A piece `LockedToPart` never collides.
- Flipbooks, when the template holds frame sets (`library_apply` puts them there): mesh frames use `FlipbookMode` (OneShot, Loop or PingPong), `FlipbookStartRandom`, `FlipbookReverse`, `FlipbookChangeCurve`, `FlipbookChangeDuration`, `SyncDuration`, `FlipbookLoopCount` and `FrameTransparency`. Material frames use `TextureMode` (the same three modes), `TextureStartRandom`, `TextureReverse`, `TextureFps` (read-only while `TextureSyncDuration` is on) and `TextureLoopCount`.
- Glow, when the template wears a SurfaceAppearance: `SurfaceColor`, `EmissiveStrength`, `EmissiveTint`, listed with the effect's rows.
- Look: `ZOffset` (studs each piece is drawn nearer the camera, below 0 farther; only the drawing order changes), and `Orientation` above.
- Landing: `SurfaceAlign` (None, or which side of a landed piece faces out of the surface: its top lies flat, its front faces out, its back points in), with `SurfaceAlignCurve` and `SurfaceAlignDuration` (seconds the turn takes, 0 snapping), and `SurfaceOffset` (studs a landed piece rests off the surface). `FollowParent` is read by the plugin alone: on, the template stays on its parent's point while you edit; off, you may move it anywhere while pieces still spawn from the parent.

## Motion

`Motion` says how each piece moves after it spawns: `Particle` (the default, flown by Speed, Acceleration, Drag and the Force), `Path` (along a drawn curve) or `States` (through a list of poses). The rows of the other two are hidden until chosen but still settable.

**Path.** Every piece walks one curve, the `Path` value: a list of 2 to 64 anchors, the first the start, each `{ "position": [x, y, z], "left": [x, y, z], "right": [x, y, z] }` in studs in the drawn frame (forward is -Z, up is +Y). `left` and `right` are handles, offsets from their anchor (the incoming and the outgoing one); a handle left out makes that side straight. `effect_set` and an effect file node write it like any value, and `effect_read` answers it in the same form; unset, it is a 10 stud arc forward, bulging up. The Properties window's Edit Path draws it, and Show Paths draws the paths that play.

- `PathEnd`: Free runs the curve as drawn from each piece's spawn frame, the drawn forward (-Z) along `EmissionDirection` (so under Top the curve rises), the shape rows and SpreadAngle placing and turning it; Center stretches and turns it so it ends at the emitter's center; Target so it ends at `EndPoint` (an Attachment or BasePart, followed as it moves; unset, the paths run as drawn).
- `EndRadius` (a range in studs, Center and Target): each path ends that far from the end point, on the side facing its spawn, so paths never cross the middle.
- `Bend`: which way each path's bulge faces about its start to end line. AsDrawn keeps the drawn roll, Outward turns it away from the center, Swirl turns every path the same way round the emission axis, Random rolls each piece at random.
- `Reverse` runs every path from its end to its spawn.
- `Lifetime` is the time a piece walks its path. `Progress` (a one channel ValueCurve, 0 to 1 over that time, a linear ramp by default) says how far along it is, so an ease bends the pace. `AfterPath` Stop holds the piece at the end; Continue flies it on along the path's last direction at Speed for `FlightTime` seconds (a range), and the piece's whole life is the walk plus that flight.
- Size, Squash, Transparency and Color run over the whole life, flight included.

**States.** Each piece moves through the `States` value: up to 32 states sorted by `time` (0 to 1 of the piece's life), each a pose relative to the template (`position` in studs, `rotation` in radians, `spin` in whole turns per axis over the segment arriving at it, `size` a factor on the template's) with its `color`, `transparency`, `reflectance`, `material` and `easing` into it, and optional `surface`, `decals`, offsets and per-piece randomizers. The full shape is in the row's description (`effect_read` with `targets`); the Properties window's Edit States builds it from copies of the template. Under States the `Size`, `Transparency` and `Color` curves and `Orientation` are hidden, since the states carry them, and `StateOrientation` turns each piece's mesh: None (as it launched), FacingCamera or FacingCameraWorldUp. The shape rows, SpreadAngle and Face turn the whole list about each spawn, so the states fan out with the emission.
