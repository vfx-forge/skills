# The Screen Effect (`screen`)

A part whose `Enabled` row is on plays as a Screen Effect: each emit holds it in front of the camera, sized to fill the whole view, while the effects under it play (its decals, emitters, Property Animators). It stays only until the last of them finishes, so its children set its length. `effect_add` makes an anchored part at Transparency 1 with no collision, touch or shadow: it shows only what plays on it.

## Rows

- `Enabled`: on makes the part a Screen Effect. Off, it plays nothing.
- `PartDistance` (Distance): studs from the camera the part is held at (default 1.5).
- `PartScale` (Scale): a multiplier per axis on the size that fills the view at that distance.
- `OffsetPosition` (Position): a local offset from that placement, in studs.
- `OffsetRotation` (Rotation): a turn of the part, in degrees per axis.

A part kept outside the Workspace plays on a copy placed in the Workspace. A part under a spin model that is turning plays nothing, since the two would fight over it. `solo` in a preview leaves a Screen Effect out of the preview's copy.

Uses: a full-screen flash (a Decal on the side facing the camera, `Back`, faded by a Property Animator), a vignette or a speed-line overlay during a dash.
