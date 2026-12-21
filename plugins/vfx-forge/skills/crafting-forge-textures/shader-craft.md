# Writing lab nodes that look good

vfx-forge skill, reference/shaders/overview.md (then vfx-forge skill, reference/shaders/examples.md) is the format and the house rules. This file is the picture. Read it before writing any node that is more than a plain shape, and reread The method when a render comes back soft, gray or busy. With forge-sync running in the project, `lab_sync` on the same port and secret keeps node files under `lab/`, edited with your own file tools; wait until its status shows `pending` 0 before the first edit, and read the `verdicts` after each save (vfx-forge skill, reference/shaders/overview.md, Files on disk).

Structure decides the look. For one brief ("a writhing energy shockwave that tears into wisps with burning edges"), a node that sums six soft falloff terms renders as a gray smoke ring with alpha never above 0.75, while one that builds one signed field, reads it in pixels and composites a hairline rim over the body renders as crisp liquid energy, with the same prelude and the same knobs. It is a method, not taste.

## The method: one field, pixel distance, over

1. **Build ONE signed field `f` for the whole shape**, positive inside, in units of the shape's radius. Every part is a sub-field joined by `min` (cut, intersect) or `max` (add a piece): the outer edge (`outer_r - u`), a hollow (`u - hollow_r`), holes and tears (`noise - threshold`), spikes, petals. A sub-field that should only matter in a window of time is gated by `smoothstep(a, b, t)` on its own amplitude or threshold.
2. **Read it in frame units once**: `dist` in the units of `fx_to_frame`, where the shorter axis is 1, which is what `fx_aa` and `fx_soft` expect. A field written in units of a radius becomes `dist = f * radius`; a tongue, a band or a crescent is written in frame units directly and needs no multiply. Coverage is `fx_aa(-dist)`, never `smoothstep` over a field in shape units: a smoothstep width that looks right at one size is a blur at another.
   A clip plane (a base line, a frame edge) is applied to the COVERAGE only (`fx_aa(-min(dist, plane))`), not folded into the field, so inner bands offset from `dist` keep their rounded ends instead of inheriting a flat cut.
3. **Light the edges from the SAME distance**: `edge = exp(-abs(dist) / rim)`, with `rim` in frame units between 0.2% and 3% (`pct(rim_width)`). Every contour of `f` (outer edge, hole rims, torn petals) gets the same hairline for free. A rim wider than 3% is a glow, not an edge. Flat bands come the same way: `fx_aa(-(dist - band_w))` is the inner band, offset from the organic field (this needs a TRUE distance: a `max` of hashed wedges is only a distance across each wedge, so an offset of it gives square-ended bars; build a second, fatter set of wedges for the under layer instead), and a band width that rides a fine noise (`band_w * mix(0.7, 1.3, fine)`) reads brushed instead of traced.
4. **Composite edge OVER fill, halo behind**:
   ```wgsl
   let ea = clamp(edge, 0.0, 1.0);
   let alpha = ea + fill * (1.0 - ea);
   let rgb = rim_color * ea + body_color * fill * (1.0 - ea);
   let halo_rgb = halo_color * halo * (1.0 - alpha);
   return vec4f(rgb + halo_rgb, alpha + halo * (1.0 - alpha));
   ```
   The rim is the rim color at full strength where the edge is, the body never bleeds into it, and alpha reaches 1 on the edge. Adding terms and clamping instead averages every color toward gray and keeps alpha under 1 everywhere.
5. **Gate the life in phases**: `fade = smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.9, 1.0, t))`, and a window per feature (ignition, holes opening, erosion, petals peeling, rim thinning), each its own `smoothstep` on `t`. A node with one `t` that only scales amplitudes looks like a zoom.

## Noise rules

