# The Shockwave Line (`shockwave_line`)

A part in the `Lines` folder of a `Shockwave` Attachment. Each emit sweeps a ray origin from the Shockwave Attachment `Length` studs along `Direction` over `Duration` seconds, casting toward the ground at `Rate` rays a second, and drops a copy of the part wherever a ray hits: a line of rocks or cracks along the floor for a dash, a ground slash or a charge. Each piece takes the color, material and transparency of the surface it lands on, settles in, holds, and leaves. Its siblings `shockwave_ring` (a ring of pieces) and `shockwave_debris` (pieces thrown into the air) read the same Shockwave Attachment.

## The Shockwave Attachment

It emits nothing itself; its rows set the rays every piece effect under it casts: `RayDirection` (studs, default 50 down), `RayCollisionGroup`, `FilterTag` with `FilterType` (Include or Exclude parts with that tag), `IgnoreWater` and `IgnoreCanCollide`.

## Rows

- **Emit:** `EmitDelay` (ranged), `Speed` (a multiplier on the line's clock).
- **Sweep:** `Duration` (seconds the sweep takes), `Length` (studs), `Direction` (local, default forward along -Z), `PathCurve` (the easing of the sweep along its length), `SyncPosition` (the sweep reads the origin's position again on every ray, to follow a moving caster).
- **Pieces:** `Rate` (rays a second over the sweep) or `FixedAmount` (that many rays spread evenly over `Duration`, overriding Rate), `Lifetime` (a range: seconds each piece lives), `Rotation` (a random turn of each piece about the surface's normal, in degrees).
- **Size:** `Scale` (an overall multiplier), `MinSize` and `MaxSize` (each piece draws its size per axis between them).
- **Settle:** `OffsetIn` (the local offset each piece settles at), `SizeScaleIn` (the share of its drawn size it settles at), `Transparency` (where a piece on an opaque surface rests before its fade).

A piece that lands on an opaque surface rests at the `Transparency` row; one on a see-through surface keeps that surface's transparency.
