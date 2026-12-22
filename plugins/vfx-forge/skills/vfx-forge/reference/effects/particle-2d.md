# 2D particles

`particle_2d` is a ParticleEmitter2D, for UI effects in a ScreenGui, SurfaceGui or BillboardGui. Use `particle` for anything in the world. It has `EmitCount`, `EmitDelay`, `EmitDuration` and `TimeScale` like `particle`; its other properties differ, so read its description first:

- `Size` (half the width), `Speed` and `Acceleration` (a Vector2) are in offset pixels; `EmissionOffset` and `EmissionSpread` are fractions of the parent's size; `EmissionAngle` is degrees in the gui's plane; `Blend` (0 normal, 1 additive) stands for `LightEmission`; `FlipbookFramerate` is at most 30. There is no `Texture`, `Orientation`, `Shape` or `ZOffset`.
- **It emits only under a GuiObject,** and in a running game only on a client. `effect_add` finds the nearest one, makes a Frame named `Emitter` in the gui `parent` is in, or makes `StarterGui.ParticleGui.Emitter`. Take the path from the answer.
- **Its image** is `TextureContent`: put a library row on it with `library_apply`. `lab_texture` does not take it.
- **No picture shows it.** A preview names it in `not_shown`, and is refused `not_applicable` when nothing else is left. Check its values with `effect_read`, ask the user to look in Studio, and say you could not see it.