- **One octave does the shaping.** `fx_fbm2(q, vec2f(0.0), 1, 0.4, 0u, seed)`: one smooth octave at roughness 0.35 to 0.45, sampled several times at different scales and seeds for different jobs (a broad field for the silhouette, a finer one for heat and ripples, another for holes). Three octaves at roughness 0.5 on a shape's edge is the fbm soup that reads as "procedural" from across the room. Octaves belong in fills (smoke texture, ridged flames), and even there 2 to 3.
- **Shapes come from thresholds.** A hole, a tear, a lick, a crack is `noise - level` joined into the field with `min`, with `level` moving over time. Subtracting noise as a soft term fades; thresholding cuts. The edge of a threshold is a real contour, so step 3 lights it. Calibrate the level: it starts near the noise's low end where nothing should open (a level too high low in a flame leaves soot smears where the noise hovers under it) and rises where pieces should break off (`level = mix(0.0, 0.6, pow(v, 1.6))` up a tongue).
- **Advect, do not scroll.** Sample noise at a position that moves with the material: in polar space, `dirn = (cos(turn), sin(turn))` with `turn = a + ripple * sin(...)`, and `track = r * k + motion` so the sample point rides outward as the thing expands (see the example). Scrolling a 3D noise's z (`Evolution`) makes the picture breathe in place; use it for ambient flicker only.
- **Warp the domain for organic silhouettes**: `q + (noise(q * s) - 0.5) * amp` before the field, with `amp` as a Warp knob. Keep the circle itself built from the true radius so the shape stays centered; the warp moves the texture inside and the edge's ripple.
- **Two noise samples inside a sheet,** about 2x apart in scale, moving at 1.5 to 2.5x different speeds or directions, combined (`clamp(n1 * n2 * 2.0, 0.0, 1.0)`) under a fixed silhouette: one pan reads as a sliding sheet.
- **A loop is whole cells**: everything that scrolls moves by whole noise periods per 100% of Phase (the beam example in vfx-forge skill, reference/shaders/examples.md). Check frames at Phase 0 and 100 match.

## Time rules (what a flipbook is for)

- **Something must travel.** Over a Phase loop, licks rise and detach, holes drift, rims flicker along their length. A sweep whose 16 frames are the same shape with jittered edges is a static texture with a stutter. Build travel from a threshold that moves along the direction of travel: a lick is `noise(q * s - vec2f(0, phase * cells)) - level`, so the shape rises AND breaks off when the noise dips below the level.
- **Growth is never plain scale.** Pair the radius growing with rims thinning (`rim * mix(0.5, 0.15, t)`), holes opening, spikes shortening, the body draining (`fill * (1 - smoothstep(0.5, 1, t) * 0.6)`), so each frame has a different silhouette.
- **A burst snaps**: `grow = 1 - pow(1 - t, burst)` with `burst` 2 to 4, so the first quarter does most of the moving and the rest is tearing and fading.
- **The sheet's last frame is nearly empty** and its first is small, so the particle never pops.

## Value and blend rules

- **Decide how the particle blends before choosing tones.** Under LightEmission 1 (additive, most energy, fire, flashes) dark pixels are invisible: author bright core to transparent edge, no dark outline, no gray fill. Under LightEmission 0 (smoke, dust, inked shapes) dark tones carry the form: a dark rim and flat tones read as painted. A dark outline on an additive texture vanishes and leaves a dim body.
- **Alpha reaches 1 somewhere** (the rim, the core). A texture whose maximum alpha is 0.7 reads as mist whatever its shape.
- **Two or three flat tones read as painted**; a continuous ramp reads as a render. Get flat tones from thresholds on the field (`fx_aa(-dist - band)` for an inner band) or from a `@gradient` with hard stops, not from `smoothstep` ramps.
- **Grayscale by default** (`fn value`) so Studio tints it, unless the brief wants baked color. Put color in a `@gradient` knob read by the field's depth, so one node makes every palette.
- **Thin is crisp.** Rim widths under 1% of the frame, `fx_aa` on every edge, thresholds for every cut. Soft is a choice for smoke and glows, made with `fx_soft` and a Softness knob, never the default.

