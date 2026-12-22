# effect_lint

`targets` or `selection: true`: every instance in those trees is read, nothing is rendered. `findings` lists each open one as `{ check, path, facts }`. They are facts, not verdicts: fix it, or waive it with what you saw.

| Check | Says | Usual fix |
|---|---|---|
| `ground_cut` | a camera-facing emitter's visible radius (`peak_size`) is more than its height above the ground | raise the host, shrink the peak Size, or lay it flat |
| `streak_across` | a VelocityParallel emitter whose texture is long along its vertical axis, with no Rotation of 90 or -90: it flies sideways | Rotation 90 |
| `squash_long` | Squash above 0 on a texture already twice as long as wide | Squash 0, or a rounder texture |
| `even_lifetime` | Lifetime Min equals Max, so a burst dies in one frame | a range |
| `plays_nothing` | from plugin 3.7.1: a mesh effect, bezier, lightning or sound with `EmitCount` 0 that has an `EmitDuration` or is Enabled (`help`). Rate does not make up for it | EmitCount 1 or more; to keep it off, EmitDuration 0 and Enabled off |
| `no_fade` | Transparency under 0.95 at both its start and its end | fade it, or shrink it to 0 and waive |
| `highlight_fill` | a Highlight whose fill draws over the emitters, beams and trails near its part | FillTransparency 1, or a Color tween |
| `glass_over_layers` | a Glass part or distortion holds a layer or stands before one: particles and beams there vanish | move the host out |
| `distortion_in_attachment` | a Distortion in an Attachment, in a version that does not follow it | ask the user to update the battery |
| `unnamed_texture` | a synced node wears another texture than its file names | put the texture in the file |
| `order_flips` | on the root: many layers that a `ZOffset` lifts over a layer on another center, in front from one side and behind from another (`layers` of `of`, `examples`) | put them on one center, or make the ZOffset difference larger than the distance `apart` |
| `past_camera` | a layer whose `ZOffset` reaches past the camera where a player can stand (`zoffset`, `camera_distance`): it is not drawn there | a ZOffset under `camera_distance` |
| `still_cards` | on the root: layers that are one particle standing still for long, which read as a card hung in the air (`layers` of `of`, `examples`) | a slow RotSpeed, a flipbook, or a few particles at a time |
| `unpreviewed_change` | an element of a pinned tree changed since its last preview cell | preview it; it cannot be waived |

`glass_over_layers` looks from the pinned block's camera, or Studio's. The size of a `ZOffset` is no finding by itself.

**`unread`:** textures whose shape has not been read, so `streak_across`, `squash_long` and `ground_cut` did not run on them. `not_read` clears by linting again (a call reads up to 64 in 15 seconds). `unreadable` stays for the session: judge those by eye.

**A pinned tree** adds `pinned`: the gate and, for each element, `exists`, `changed`, its `last` cell and `scheduled`, the share of its `from` to `to` in which its nodes play at all. Under 1, part of the span is empty.

Every sync line carries the tree's open findings (`lint: 3 open: streak_across x2, ground_cut`) and says how many textures were not checked yet; run `effect_lint` for those.

## Waiving

On any node of the effect file, an import included, with a reason of 8 to 200 bytes:

```jsonc
"waive": { "even_lifetime": "a strobe: every flash lives one frame" }
```

A waived finding moves to `waived`. One whose check no longer fires is in `stale_waivers`: take it out. An import's waivers apply to the root of the tree it builds. A pull keeps them. Instances no file made waive nothing. The checks a save makes (`needs_plan` and the like) are waived in the plan instead: plan.md.
