# The spin model (`model_spin`)

Any Model that is not a mesh effect (a Model with `Start` and `End` parts is Mesh legacy) plays as a spin model, named Model: each emit turns the whole Model and scales it, then puts it back. A rune circle that turns once, a ring of rocks that rises and spins, a weapon model that sweeps.

## Rows

- `SpinTurn` (Turn): degrees the Model turns in all over its duration, per axis.
- `SpinDuration` (Duration): seconds the turn takes at a Speed of 1. The scale runs over it too.
- `SpinSpeed` (Speed): a multiplier on how fast the turn is made, never how far: the turn always completes. Its default modifier ramps it in from 0 over 0.1 s.
- `Scale`: the Model's scale factor over the spin; give it modifiers to grow or shrink the Model over `SpinDuration`.
- `EmitDelay` (ranged), `SyncPosition` (the Model follows its parent's position for the whole emit).
- `ResetOnFinish` (default on) puts the pivot and scale back once the emit ends; `ResetDelay` holds the finished pose that many seconds first.
- `SpinRotation` (Rotation) is a rate in degrees a second, shown only on a Model that still stores one or whose rate a modifier drives; such a Model plays its rate, not its turn. Write `SpinTurn` on a new one.

The emit ends once both the scale and the turn (with its `ResetDelay`) have ended. An emit while the last one still holds the Model is dropped: it plays nothing. A controller's TimeScale reaches the scale and the turn alike.