## High pass

A soft picture (smoke, cloud, a blurred render brought in on an Image card) hides its detail under broad gradients. A high pass keeps what changes faster than a chosen size and drops the rest. Write it as an `effect`: read the pixel and a blurred copy from the image above's mip chain, subtract their lumas, center the difference on mid gray and scale it by a Gain knob; multiply the alpha by it where the detail should cut the coverage too.

```wgsl
let here = fx_unpremul(above(p));
let side = f32(min(above_size().x, above_size().y));
let lod = log2(max(pct(radius) * side, 1.0));
let soft = fx_unpremul(above_lod(p, lod));
let v = clamp(0.5 + (fx_luma(here.rgb) - fx_luma(soft.rgb)) * pct(gain), 0.0, 1.0);
return fx_premul(vec4f(vec3f(v), here.a * mix(1.0, v, pct(cut))));
```

A mip level averages 2^level texels, so taking the level from `radius` (a share of the shorter side) keeps the cut the same at every render size. A radius near the size of the detail you want (a lobe, a wisp) lifts it; a radius of a few pixels is what the built-in `sharpen` already does. Then threshold or posterize the result like any other value.

## Premultiplied in, straight out

A `color` or `effect` entry returns PREMULTIPLIED linear RGBA because the Lab's chain is premultiplied; that is the node's contract and never changes. The straight alpha that families.md asks of a fire export is what the Asset Lab's export writes for you (a PNG with alpha): nothing to set in the node, nothing to multiply by hand.

## Knob discipline

Keep the user's controls, not the implementation's: Progress or Phase, Size, Burst, one or two shape knobs (Ripple, Tears, Hollow, Spikes), RimWidth, Body, Glow, colors or a gradient, Seed. Headers (`Motion`, `Shape`, `Look`), `hardMin`/`hardMax` ten times the slider, `period` on every loop knob, `scale: "log"` on frequencies, a `@curve` for a dissolve or falloff the user will want to draw. Every knob used; 10 to 20 of them.

## Checking (REQUIRED, and how to see what you made)

