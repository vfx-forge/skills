# effect_preview

Plays private copies of `targets`, of the `selection`, or a throwaway of `id`, with one-off `values` and `modifiers`, and answers one picture of the moments in `at` (1 to 16 effect seconds, in order, tiled left to right, `columns` across). The real instances are never written.

- **One call at a time.** Two share Studio's camera and one fails naming the camera.
- **The target** may be a container that is no effect itself: the root Folder of an effect file, a Model, an Attachment. Everything under it plays as one emit, each effect keeping its `EmitDelay`. `values` and `modifiers` go on effects, not on a container.
- **`others`** counts other emitters, beams and trails in the camera's view within 150 studs. A preview animates every Enabled emitter in the place, so when `others` is not empty the picture shows more than your effect: move to a clear spot or point the `camera` away.
- `next`, when there is one, is the step that is due, with its exact call (plan.md).
- `frames` has an entry for each moment in `at`: `actual`, the effect time its picture shows, or `lost: true` when no picture came. A lost moment keeps its place in the sheet, left empty, and `errors` names it: ask for it again. Its emptiness says nothing about the effect.
- `errors` is what the effect logged and any moment past its end, `duration` how long the effect runs.
- `maxSide` is the picture's longest side (1024 by default, 2048 at most). Sixteen moments at 2048 of a heavy effect can time out: ask for 4 to 8.

## Camera

Without one, the preview frames the effect. `{ "target": [x, y, z], "distance": 20, "yaw": 90, "pitch": 8, "fov": 70 }` looks at a point; `{ "position", "rotation" }` stands at one. It moves Studio's camera for the picture and puts it back. Pitch runs from -89 to 89.

## Time

- **A one-shot** plays from its emit. `delays`, one a target in order, starts each that much later on one clock.
- **A loop** (an Enabled emitter, or an effect switched on to loop) emits the whole time and is warmed up before time 0 by its longest lifetime, so time 0 shows it full. `warmup: 0` shows it filling. A preview of loops alone has no end: every time in `at` is honored.
- A mesh or lightning loop takes no delay; `errors` says so.
- A beam's scrolling texture runs on real time, not the effect's, so it looks several times too fast between two moments in `at`. Work its speed out from TextureSpeed.

## solo

Parts inside the targets to draw alone, while the whole target still plays on one clock, so each part shows at the moment it has in the whole. The camera frames the parts unless you give one.

What it hides is hidden for the picture only. A part it has to keep (it holds a solo part, a solo beam or trail ends at it, or it drives one) is named in `solo.shown`; `solo.hidden` counts the rest. Lights, highlights and guis of the originals, and everything outside the target, still show. To see a part on its own timing, preview it as the target instead. Not with `id`.

## Pinned targets

A target in a tree whose effect file pins a reference is always shown beside it: at most 4 moments in `at` (or none, and the frames give them), then a cell for each element with its numbers. See judging.md. To preview without the reference, take the block out of the file.

## What no picture shows

2D emitters: they come back in `not_shown` (particle-2d.md). Glass refracts, but bends no particle or beam.

`lint: { open }` counts the open findings of a synced tree. `unread` beside it counts textures `effect_lint` has not read yet, so 0 open is not a clean lint until you run it.
