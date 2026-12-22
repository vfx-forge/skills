# The effect tools

An **effect** is a kind of thing VFX Forge plays, with an id: a built-in (`particle`, `beam`, `trail`, `forge_mesh`, `forge_lightning`, `model_spin`, ...) or a custom effect written as a ModuleScript. An **effect instance** is an instance in the place that plays as one, named by its path. `lightning` and `mesh` are the old versions, kept for places that use them; add new work as `forge_lightning` and `forge_mesh`.

| Looking for | Page |
|---|---|
| `effect_preview`: moments, loops, camera, `solo`, `others` | preview.md |
| A pinned preview's cells and numbers, `motion`, `effect_reference`'s answer | judging.md |
| What an `effect_lint` check means, and waiving one | lint.md |
| How values and modifiers are written | values.md |
| Effect files and `effect_sync` | files.md |
| The plan of a file, and what `needs_plan`, `needs_view`, `needs_versions`, `needs_decision` ask | plan.md |
| `lab_texture`, `lab_restore` | lab-sheets.md |
| Custom effect code | code.md, then sdk.md |
| A complete call of each kind | examples.md |
| 2D particles for UI | particle-2d.md |
| Rows of one effect | mesh.md, lightning.md, trail.md, animator.md, spin.md, shockwave.md, camera.md (shake, hit-stop, screen flash) |

## Reading

`effect_read`, by what you pass:

- **Nothing:** a summary. `custom` lists the custom effects (a failed one has `state: "failed"` and `error`), `roots` the containers that hold effects, each with counts by kind, `lighting` the place's technology, or `technology_readable: false` (ask the user when it matters).
- **`under`:** the effects inside one path, by kind, with paths relative to it. With `values: true`, their values too, a page at a time (`next` is the following `cursor`); `names` keeps only the values you study. Each also answers `host`, its parent and offset.
- **`targets` or `selection: true`:** those instances' `values` and `modifiers`, and every name's type and bounds in `descriptions` (`describe` is the key into it). Read this before you change an instance. `describe: false` leaves it out.
- **`kinds: true`, alone:** every effect there is.

An empty map in an answer may read as `[]`. Over 190,000 bytes it is refused `too_large`: fewer targets, or `describe: false`.

## Writing

- `effect_add` makes one instance as the plugin's adder does, under `parent` (default: the first selected instance, else Workspace). `convert` tags existing instances as a custom effect instead. `values` and `modifiers` go on in the same undo step.
- What the adder makes: a `particle` or `trail` that is off, a particle with `EmitCount` 1; a `forge_mesh` with Orientation None. Write the values it should have.
- `effect_set` writes `values` and `modifiers` to targets or the selection. Everything is checked first: one problem writes nothing, and `invalid` lists them all, `<path> <name>: <message>`. `null` resets a name. `readonly:` and `not_modifiable:` name what cannot be set or driven.

Each call is one undo step.

## Paths

Names joined by `.` from a service: `Workspace.Fx.Glow`. A second sibling of one name is `Glow#2`, counted in child order. A name holding `.`, `#` or `\` has a `\` before that character. Take paths from `effect_read`; one that names nothing is refused, never guessed.

## A preview's missing pictures

In `effect_preview`'s answer `frames` holds, for each moment, the effect time its picture shows (`actual`) or `lost: true`: that picture never came and its place in the sheet is empty, so ask for the moment again. With `motion`, `change` can be missing for the same reason. Neither says that the effect was empty or still.

## Permissions

`effects` for `effect_add`, `effect_set` and `effect_preview`; `screenshots` for a preview's picture, without which it answers its frames and errors alone and a pinned one is refused; `effect_code` for code writes; `local_sync` for `effect_sync`. Reading and linting are free.

## Refusals

| Code | Do |
|---|---|
| `not_ready` | VFX Forge is still starting: call again in a moment |
| `busy` | A permission prompt is open, Studio is recording another change, or the place is running: wait, then call again |
| `not_applicable` | That tool cannot act on that kind of instance; the message says which |
| `stale`, `replaces_required` | Read again and pass the hash you get |
| `no_match`, `many_matches` | An edit's `old` text is not there, or there more than once |
| `reference_unavailable` | The pinned frames cannot be read; the message names the cause (reference-block.md, When frames cannot be read) |
| `timeout` on code | The write landed and its load has not finished: `effect_code_read` |
