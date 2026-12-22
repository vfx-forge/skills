# Annotations

An annotation is a line comment whose first token is `@name(`: `// @number("Size", min: 0, max: 100)`. Any other comment is an ordinary comment. Arguments: positional first, then `key: value`. Values are strings in double quotes (`\"` and `\\` escape), numbers, `true`/`false`, identifiers, or lists `[a, b]`. An unknown annotation, an unknown key, a wrong value type or a key given twice is an error with its line and column.

## File annotations

```wgsl
// @node(id: "ember-trail", name: "Ember Trail", author: "you", description: "Glowing embers along a trail.")
// @preview(input: "transparent")
// @target(webgpu)
```

- `@node` is required, once, before any declaration. Keys only: `id` (required; `[a-z0-9][a-z0-9_-]{0,63}` or a UUID; unique among the account's files and not a built-in node's id), `name` (defaults to the id; American spelling, Title Case), `author`, `description` (one or two plain sentences, shown in the library), `keywords` (a list of up to 12 strings, each 1 to 32 bytes, which is 32 plain ASCII letters: the words the node library's search also finds the node by, such as `keywords: ["bloom", "halo", "soft glow"]`; give 3 to 8 lowercase words an artist would type, effect names and other tools' names for the technique, none only a word of the name).
- `@preview(input: ..., size: ...)` picks what the preview and the library tile draw the node over. `input`: `"transparent"` (generators: nothing under them), `"noise"` (a smooth gray field, for tone effects), `"blobs"` (a calm color field, for color effects), `"checker"` (for anything that moves pixels: UV nodes, warps), `"shape"` (a soft alpha silhouette, for edge and alpha effects), `"detail"` (hard edges and fine lines, for sharpen, edge and height effects), `"white"` (flat white). `size`: 16 to 4096, default 256. `above: "<built-in uv node id>"` places one built-in UV node above yours for the preview, for a node that reads the UV run above it.
- A sweep shows a node's motion in the preview: `// @preview(input: "transparent", sweep: "Progress", from: 0, to: 100, frames: 16)`. `sweep` is the label of one `@number` parameter; the preview renders `frames` frames (4, 9, 16, 25, 36, 49 or 64; default 16), stepping it from `from` to `to` (default: the slider's ends; both within its range; `from` may be above `to`), both ends included, and the Lab plays them or lays them out as a sheet. Declare one on any node whose look depends on a phase, such as a burst's progress or a flipbook's frame, so its preview shows the whole of it rather than one frame at the default.
- `@target(webgpu)`: only for a node that must never run on the WebGL2 fallback. Leave it out otherwise; the Lab reports when a node turns out WebGPU-only.

## Knobs

A knob annotation sits directly above a `const` (blank lines and comments between are fine, code is not). The constant's value is the default. The first positional argument is the label (PascalCase, one or two words, no spaces). Integer defaults need their type written: `const count: i32 = 4;`.