- Render the `@preview` sweep as a sheet at 1024 and look at the arc of the whole life, then single frames with `frames: [n]` at 1024 for the edges, on `backdrop` dark (the default) and once on `alpha` (coverage as gray). `values` does not override a node's own sweep; `frames` picks frames of it. A `sweep` you pass yourself names the CONST (`progress`), while `@preview(sweep: ...)` names the label (`Progress`).
- A tintable white-on-transparent texture is a `value` node: one channel, Studio's Color does the rest. A `color` node is for baked color.
- An answer with a `note` and no `backdrop` came from a Lab tab older than backdrops: its picture is raw RGBA, so ask the user to reload lab.zili.dev before judging edges or glow.
- Keep every value in range: saturate a mask after adding or subtracting noise, clamp before `pow` (a negative base is undefined and renders black or garbage), add an epsilon to every divisor, return alpha in 0..1 with rgb never above alpha, and keep a warp offset signed (a shape that slides toward a corner as Warp rises has an unsigned one).
- Check the ends with `values`: Tears 0 and 100, Ripple 0, Size at the slider's min; a hairline, a seam or a popping frame shows at the ends first.
- A loop node's own `@preview` sweep from 0 to 100 includes both ends, so its sheet shows the same frame twice; that is fine for a preview. For a sheet the Asset Lab steps the clip's frames itself (frame n of N is n / N of the period), so declare `period: 100` and let it step, and check frames 0 and N-1 read as neighbors.
- A radial slit, a hairline along an axis or dashes along a thin shape: a derivative across a fold (`abs`, `fract`, a sector index, `atan2`'s seam) fed to `fx_aa`. A fold is harmless while its line lies deep inside the shape (`abs(x)` down the middle of a tongue); it bites where the fold line meets an edge (a sector seam a spike crosses, the center of a ring, `fract` at a cell wall). There, take the pixel from `fx_pixel(q: vec2f) -> f32` on the unfolded coordinate and build coverage as `clamp(0.5 - d / px, 0.0, 1.0)`, as the prelude's `fx_pixel` note says. Spikes and petals built per sector evaluate the neighbor sectors too, so a jittered shape is never cut at the seam.
- A half-bright hairline along a spike's axis, a ring that will not go away, rays to the frame edge: a shape animated to ZERO width leaves a field that is exactly 0 along a line, and `fx_aa(0)` is half coverage. Guard every width that can reach 0 (`if (half_w < 4e-4) { return -1.0; }`, `select(-1.0, ring_f, ring_hw > 4e-4)`), and cut past a tip with a slope of 1 (`min(f, len - along)`): a taper flatter than a pixel per frame unit stays within a pixel of zero all the way to the edge at sheet cell sizes.
- Alpha 1 to 4 at the cell edge from an `exp` glow draws a box in a sheet. Floor or window every falloff so it reaches exactly 0 before the margin: `max(exp(-x / span) - exp(-2.5), 0.0) / (1.0 - exp(-2.5))`.
- Alpha never reaching 1, every edge soft, the body gray: you added terms. Go back to The method.

## Worked example

`energy-membrane.wgsl` in this folder is the method as one 90 line node: a `color` generator whose `f = min(min(outer, inner), holes)` is read as `dist = f * radius`, lit by `exp(-abs(dist) / rim)` with `rim` 0.8% thinning to 0.15, composited edge over fill with a halo behind, noise read at a position that flows outward (`dirn`, `track`), holes from a threshold that rises with Progress, and a life gated by `smoothstep` windows. Copy its shape for any sheet, ring, membrane or shockwave; change the field for the subject.

The same method for other subjects:

| Subject | The field `f` | What moves |
|---|---|---|
| Impact burst | `max(core, spikes)` with spikes per sector, lengths hashed, joined with the ring by `max` | spikes lead, ring outruns them, spikes thin to hairlines and go |
| Fire tongue (loop) | `min(body_profile, licks)` where licks are `noise(q - (0, phase * cells)) - level(v)`, the level near the noise floor at the base and rising with height | licks rise through the body and detach at the top; a lick field steeper than the body (x1.4) keeps its dark band thin |
| Smoke puff | `max` of a few circles (lobes), domain-warped, minus a threshold that eats from the edge | lobes roll (sample point turns), the threshold rises |
| Slash / crescent | `fx_sd_arc` or a crescent of two circles, tapered along its sweep, streaks inside from stretched noise thresholds | the lead edge brightens, the trailing edge erodes |
| Lightning | `fx_cell_wall2` filaments or a hairline polyline, thresholded | a Seed per frame; branches flicker by a threshold on a second noise |
| Beam / trail | a band across x, streaks along y from noise with a whole-cell period | scrolls by whole cells per Phase |

## Anti-patterns

| What you wrote | What it looks like | Instead |
|---|---|---|
| Six `exp()` terms added, alpha clamped | gray mist, nothing crisp, alpha under 1 | one field, `fx_aa`, edge over fill |
| `fbm3` with 3 octaves at 0.5 on the edge | mottled fbm soup | 1 octave at 0.4, threshold for shapes |
| `smoothstep(-w, w, g)` on a radius-unit field | soft at one size, blurry at another | `fx_aa(-f * radius)` |
| A rim width of 5% with four multipliers | glows, not edges | one `rim` under 1%, one `exp` |
| Scrolling noise z for "morph" | breathing in place | advect: sample along the motion |
| Progress scales everything | a zoom | rims thin, holes open, spikes shorten |
| Opaque body with a dark outline on an additive texture | dim blob, outline invisible | bright core to clear edge, no dark pixels |
| 16 identical frames with jitter | a stutter, not a flipbook | thresholds that travel and detach |
| `fx_aa` on a folded coordinate | hairlines on axes, dashes | `fx_pixel(q)` on the unfolded coordinate |
