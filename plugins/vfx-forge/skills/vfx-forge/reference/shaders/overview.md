# Writing Lab nodes

A node is ONE `.wgsl` file: a `// @node(...)` line, knobs written as annotated `const`s, and exactly one entry function. Everything in the prelude is in scope without an import. The Lab checks every file you write or edit and answers with its verdict; `lab_shader_render` shows you what it draws.

**Nothing is invented.** No `@knob`, no `override`, no knob accessors like `falloff()`, no `fn main`/`fn node`, no bindings, no uniform structs. If it is not in the shader reference (vfx-forge skill, reference/shaders/), it does not exist.

**What to read.** This file is enough for most nodes. vfx-forge skill, reference/shaders/examples.md for a beam, trail fade, UV warp or gradient pattern; vfx-forge skill, reference/shaders/annotations.md only for a knob type or key not shown here; vfx-forge skill, reference/shaders/reference.md for a helper not in the block below (it is long: look a name up, do not read it whole).

## The tools

| Tool | Use it to |
|---|---|
| `lab_shader_list` | see every file with its state and parameters, whether a Lab tab can render, and your scratch files |
| `lab_shader_read` | get a file's source, its hash and its `line_count`; `lines` (`{ "from", "to" }`, counted from 1) answers only those lines, and `search` (a text) only the lines holding it, as `matches` with their numbers |
| `lab_shader_write` | create a file, or replace one whole (pass `replaces`: the hash you have) |
| `lab_shader_edit` | change a file by exact text replacements; prefer it to rewriting a file. `replaces` (the hash you edited) applies the edits only to that version |
| `lab_shader_render` | see a file: at its defaults, with `values`, or as a `sweep`; with `reference`, each frame beside a picture you imported; over a `backdrop` |
| `lab_image_import` | load pictures from your project folder into the Lab tab: a reference to render beside, or a picture for an Image card (reference/lab-nodes/document.md, Prop values) |
| `lab_shader_move`, `lab_shader_make_folder` | organize files; `lab_shader_move` a scratch file to a real path to keep it |
| `lab_shader_delete` | delete a file: it goes to Recently deleted, where the user can restore it for 30 days; one a saved project has a card of is refused as `in_use`, naming the projects, unless `force` is true, and so is one while a saved project could not be read (`unchecked_projects`) |
| `lab_sync` | keep the account's node files as files under `lab/` in your project folder, synced both ways with the Lab tab, and edit them there with your own tools (Files on disk, below) |

## Probe in scratch

Any path starting `~/` is a scratch file: `~/probe.wgsl`, `~/glow-a.wgsl`, `~/glow-b.wgsl`. Use scratch for everything you only want to look at: what a helper does, a variant to compare, a first try at a node.

- Same tools, same checks, same renders. Nothing under `~/` shows in the Lab or the plugin's library.
- Change a probe with `lab_shader_edit`, not by writing it again: an edit costs a line, a rewrite the whole file.
- Scratch is wiped when the Lab tab closes. A reload of the same tab keeps it if the tab is back within 30 s; another Lab tab taking over wipes it at once. The first `lab_shader_list`, `lab_shader_read` or `lab_shader_render` after a wipe answers `scratch_wiped` (`at`, `why`, `paths`: what it took), once, and asking for a path it took always says it was wiped, when and why. Write those again.
- At most 32 scratch files. Write over one you are done with.
- To keep a probe, `lab_shader_move` it from `~/name.wgsl` to its real path. To drop one, `lab_shader_delete` it.
- **Never make probe, test or temporary files or folders outside `~/`.** The user sees every one of them.

## A complete node

```wgsl
// @node(id: "soft-band", name: "Soft Band", description: "A horizontal band with soft edges.")
// @preview(input: "transparent")

// @number("Width", unit: "%", min: 1, max: 100)
const width: f32 = 30.0;

// @number("Softness", unit: "%", min: 0, max: 100)
const softness: f32 = 50.0;

// @curve("Falloff")
const falloff = curve_linear;

fn value(p: vec2f) -> f32 {
	let q = fx_to_frame(p);                 // centered, shorter axis = 1
	let d = abs(q.y) - pct(width) * 0.5;    // signed distance to the band's edge
	return curve(falloff, fx_soft(d, softness, pct(width) * 0.5));
}
```

