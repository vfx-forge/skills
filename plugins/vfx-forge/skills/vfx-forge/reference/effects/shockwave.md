# Shockwaves: ring, line, debris

Pieces that cast rays at the ground and take its color, material and transparency: use them for a slam, a dash or a charge on solid ground. In the air, or on ground a ray does not reach, they make nothing.

| Effect | Makes |
|---|---|
| `shockwave_ring` | rocks around a circle |
| `shockwave_line` | rocks or cracks along a sweep |
| `shockwave_debris` | pieces thrown into the air that land |

A piece plays only from its own folder, `Rings`, `Lines` or `Debris`, inside a `shockwave` node, which is an Attachment and sits in a Part. In an effect file:

```json
{ "name": "Slam", "effect": "shockwave", "children": [
  { "name": "Rings", "class": "Folder", "children": [
    { "name": "Rocks", "effect": "shockwave_ring", "values": { "Radius": 8, "Segments": 12, "Lifetime": [1, 1.5] } } ] },
  { "name": "Debris", "class": "Folder", "children": [
    { "name": "Chunks", "effect": "shockwave_debris", "values": { "Amount": [8, 14], "Lifetime": [1, 1.5], "Airtime": [0.4, 0.6] } } ] } ] }
```

`effect_add` with a piece's id makes the Attachment and the folder around it and answers the piece's path. The `shockwave` node emits nothing itself; its rows set the rays: `RayDirection` (default 50 studs down), `RayCollisionGroup`, `FilterTag` with `FilterType`, `IgnoreWater`, `IgnoreCanCollide`.

The defaults are small and slow. For a slam: the ring at `Radius` 6 to 12, `Segments` 10 to 16, `Lifetime` [1, 1.5]; the debris at `Amount` [8, 14], `Lifetime` [1, 1.5], `Airtime` [0.4, 0.6]. Pieces that pop out of nothing read cheap: land a flash, dust or a shake on the same moment.

## Rows

- **Shared:** `EmitDelay`, `Lifetime` (a range), `Transparency` (where it rests on an opaque surface).
- **Ring and line:** `MinSize` and `MaxSize` (per-axis draw), `OffsetIn` (where a piece settles), `SizeScaleIn` (the share of its size it settles at).
- **Ring:** `Radius`, `Segments` (rays around it), `Speed` (its clock).
- **Line:** `Duration` (seconds of the sweep), `Length`, `Direction` (local, forward by default), `PathCurve` (its easing), `Rate` (rays a second) or `FixedAmount` (that many over the sweep), `Rotation` (a random turn about the surface's normal), `Scale`, `SyncPosition` (follows a moving caster).
- **Debris:** `Amount` (a range), `Size`, `SizeScale`, `Airtime`, `LinearMagnitude` and `AngularMagnitude` (launch and tumble), `MinDirection` and `MaxDirection` (the launch per axis), `InheritanceEnabled` and `InheritanceRadius` (takes the look of parts nearby).