| Annotation | const type | Extra keys | Control in Studio |
|---|---|---|---|
| `@number("Label")` | `f32`, `i32`, `u32` | `min`, `max`, `hardMin`, `hardMax`, `scale: "log"`, `step`, `unit`, `slider: false`, `period` | slider or number box |
| `@range("Label")` | `vec2f` | `min`, `max`, `hardMin`, `hardMax`, `scale: "log"`, `step`, `unit` | two-handle slider in the web Lab; none in Studio's Asset Lab, where the node's default always renders, so use two `@number` knobs for what the Asset Lab drives |
| `@point("Label")` | `vec2f` | `min`, `max`, `hardMin`, `hardMax`, `scale: "log"`, `unit`, `period` | x/y pair |
| `@color("Label")` | `vec3f`, `vec4f` | none | color picker (alpha slider for `vec4f`) |
| `@toggle("Label")` | `bool` | none | checkbox |
| `@choice("Label", "A", "B", ...)` | `u32` | option names after the label (two or more) | dropdown; the value is the index |
| `@curve("Label")` | `Curve` | `resolution` (64-4096), `start`, `end` (the editor's axis) | curve editor |
| `@gradient("Label")` | `Gradient` | `resolution` (64-4096) | gradient editor |
| `@seed("Label")` | `u32` | none | number box with a reroll button |

Keys every knob takes: `description: "..."` (a tooltip), `header: "Name"` (the card section it is drawn under, 1-32 characters; rows under one header must be written together), and visibility `when: <choice or toggle const>` with `is: <value>` or `is_not: <value>` (a choice name, `true`/`false`, or a list of them).

```wgsl
// @choice("Shape", "Round", "Square")
const shape: u32 = 0u;

// @number("Corner", unit: "%", min: 0, max: 50, when: shape, is: "Square")
const corner: f32 = 10.0;
```

Ranges:
- `min`/`max` are the SLIDER: what an artist drags through in about 200 pixels. Pick the useful span, not the possible one.
- `hardMin`/`hardMax` are what a typed or driven value may reach. They default to the slider's and must contain it. Values are clamped to them before your code sees them.
- `scale: "log"` for multiplicative knobs (Scale, Frequency): needs `min` above 0.
- `period: P` says the image at v and v + P is identical (Phase 100, Rotation 360). Studio's modifiers use it to loop animation, so honor it exactly. Give a period knob wide hard bounds (ten periods either way): `min: -180, max: 180, hardMin: -3600, hardMax: 3600, period: 360`.
- On `@point` and `@range`, `min`, `max`, `hardMin`, `hardMax` and `period` are single numbers applied to each component: `// @point("Position", unit: "%", min: -100, max: 100, hardMin: -500, hardMax: 500)`.
- `unit` is a display string: `"%"`, `"°"`, `"px"`.

Curve and gradient defaults must be presets: `curve_linear`, `curve_ease`, `curve_inverse`, `curve_one`, `curve_bell`, `gradient_grey`, `gradient_transparent`, `gradient_fire`, `forge_gradient_white`. Read them with `curve(c, x)` (x in 0..1) and `gradient(g, x)` (straight-alpha linear RGBA).

## Textures and passes (advanced)

For blurs, feedback and anything needing an intermediate image. A node has at most six texture slots.

```wgsl
// @texture(scale: 50)
const half = Texture(0u);

// @pass(writes: half)
fn shrink(p: vec2f) -> vec4f { return fx_down(p); }

fn effect(p: vec2f) -> vec4f { return read(half, p); }
```

- `@texture` above `const name = Texture(Nu);`. Keys: `scale` (percent of the output, 1-100) or `size: [w, h]` (exact pixels, not both), `mips: true`, `filter: "linear" | "nearest"`, `format: "float16" | "float32"` (float32 is always nearest and never mipped).
- `@pass(writes: <texture>, repeat: N | log2)` above `fn name(p: vec2f) -> vec4f`: an extra pass before the entry, in file order, writing that texture. `repeat` runs it N times (1-32), or `log2` times (the doublings the longer side needs, for a jump flood); `iteration()` and `iterations()` say where it is. A pass that reads the texture it writes is fine.
- Read textures with `read(t, p)`, `read_lod(t, p, lod)`, `read_texel(t, i)`, `size_of(t)`.
- `@stack("Label")` above `const s = Stack(0u);`: a texture the artist picks from the document's other stacks (takes a slot; keys `when`, `is`, `is_not`, `header` only).
- `@instances(writes: <texture>, vertex: <fn>, count: N | points, blend: "add" | "max" | "over")` above `fn name(v: Varying) -> vec4f`: draws N quads; `vertex` names `fn place(corner: vec2f, instance: u32) -> Varying`.
- Points (`@node(kind: "points")` with `fn point(i: u32, strand: u32) -> Point`, and `// @points` on a node that reads a run) exist; see `Point`, `point_in`, `point_at` in reference/shaders/reference.md. Map nodes take no textures, stacks or passes.

## Names you may not declare

Anything starting with `fx_`; any prelude name (`above`, `curve`, `frame`, `time`, `wrap`, `pct`, `dir`, `read`, `Point`, `Texture`, the presets, ...); entry names used for anything but the entry (`value`, `color`, `effect`, `map`); WGSL builtins (`length`, `step`, `mix`, ...); `main`, `vs`. Never write `@group`, `@binding`, `@compute`, `@vertex` or `@fragment`.

## Fading a seam: seams and laps

A UV node that wraps (an angle, a grid of copies) may also define `fn seams(uv: vec2f, p: vec2f) -> array<vec3f, 2>` (or `4`, one pair per axis) beside its `map`: the positions it sends `p` to near the wrap, each with a weight in `z`, the weights adding up to 1. The first is `map`'s own answer, the second the same place carried on past the wrap (`fract(x + 0.5) - 0.5` where `map` has `fract(x)`), weighed up only within the band either side of the seam, so each reading has no weight where it jumps itself. It needs a `@number` const named `seam_blend` (the band, in % of a period); the node below is read at every position only while it is above 0. While it is on, the node below costs 2 or 4 times as much. A node may define `fn seams_on() -> bool`, read from its knobs alone, to say itself when the positions are read (Tile's Patches reads them at any SeamBlend, since its blend is its picture). See the built-in Polar, Tile and Kaleidoscope.

A UV node that slides by a looping knob may instead define `fn laps(uv: vec2f, p: vec2f) -> array<vec3f, 2>`, the same shape, to fade the end of each lap into the next: one reading where this lap has carried `p`, one a lap behind, the second weighed up over the last `seam_blend` share of the lap, so the knob's period closes over a picture that does not repeat. Where a run's fades need more readings than it can take, a lap fade gives way to every seam fade; off, the node draws what `map` gives, so `map` should agree with the first position within the first lap. See the built-in Scroll. `seams` and `laps` are reserved for these two functions.