A knob is the `const` directly under its annotation; its value is the default and you read it by name (`width`), never as a call. Knob kinds: `@number` (f32, i32, u32), `@range` (vec2f), `@point` (vec2f), `@color` (vec3f, vec4f), `@toggle` (bool), `@choice("Label", "A", "B")` (u32 index), `@curve` (`curve_linear`, `curve_ease`, `curve_inverse`, `curve_one`, `curve_bell`), `@gradient` (`gradient_grey`, `gradient_transparent`, `gradient_fire`, `forge_gradient_white`), `@seed` (u32). Any knob takes `header: "Name"` (rows under one header sit together) and `when: some_toggle, is: true`.

**Ids.** `id` must be unique and must not be a built-in node's id. Built-ins own many plain words (`glow`, `dissolve`, `rings`, `ramp`, ...), so prefer two words: `soft-glow`, `ember-dissolve`. The file name can stay what the user asked for. File names are `kebab-case.wgsl`; the folder is the library category (`Beams/energy.wgsl` shows under "Beams"). A folder named like a built-in one puts the node at the end of that folder: Inputs, Shapes, Gradients, Noise, Patterns, Move & Tile, Distort, Color, Glow & Blur, Mask & Dissolve, Edges & Depth. In scratch, ids only have to avoid the built-ins: a probe may copy a real file, id and all.

## Entry points (exactly one)

| Signature | Kind | Returns |
|---|---|---|
| `fn value(p: vec2f) -> f32` | generator | 0..1 grayscale (white where 1, clear where 0) |
| `fn color(p: vec2f) -> vec4f` | generator | premultiplied linear RGBA |
| `fn effect(p: vec2f) -> vec4f` | effect on the image above | premultiplied linear RGBA; read the input with `above(p)` |
| `fn map(uv: vec2f, p: vec2f) -> vec2f` | UV node | where the node below should sample; `p` is the position so far |

A UV node that wraps (an angle, a grid of copies) may also define `fn seams(uv: vec2f, p: vec2f) -> array<vec3f, 2>` (or `4`, one pair per axis) beside its `map`: the positions it sends `p` to near the wrap, each with a weight in `z`, the weights adding up to 1. The first is `map`'s own answer, the second the same place carried on past the wrap (`fract(x + 0.5) - 0.5` where `map` has `fract(x)`), weighed up only within the band either side of the seam, so each reading has no weight where it jumps itself. It needs a `@number` const named `seam_blend` (the band, in % of a period); the node below is read at every position only while it is above 0. While it is on, the node below costs 2 or 4 times as much. A node may define `fn seams_on() -> bool`, read from its knobs alone, to say itself when the positions are read (Tile's Patches reads them at any SeamBlend, since its blend is its picture). See the built-in Polar, Tile and Kaleidoscope.

A UV node that slides by a looping knob may instead define `fn laps(uv: vec2f, p: vec2f) -> array<vec3f, 2>`, the same shape, to fade the end of each lap into the next: one reading where this lap has carried `p`, one a lap behind, the second weighed up over the last `seam_blend` share of the lap, so the knob's period closes over a picture that does not repeat. Where a run's fades need more readings than it can take, a lap fade gives way to every seam fade; off, the node draws what `map` gives, so `map` should agree with the first position within the first lap. See the built-in Scroll. `seams` and `laps` are reserved for these two functions.

A node that changes its input (dissolve, recolor, gradient map) is an `effect`. Never blend, fade by opacity, or add `above()` into a generator: Studio gives every node Blend mode, Mix/Opacity and Tiling rows and composites for you.

## Helpers you will use most

