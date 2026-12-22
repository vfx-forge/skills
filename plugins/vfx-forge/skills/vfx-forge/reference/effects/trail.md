# The Trail (`trail`)

A Trail plays as an effect of its own: an emit switches it on in place, between its two Attachments, and what it drew fades over its own `Lifetime`. Inside a mesh piece, a lightning's `Bolt` folder or a moving part, it draws the piece's path. What to put it on and how to dress it: crafting-forge-vfx skill, `moving-parts.md`.

## Rows

- `EmitDelay` (ranged): seconds before it switches on.
- `EmitDuration` (Duration): seconds it stays on. 0 leaves it on (a trail left on keeps drawing), below 0 keeps it off. The effect lasts the window plus the trail's `Lifetime`, while what it drew fades.
- The trail's own properties (`Lifetime`, `WidthScale`, `Transparency`, `Color`, `TextureMode`, `TextureLength`, `LightEmission`, `MinLength`, `FaceCamera`) are values like any other.
- **Flipbook** rows, shown once the trail has frames (a library flipbook applied with `library_apply`): `FlipbookChangeDuration` (seconds for one full cycle), `FlipbookChangeCurve` (its easing), `SyncDuration` (the cycles play over the effect's duration), `FlipbookLoop` and `FlipbookLoopCount` (cycles to play, 0 repeating until the effect ends). The trail plays its frames in place and gets its authored texture back once the effect ends.
