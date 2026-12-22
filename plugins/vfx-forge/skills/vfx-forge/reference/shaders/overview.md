# Writing Lab nodes

A node is ONE `.wgsl` file: a `// @node(...)` line, knobs written as annotated `const`s, and exactly one entry function. Everything in the prelude is in scope without an import. The Lab checks every file you write or edit and answers with its verdict; `lab_shader_render` shows you what it draws.

**Nothing is invented.** No `@knob`, no `override`, no knob accessors like `falloff()`, no `fn main`/`fn node`, no bindings, no uniform structs. If it is not in the shader reference (reference/shaders/), it does not exist.

**What to read.** This page is enough for most nodes. Making it look good is crafting-forge-textures, shader-craft.md. reference/shaders/examples.md for a beam, trail fade, UV warp or gradient pattern; reference/shaders/annotations.md only for a knob type or key not shown here; reference/shaders/reference.md for a helper not in the block below (it is long: look a name up, do not read it whole); reference/shaders/beside-a-reference.md to render beside a picture you have.

## The tools

| Tool | Use it to |
|---|---|
| `lab_shader_list` | see every file with its state and parameters, whether a Lab tab can render, and your scratch files |
| `lab_shader_read` | get a file's source, its hash and its `line_count`; `lines` (`{ "from", "to" }`, counted from 1) answers only those lines, and `search` (a text) only the lines holding it, as `matches` with their numbers |
| `lab_shader_write` | create a file, or replace one whole (pass `replaces`: the hash you have) |
| `lab_shader_edit` | change a file by exact text replacements; prefer it to rewriting a file. `replaces` (the hash you edited) applies the edits only to that version |
| `lab_shader_render` | see a file: at its defaults, with `values`, or as a `sweep`; with `reference`, each frame beside a picture you imported (reference/shaders/beside-a-reference.md); over a `backdrop` |
| `lab_image_import` | load pictures from your project folder into the Lab tab: a reference to render beside, or a picture for an Image card (reference/lab-nodes/document.md, Prop values) |
| `lab_shader_move`, `lab_shader_make_folder` | organize files; `lab_shader_move` a scratch file to a real path to keep it |
| `lab_shader_delete` | delete a file: it goes to Recently deleted, where the user can restore it for 30 days; one a saved project has a card of is refused as `in_use`, naming the projects, unless `force` is true, and so is one while a saved project could not be read (`unchecked_projects`) |
| `lab_sync` | keep the account's node files as files under `lab/` in your project folder, synced both ways with the Lab tab, and edit them there with your own tools (reference/shaders/files-on-disk.md) |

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

A UV node that wraps or slides can fade its seam: `seams` and `laps` in annotations.md. Both names are reserved.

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

## Check every change

A node is not done until its verdict is clean and you have looked at a render of it.

1. Write or edit. The answer is the verdict: `clean`, or `problems` at `line:column` in your file.
2. `problems`: fix each and edit again. A file with problems does not render. On a long file, `lab_shader_read` the lines a problem names (`lines`), not the whole file.
3. `clean`: read `gpu` in the same answer or the next `lab_shader_read`: the open Lab tab compiles every clean version on its GPU, stricter than the Lab's checks (a derivative after a branch, above). `pending` is still checking, `clean` passed, `unchecked` means no tab could check it, and `problems` lists `gpu_problems` at `line:column` in your file, with `gpu_checker` naming the browser: fix them as you would problems, since that GPU refuses to render the node though the file stays clean and listed. Then `lab_shader_render` it and look at the image. Judge it against what was asked. Render with `values` to see knobs near their ends, and with a `sweep` (or the node's own `@preview` sweep) for anything that moves: a Phase knob's frames at `from` and `from + period` must match.
4. `renderer: absent`, or "No Lab is open": stop and ask the user to open lab.zili.dev in a browser signed in to this account. Until then, say the node is unchecked.
5. A render that times out on an `asleep` tab: ask the user to bring the Lab tab to the front, then render again. Any other failed render names its own cause: act on that, and only ask for the tab to come to the front when it says to.
6. An edit or write that times out may still have landed. `lab_shader_read` the file and compare its hash with the one you edited, or send the same edit again with `replaces` set to that hash: it is refused as `stale`, with the `current` hash, if the first one landed.

`values` keys are a knob's const name (`size`) or its label (`Size`) when no other knob shares that label; the answer's `matched` names the const each label meant, and a label two knobs share is refused naming both. A value outside its knob's hard range (the slider's range when it names none) renders clamped to it: `clamped` lists each as `{ name, asked, used, range }`, a sweep's `from` or `to` among them, and the frames show the values used. Read `clamped` before judging a render you pushed past a knob's end.

`backdrop` is what each image is laid over: `dark` (the default) suits white and light textures, `light` dark ones, `checker` shows where the texture is see-through, and `alpha` draws coverage alone as gray, white where opaque. The answer says the backdrop it used; the numbers are always read on the picture's own alpha. An answer with a `note` and no `backdrop` came from a Lab tab older than backdrops: its picture is raw RGBA, so ask the user to reload lab.zili.dev before judging edges or glow.

If the user tells you to skip the check, skip it, and say in your reply that the node is unchecked (never that it works or compiles).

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

Node files live in the user's account, and the `lab_shader_` tools change them there. The Lab's folder upload is a one-shot copy of files from disk into the account: after the user edits a file on disk they upload it again. Only a running `lab_sync` writes account files to disk (reference/shaders/files-on-disk.md); without one, tell the user which files you changed in their account.

## Common mistakes

- Returning straight (not premultiplied) color from `color`/`effect`.
- Integer literals in float math: `1.0`, not `1`.
- Forgetting y is down.
- A beam node that is not seamless top to bottom: build y from whole periods (see reference/shaders/examples.md).
- Adding knobs for Opacity, Blend or Tiling: Studio already has them.
- Probe files or folders outside `~/`.
- `fwidth`, `fx_aa` or `fx_soft` after an early `return 0.0;` for the pixels outside a shape.