```wgsl
fn pct(x: f32) -> f32;                     // percent knob to a fraction (of the shorter axis for sizes)
fn fx_to_frame(p: vec2f) -> vec2f;         // uv to centered, aspect-correct space; the shorter axis spans -0.5..0.5
fn fx_from_frame(q: vec2f) -> vec2f;       // and back to uv
fn fx_place(p: vec2f, position: vec2f, rotation: f32, scale: f32, stretch: f32) -> vec2f; // uv to a placed shape's space (%, degrees, %, %)
fn fx_rot(a_deg: f32) -> mat2x2f;          // v * fx_rot(a) turns a sample point back by a (degrees clockwise)
fn fx_aa(d: f32) -> f32;                   // coverage of a signed distance (negative inside)
fn fx_soft(d: f32, softness: f32, size: f32) -> f32; // the same with a Softness % ramp, relative to size
fn fx_sd_circle(p: vec2f, r: f32) -> f32;  // signed distances; also fx_sd_box, fx_sd_segment, fx_sd_ring in the reference
fn fx_fbm2(p: vec2f, period: vec2f, octaves: i32, roughness: f32, mode: u32, seed: u32) -> f32; // 0..1; mode 0 smooth, 1 billow, 2 ridged; period 0 = no wrap
fn fx_tile_period(cells: vec2f) -> vec2f;  // the period to pass so noise tiles when the node's Tiling is on
fn fx_hash21(c: vec2i, seed: u32) -> f32;  // 0..1 per cell; also fx_hash11, 12, 13, 22, 23
fn curve(c: Curve, x: f32) -> f32;         // x in 0..1
fn gradient(g: Gradient, x: f32) -> vec4f; // straight-alpha linear RGBA: fx_premul it
fn fx_premul(c: vec4f) -> vec4f;
fn fx_unpremul(c: vec4f) -> vec4f;         // an effect unpremultiplies above(p), works, premultiplies back
fn fx_luma(c: vec3f) -> f32;
```

## Space and units

- `p` is uv: 0..1, **y down** (`p.y = 0` is the top row).
- **Draw in frame space, never in raw `p`.** A tab can be wide or tall (16:9, 8:1, 1:4, ...) and `p` stretches with it. Shapes go through `fx_place` or `fx_to_frame`, so a circle stays round. Noise and cell lattices scale `p - vec2f(0.5)` by `span * rate`, with `let span = frame() / min(frame().x, frame().y);`, so cells stay square (the built-in Gradient Noise and Veins do this, passing `fx_tile_period(span * rate)` as the period). On a square tab frame space is the old uv, so a square picture does not change.
- Sizes, radii and offsets are percent of the shorter axis; one pixel is `1.0 / min(frame().x, frame().y)` in frame units. Only an offset that has to close a lap (Scroll's Distance, Transform's Offset) stays in uv, where 100% is a whole tile.
- A `@stack` tab is drawn at the reading node's own size and shape, so `read(tab, p)` lines up with `p`. To fit one in a square (a stamp), read its middle square: `let s = vec2f(size_of(tab));` then `read(tab, q * 0.5 * min(s.x, s.y) / s + vec2f(0.5))` for `q` in -1..1.
- Percent knobs go through `pct()`. Angles are degrees clockwise on screen: `dir(a)`, `fx_rot(a)`, `deg(a)`.
- `@color` values and gradients arrive in linear light; write a color default as the sRGB value you would pick.
- Anti-alias edges with `fx_aa(d)` or `fx_soft(d, softness, size)`, never a bare `step`.
- A value built from an angle (`atan2`) jumps by whole laps on the half line behind its center. Measure its pixel with `fx_angle_fwidth(v, turn, laps)` (`turn` = `atan2(y, x) / radians(360.0)`, `laps` = how far `v` moves per turn, a whole number), never a bare `fwidth(v)`, or a dashed line runs from the center to the frame's edge.
- **Take every derivative before any branch that depends on the pixel.** `fwidth`, `dpdx`, `dpdy`, an implicit-LOD `textureSample`, and the helpers built on them (`fx_aa`, `fx_soft`, `fx_pixel`, `fx_angle_fwidth`, `fx_above_foot`, `fx_foot_width`) may not run after a `return` that only some pixels take, nor inside an `if`, `switch` or loop that depends on a pixel's value. The Lab's checks pass it, but the GPU's own compiler (Chrome's WebGPU) refuses the node and it never renders. Measure first, then branch: `let aa = fwidth(d); if (d > r) { return 0.0; }`, or compute the edge for every pixel and pick with `select`. `read`, `read_lod` and `above` sample at a set level and are safe anywhere.

## House rules

