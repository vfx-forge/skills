# Camera and time: shake, screen, hit-stop

A pinned element cannot judge these: they add nothing to a crop. Check them in whole pictures, or ask the user.

## camera_shake

For heavy impacts, starting exactly at contact. `Amplitude` 1 to 3, `FadeInTime` 0 to 0.05 (its default ramps in over 0.3 s, which reads late), `SustainTime` 0.1 to 0.3, `FadeOutTime` 0.3 to 0.8. `Frequency` is how jerky it is; `PositionInfluence` and `RotationInfluence` weigh the axes; `FalloffEnabled` with `FalloffDistance` weakens it with distance.

## controller

Multiplies the clock of the effects in its `Scope` by `TimeScale` over its `EmitDuration`: a hit-stop, slow motion or a speed-up over one phase. `TimeScale` takes modifiers. `Scope` is Parent, ParentAndDescendants (default), Descendants or Global. Use it instead of a TimeScale on every emitter.

## screen

A part whose `Enabled` row is on: each emit holds it in front of the camera, sized to fill the view, while the effects under it play, so its children set its length. A new one is at Transparency 1 and holds a ParticleEmitter that plays for 3 seconds: take that emitter out (`studio_execute_luau`) unless you want it.

- `PartDistance` (studs from the camera, 1.5), `PartScale` (per axis), `OffsetPosition`, `OffsetRotation`.
- A flash: a Decal on the side facing the camera (`Back`), faded by an `animator`. Also a vignette, or speed lines during a dash.
- `solo` leaves it out of the picture. Under a spin model that is turning it plays nothing.

An impact frame needs none of these: an `animator` on a ColorCorrectionEffect, Saturation to -1 and Contrast up for 1 to 3 frames (animator.md).
