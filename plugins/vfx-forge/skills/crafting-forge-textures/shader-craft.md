# Writing a WGSL node that looks good

For a shape no stage draws. Format, directives and house rules: vfx-forge skill, reference/shaders/overview.md; the example nodes there show a file that passes. Structure decides the look: a node that adds soft falloff terms renders as gray mist, one that builds a single signed field and reads it in pixels renders crisp.

## The method

1. **One signed field `f`** for the whole shape, positive inside, in units of the shape's radius. Parts join by `min` (cut, intersect) or `max` (add): the outer edge (`outer_r - u`), a hollow (`u - hollow_r`), holes and tears (`noise - threshold`), spikes, petals. A part that matters only for a while is gated by `smoothstep(a, b, t)` on its own threshold.
2. **Read it once in frame units,** where the shorter axis is 1: `dist = f * radius`, coverage `fx_aa(-dist)`. A `smoothstep` over a field in shape units is right at one size and a blur at another. A clip plane goes on the coverage only (`fx_aa(-min(dist, plane))`), so inner bands keep their rounded ends.
3. **Light the edges from the same distance:** `edge = exp(-abs(dist) / rim)`, `rim` 0.2% to 1% of the frame. Every contour gets the same hairline; over 3% is a glow. An inner flat band is `fx_aa(-(dist - band_w))`, which needs a true distance: for a `max` of wedges build a second, fatter set instead.
4. **Edge over fill, halo behind.** Adding the terms and clamping averages every color toward gray and keeps alpha under 1.
   ```wgsl
   let ea = clamp(edge, 0.0, 1.0);
   let alpha = ea + fill * (1.0 - ea);
   let rgb = rim_color * ea + body_color * fill * (1.0 - ea);
   let halo_rgb = halo_color * halo * (1.0 - alpha);
   return vec4f(rgb + halo_rgb, alpha + halo * (1.0 - alpha));
   ```
5. **Life in phases:** a window per feature (ignition, holes opening, erosion, the rim thinning), each its own `smoothstep` on `t`. One `t` that scales everything looks like a zoom.

`energy-membrane.wgsl` in this folder is the method as one node. Copy its structure and change the field:

| Subject | The field | What moves |
|---|---|---|
| Hit burst | `max(core, spikes)`, spikes per sector with hashed lengths, the ring joined by `max` | spikes lead, thin to hairlines and go; the ring outruns them |
| Fire tongue (loop) | `min(body, licks)`, licks being `noise(q - (0, phase * cells)) - level(v)`, the level rising with height | licks rise and detach at the top |
| Smoke puff | `max` of a few warped circles, minus a threshold eating from the edge | the sample point turns, the threshold rises |
| Slash | `fx_sd_arc` tapered along its sweep, streaks from stretched noise | the lead edge brightens, the trail erodes |
| Lightning | `fx_cell_wall2` filaments or a polyline, thresholded | a Seed per frame |
| Beam, trail | a band across x, streaks along y with a whole-cell period | whole cells per Phase |

## Noise

- **One octave shapes:** `fx_fbm2(q, vec2f(0.0), 1, 0.4, 0u, seed)`, sampled several times at other scales and seeds for other jobs. Three octaves on an edge read as procedural. Fills may take 2 or 3.
- **Shapes come from thresholds.** `noise - level` joined with `min`, the level moving over time, cuts a real contour that step 3 lights; noise subtracted as a soft term only fades. Start the level near the noise's low end where nothing should open.
- **Advect, do not scroll:** sample at a point that moves with the material (`dirn = (cos(turn), sin(turn))`, `track = r * k + motion`). Moving a 3D noise's z only makes it breathe in place.
- **Warp the domain** (`q + (noise(q * s) - 0.5) * amp`) for an organic outline, the circle itself built from the true radius.
- **A loop moves whole cells** per 100% of Phase, and Phase 0 equals Phase 100.

## Time

- Something travels: licks rise and break off, holes drift, rims flicker along their length.
- Growth comes with rims thinning, holes opening and the body draining, so every frame has another silhouette.
- A burst snaps: `grow = 1 - pow(1 - t, burst)`, `burst` 2 to 4. The first frame is small, the last nearly empty.

## Value

- Decide the blend first. Under LightEmission 1 dark pixels vanish: bright core to clear edge, no dark outline. Under 0 dark tones carry the form.
- Alpha reaches 1 somewhere. Flat tones come from thresholds on the field or a `@gradient` with hard stops.
- A tintable texture is a `value` entry (one channel); a `color` entry is for baked color, put in a `@gradient` read by the field's depth. `color` and `effect` return premultiplied linear RGBA; the export writes straight alpha by itself.

## High pass

Lifts the detail out of a soft picture. In an `effect`:

```wgsl
let here = fx_unpremul(above(p));
let side = f32(min(above_size().x, above_size().y));
let lod = log2(max(pct(radius) * side, 1.0));
let soft = fx_unpremul(above_lod(p, lod));
let v = clamp(0.5 + (fx_luma(here.rgb) - fx_luma(soft.rgb)) * pct(gain), 0.0, 1.0);
return fx_premul(vec4f(vec3f(v), here.a * mix(1.0, v, pct(cut))));
```

## Knobs

10 to 20, all used, named for the user: Progress or Phase, Size, Burst, one or two shape knobs, RimWidth, Body, Glow, colors, Seed. `hardMin` and `hardMax` ten times the slider, `period` on loop knobs, `scale: "log"` on frequencies, a `@curve` where the user will want to draw.

## Checking

Render the `@preview` sweep as a sheet at 1024, then single `frames` for the edges, on dark and on `alpha`; then the ends with `values` (Tears 0 and 100, Size at its minimum), where hairlines and seams show first.

| What you see | Cause | Fix |
|---|---|---|
| Gray, soft, alpha never 1 | terms added together | the method: one field, edge over fill |
| A hairline along an axis, dashes, a radial slit | `fx_aa` on a folded coordinate (`abs`, `fract`, a sector, `atan2`'s seam) where the fold meets an edge | `fx_pixel(q)` on the unfolded coordinate, coverage `clamp(0.5 - d / px, 0.0, 1.0)`; evaluate neighbor sectors too |
| A half-bright line where a shape should be gone | a width animated to 0 leaves the field at 0, and `fx_aa(0)` is half | `if (half_w < 4e-4) { return -1.0; }`, and `min(f, len - along)` past a tip |
| A box around each cell | an `exp` glow that never reaches 0 | `max(exp(-x / span) - exp(-2.5), 0.0) / (1.0 - exp(-2.5))` |
| Black or garbage pixels | `pow` of a negative, a divisor of 0 | clamp first, add an epsilon |
| The shape slides to a corner as Warp rises | an unsigned offset | subtract 0.5 from the noise |
| 16 alike frames | nothing travels | a threshold moving along the direction of travel |