- **5 to 15 knobs** (20 is fine, 25-30 is the ceiling). Fewer than 5 is usually too thin: add the general controls an artist expects (placement through `fx_place`, Softness, a Falloff curve). Build general blocks that stack, not one-effect bandaids.
- **Labels are PascalCase**, one word preferred, two at most, no spaces: `Falloff`, `EdgeWidth`.
- **American spelling** in names, labels, options, headers and descriptions: Color, Center, Gray.
- **Slider `min`/`max` span the useful range**; put the extremes in `hardMin`/`hardMax`.
- **Two `@number` knobs, not a `@range`, for anything the Asset Lab drives.** Studio's Asset Lab has no card row for a two-handle range yet: its cards cannot set one (the catalog says why as `readonly_why`), and the node's default renders there whatever a card stores. Write a span as `Min` and `Max` `@number` knobs.
- **No `time()` for animation.** A loop is a knob with `period` (the image at v and v + period is the same) that Studio's modifiers drive: `// @number("Phase", unit: "%", min: -100, max: 100, hardMin: -1000, hardMax: 1000, period: 100)`. Angles: `period: 360`.
- **A one-shot animation** (a burst, a hit ring) is a `Progress` knob, 0 to 100 %, no `period`, driven over the effect's life.
- **A node draws one frame.** The frames of a flipbook (2x2, 4x4, 8x8) come from stepping its Phase or Progress knob; laying them out in a sheet, with gutters, is not the node's job, so never split the node into cells.
- **Targets are Roblox game VFX textures**: particles, beams, trails, mesh and beam flipbooks. Beam textures loop **vertically**, so a beam node must tile along y. Not rock cracks, not part lightning.

## Check every change (REQUIRED)

A node is not done until its verdict is clean and you have looked at a render of it.

1. Write or edit. The answer is the verdict: `clean`, or `problems` at `line:column` in your file.
2. `problems`: fix each and edit again. A file with problems does not render. On a long file, `lab_shader_read` the lines a problem names (`lines`), not the whole file.
3. `clean`: read `gpu` in the same answer or the next `lab_shader_read`: the open Lab tab compiles every clean version on its GPU, stricter than the Lab's checks (a derivative after a branch, above). `pending` is still checking, `clean` passed, `unchecked` means no tab could check it, and `problems` lists `gpu_problems` at `line:column` in your file, with `gpu_checker` naming the browser: fix them as you would problems, since that GPU refuses to render the node though the file stays clean and listed. Then `lab_shader_render` it and look at the image. Judge it against what was asked. Render with `values` to see knobs near their ends, and with a `sweep` (or the node's own `@preview` sweep) for anything that moves: a Phase knob's frames at `from` and `from + period` must match.
4. `renderer: absent`, or "No Lab is open": stop and ask the user to open lab.zili.dev in a browser signed in to this account. Do not claim the node works.
5. A render that times out on an `asleep` tab: ask the user to bring the Lab tab to the front, then render again. Any other failed render names its own cause: act on that, and only ask for the tab to come to the front when it says to.
6. An edit or write that times out may still have landed. `lab_shader_read` the file and compare its hash with the one you edited, or send the same edit again with `replaces` set to that hash: it is refused as `stale`, with the `current` hash, if the first one landed.

`values` keys are a knob's const name (`size`) or its label (`Size`) when no other knob shares that label; the answer's `matched` names the const each label meant, and a label two knobs share is refused naming both. A value outside its knob's hard range (the slider's range when it names none) renders clamped to it: `clamped` lists each as `{ name, asked, used, range }`, a sweep's `from` or `to` among them, and the frames show the values used. Read `clamped` before judging a render you pushed past a knob's end.

`backdrop` is what each image is laid over: `dark` (the default) suits white and light textures, `light` dark ones, `checker` shows where the texture is see-through, and `alpha` draws coverage alone as gray, white where opaque. The answer says the backdrop it used; the numbers are always read on the picture's own alpha. An answer with a `note` and no `backdrop` came from a Lab tab older than backdrops: its picture is raw RGBA, so ask the user to reload lab.zili.dev before judging edges or glow.

If the user tells you to skip the check, skip it, and say in your reply that the node is unchecked (never that it works or compiles).

## Rendering beside a reference

When there is a picture of what the node should look like (a still, a sprite sheet, or a clip's frames), import it once and pass it to every render: each frame then comes back beside it, with numbers for both.

1. Put the pictures in a subfolder of your project folder, PNG or JPEG: `refs/butterfly.png`, or a clip's frames numbered as ffmpeg writes them, `ffmpeg -i clip.mp4 -vf fps=12 refs/flap/%04d.png`. Run a forge-sync server there (vfx-forge skill, reference/effects/files.md, Starting, steps 1 and 2; no `effect_sync` or Studio is needed).
2. `lab_image_import` with its `port` and `secret`, and one of `file` (`refs/butterfly.png`), `files` (a list) or `folder` (`refs/flap/`, ending with `/`: every image directly in it but one named `plate`, at most 256). `kind` is `image` for one file and `frames` for several unless you pass it; pass `sprite` for a sheet. Frames, from `files` or a folder, are ordered by the number at the end of each name. It answers `{ "image": { "id", "count", "name", "width", "height", "kind" } }`. The pictures go from your folder to the Lab tab and stay in that browser.
3. `lab_shader_render` with `reference`: the id, or `{ "id", "grid": [columns, rows], "cycle": [first, last] }`. `grid` cuts a one-picture import into its cells, row major; without it the picture is one still. An import of several files is its frames, and `grid` is ignored. `cycle` names one loop of the reference by frame numbers from 1, inclusive (default: all of it). Render frame n of N sits beside reference frame (first - 1) + floor(n * C / N), C = last - first + 1, each frame beside the one at the same point of the loop; a still sits beside every frame, and a render of one frame beside the cycle's first. A sweep's sheet is made of the pairs. With `frames`, each counts twice toward the render's size, so at most 8 at the default size.
4. Read each pair, then its `numbers`: one `{ render, reference }` per image (a sheet's covering all its frames), each with `brightness_p50` and `brightness_p90` (0 black to 100 white), `saturation_p50`, `black_pct`, `white_pct`, `size` (on a picture with alpha, the box of the pixels at least half opaque, as a fraction of a frame), `edge_softness` and `covers`. `edge_softness` is the edge's width over the shape's scale: about 0.05 is crisp, 0.26 a blur of a tenth of a disk's radius, past 1 a glow with no hard core; it is left out on a busy background or with no subject, and cannot judge a subject that covers most of the frame's border. The numbers say where the render stands against the reference, not what to change.

The first import may wait while Chrome asks the user to let lab.zili.dev reach this device; Safari cannot reach it at all. A reference the Lab tab does not hold (imported in another browser, or swept from its store) is refused: import it again. A `cycle` past the reference's frame count is refused, naming the count. A path that is not in the folder, a picture too large, or a file that is no PNG or JPEG is refused naming it. Every other refusal says what to do.

## Reading errors

Errors carry the line and column in YOUR file.

| Message starts with | Fix |
|---|---|
| `id "x" is a built-in` / `is declared by ... too` | Pick another `id`; the file name can stay |
| `@node is required` / `@node must come before any declaration` | First line: `// @node(id: "...", name: "...")` |
| `unknown annotation @...` | Use only the knob kinds above and in reference/shaders/annotations.md |
| `a param annotation must be directly above a` const | Put the `const` right under it (blank lines and comments between are fine, code is not) |
| `state the type of an integer default` | `const n: i32 = 4;`, `const k: u32 = 2u;` |
| `a node needs one of fn value...` / `fn X must be ...` | Use an entry signature above, exactly |
| `names starting with "fx_" are reserved` / `"x" is a prelude name` | Rename your function or const |
| `"x" is a WGSL builtin; pick another` | Rename (`length`, `step`, `dot`, `smoothstep`...) |
| `the rows under "H" must sit together` | Group knobs with the same `header:` |
| anything else | a WGSL error: types (`f32` vs `i32`), missing `;`, `let` reassigned (use `var`) |
| (in `gpu_problems`) `'fwidth' must only be called from uniform control flow` | A derivative after a branch on the pixel: take it before the branch (Space and units) |

A render the GPU refuses fails with the version's `gpu_problems` lines in its message. When no check could name the node's lines, the message says why and what to do. Ask the user to reload lab.zili.dev only when it says the Lab tab is older than the GPU check; in every other case a reload does not help.

With problems, `lab_shader_list` shows the file's `libraryVersion`: the hash of the last clean version, which the library still shows.

## Where node files live

Node files live in the user's account, and the `lab_shader_` tools change them there. The Lab's folder upload is a one-shot copy of files from disk into the account: after the user edits a file on disk they upload it again. Only a running `lab_sync` writes account files to disk (Files on disk, below); without one, tell the user which files you changed in their account.

## Files on disk

With `lab_sync`, the account's node files (`.wgsl`, and the `.luau` mesh generators) are files under `lab/` in your project folder, kept alike with the account both ways while the Lab tab stays open: `lab/fire/glow.wgsl` is the account file `fire/glow.wgsl`. You edit them with your own read and edit tools, so no file's text passes through a tool call and an edit costs only its lines.

1. Start forge-sync in the project folder (vfx-forge skill, reference/effects/files.md, Starting; the same server Studio's effect files use, and one is enough for both).
2. Call `lab_sync` with the `port` and `secret` it printed. The first start in a Lab tab asks the user to allow it there; Chrome may then ask to let lab.zili.dev reach the device. Safari cannot sync.
3. The first start pairs both sides: a file on one side only is copied to the other, and a file that differs is a conflict (below). A start answers within 20 s even when the pairing is not done, and `pending` counts the files still on their way: before you read or edit anything under `lab/`, call `lab_sync` with `{ "status": true }` until `pending` is 0, or until every file it still counts is listed under `skipped` as trying again. The sync keeps trying those by itself, so leave them alone. From then on, each save reaches the account 1.5 s after the last change to it, and each change in the Lab reaches the disk.
4. After a save, `lab_sync` with `{ "status": true }` answers `verdicts`: each file sent from disk with its `state` (`clean`, `problems` with line and column, or `unchecked` for a generator no Studio has loaded yet). Fix and save again.

The rules:

- **Both changed is a conflict.** Neither side is overwritten: the Lab's text goes to `lab/.conflicts/<path>` and the status lists the path under `conflicts`. Merge the copy into `lab/<path>` and save it. Only a save made after a `lab_sync` answer (a start or a `status`) listed the conflict settles it, and its text goes to the Lab. The list holds at most 64 and `conflicted` counts them all: settle the ones listed, then call `status` for the rest. A save before that, or after the user changed the file in the Lab again (the copy is rewritten and the conflict is listed again), overwrites nothing and the conflict stays: call `status`, merge the copy again, and save. Once it is settled the copy is yours to delete.
- **Deleting a file under `lab/` deletes the account file**: it goes to Recently deleted, where the user can restore it. A file deleted in the Lab stays on disk and is listed under `deleted`; it is sent again only once you change it.
- **Deleting more than 5 files at once, or all the synced files when there are two or more, deletes none.** That looks like a moved or emptied folder, so the sync stops and `stopped` says how many files went. Put them back and start the sync again, or delete them with `lab_shader_delete`, then start it again.
- **Renaming moves the account file.** A delete and a new file with the same text in one save are a move.
- **Keep backups in `lab/.backups/`.** Nothing under a folder whose name starts with `.` is synced. A copy anywhere else under `lab/` declares the same node id as its original, so it is not sent: the status lists it under `duplicates` with the file that holds the id.
- `skipped` lists a file the sync could not send, and why (too large, not UTF-8, a path the Lab refuses). One it is still trying says when it tries again.
- The sync state lives in `lab/.sync-state.json`, so a reload or a new server port resumes where it left off: call `lab_sync` again with the new port and secret. Do not edit it.
- A save from disk is not a checkpoint of the file's history in the Lab.
- `{ "stop": true }` ends the sync. So do the user's Stop in the Lab's status bar and the server no longer answering: `status` then says `running: false` and `stopped` says why. When the user stopped it, do not start it again unless they ask.
- The sync runs in its Lab tab and ends with it. After a reload, or another tab taking the Lab over, `status` says `running: false` with no `stopped`: call `lab_sync` again with the port and secret. Saves under `lab/` reach the account only while the sync runs. With the tab closed, no Lab answers at all.

## Common mistakes

- Returning straight (not premultiplied) color from `color`/`effect`.
- Integer literals in float math: `1.0`, not `1`.
- Forgetting y is down.
- A beam node that is not seamless top to bottom: build y from whole periods (see reference/shaders/examples.md).
- Adding knobs for Opacity, Blend or Tiling: Studio already has them.
- Probe files or folders outside `~/`.
- `fwidth`, `fx_aa` or `fx_soft` after an early `return 0.0;` for the pixels outside a shape.
