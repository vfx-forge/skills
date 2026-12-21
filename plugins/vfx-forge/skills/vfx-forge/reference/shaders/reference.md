# Prelude reference

Everything here is in scope in every node file without an import. Signatures and docs only, generated from the compiler your node is built with. Look a helper up by name; the overview has the ones you will use most.

## Core: the frame, the image above, curves, gradients, units, textures, points

Always available to every node.

```wgsl

struct Curve { row: u32 }

struct Gradient { row: u32 }
const curve_linear = Curve(0u);
const curve_ease = Curve(1u);
const curve_inverse = Curve(2u);
const gradient_grey = Gradient(3u);
const gradient_transparent = Gradient(4u);
const gradient_fire = Gradient(5u);
const curve_one = Curve(6u);
const curve_bell = Curve(7u);

// The output's resolution in pixels, its aspect, and the frame's time from 0 to 1.
fn frame() -> vec2f;

fn frame_ratio() -> f32;

fn time() -> f32;

// Tiling: 0 off, 1 both, 2 horizontal, 3 vertical. wrap() and wrap_texel()
// honor it; above() and above_texel() already go through them.
fn tiling() -> u32;

fn wrap(p: vec2f) -> vec2f;

fn above_size() -> vec2u;

fn wrap_texel(t: vec2i) -> vec2i;

// The image above this node: bilinear at a uv, or exact at a texel.
fn above(p: vec2f) -> vec4f;

fn above_texel(t: vec2i) -> vec4f;

// A level of the image above, fractional levels blended, and a read over the
// footprint two derivatives span. The compiler asks the page to
// build the chain only for a pass whose text names one of these two, so a
// stack that never asks pays nothing; without a chain both give level 0.
fn above_lod(p: vec2f, lod: f32) -> vec4f;

// The derivatives are the CALLER's on purpose. Taken of wrap(p) they would
// read the jump back across the seam as a whole image of footprint, and the
// tile edge would come back the average color of the picture.
fn above_grad(p: vec2f, dx: vec2f, dy: vec2f) -> vec4f;

// The size of the texture this pass is writing, which is not the frame's
// wherever a node scaled it down, and where a repeated pass has got to.
// frame() stays the OUTPUT's resolution in every pass.
fn target_size() -> vec2f;

fn iteration() -> u32;

fn iterations() -> u32;

fn curve(c: Curve, x: f32) -> f32;

// The key's envelope (its random range in the plugin), for a node to jitter with its own noise: curve(c, x) + curve_envelope(c, x) * n, n in -1..1.
fn curve_envelope(c: Curve, x: f32) -> f32;

fn gradient(g: Gradient, x: f32) -> vec4f;

// Units: percent of the shorter axis, degrees clockwise on screen. Space is
// y down (uv.y = 0 is the top row), so (cos, sin) turns clockwise as seen.
fn pct(x: f32) -> f32;

fn deg(a: f32) -> f32;

fn dir(a: f32) -> vec2f;

// The node's own textures, one slot per @texture in file order.
struct Texture { slot: u32 }

fn size_of(t: Texture) -> vec2u;

// Filtered and wrapped as above() is, at a level of its chain.
fn read_lod(t: Texture, p: vec2f, lod: f32) -> vec4f;

fn read(t: Texture, p: vec2f) -> vec4f;

// Exact, wrapped by the texture's OWN size, which is not the frame's wherever
// the texture is scaled down.
fn read_texel(t: Texture, i: vec2i) -> vec4f;
alias Stack = Texture;

// One quad of an @instances pass. `position` is uv space, y down; `a` and
// `b` are the placer's own, interpolated across the quad.
struct Varying {
	position: vec2f,
	a: vec4f,
	b: vec4f,
}

// One point of the run. `along` and `tangent` are MEASURED:
// a node reads them and never writes them.
struct Point {
	position: vec2f,
	size: f32,
	value: f32,
	turn: f32,
	id: f32,
	along: f32,
	tangent: f32,
}

fn points_max() -> u32;

fn strands_max() -> u32;

fn strands_in() -> u32;

fn count_in(strand: u32) -> u32;

fn closed_in(strand: u32) -> bool;

fn point_in(i: u32, strand: u32) -> Point;

// The point a fraction of the way along a strand's LENGTH, every attribute
// interpolated: what an even resample, a trim and a branch are all made of.
// On a closed strand the span past the last point runs back to the first.
fn point_at(strand: u32, along: f32) -> Point;
```

## fx_: the helper library

Hashes, noise, cells, signed distances, anti-aliasing, placement, color spaces, blur chains, distance fields and point tables. Names starting with fx_ are reserved: call them, never declare your own.

```wgsl

// One LCG step, then PCG's xorshift-multiply-xorshift output permutation.
fn fx_pcg(v: u32) -> u32;

// Folding several words into one: each is mixed before it is carried into the
// next, so no pair of inputs can cancel out.
fn fx_mix2(a: u32, b: u32) -> u32;

fn fx_mix3(a: u32, b: u32, c: u32) -> u32;

fn fx_mix4(a: u32, b: u32, c: u32, d: u32) -> u32;

fn fx_mix5(a: u32, b: u32, c: u32, d: u32, e: u32) -> u32;

// The top 24 bits as a float in 0..1, never 1.
fn fx_unorm(x: u32) -> f32;

// A negative cell index is its two's complement word: the hash treats the
// lattice as unsigned and wraps at the ends of i32 like any other cell.
fn fx_word(x: i32) -> u32;

fn fx_hash11(x: i32, seed: u32) -> f32;

fn fx_hash12(x: i32, seed: u32) -> vec2f;

fn fx_hash13(x: i32, seed: u32) -> vec3f;

fn fx_hash21(c: vec2i, seed: u32) -> f32;

fn fx_hash22(c: vec2i, seed: u32) -> vec2f;

fn fx_hash23(c: vec2i, seed: u32) -> vec3f;

fn fx_hash33(c: vec3i, seed: u32) -> vec3f;

fn fx_hash44(c: vec4i, seed: u32) -> vec4f;

// A whole number wrapped into 0 to n - 1, n kept at 1 or more. WGSL defines %
// on a negative value, but naga also writes a pass as GLSL ES, where it is
// undefined and drivers disagree, so these only ever take % of a value that is
// not negative. The vector forms pick per axis with arithmetic, not select(),
// for the ES 3.00 reason below.
fn fx_wrap_i(a: i32, n: i32) -> i32;

fn fx_wrap_i2(a: vec2i, n: vec2i) -> vec2i;

fn fx_wrap_i3(a: vec3i, n: vec3i) -> vec3i;

fn fx_wrap_i4(a: vec4i, n: vec4i) -> vec4i;

// Which cell to hash when the lattice repeats: a period of 0 on an axis means
// that axis does not wrap. Everything that tiles goes through these, so a
// lattice tiles by hashing the same cell at both ends, never by a second
// sample. The modulus is kept at 1 or more so no backend meets a division by
// zero on the axes that do not wrap. The choice per axis is whole-number
// arithmetic, not select(): naga writes a select on a whole-number VECTOR to
// ES 3.00 as mix(ivec, ivec, bvec), which only ES 3.10 has, and a WebGL2
// driver refuses the program (a scalar one is written as a ternary and is fine).
fn fx_wrap_cell2(c: vec2i, period: vec2f) -> vec2i;

fn fx_wrap_cell3(c: vec3i, period: vec3f) -> vec3i;

fn fx_wrap_cell4(c: vec4i, period: vec4f) -> vec4i;

// Whether the tab wraps a sphere: its Tiling is Sphere. Off a sphere,
// fx_sphere_at answers nothing a node should read.
fn fx_sphere_on() -> bool;

// The point on the sphere a tab position lands on, in frame units: the top
// row is the band's To, and the sphere is sized so a meridian across the tab
// is as many frame units as the tab is tall, so a cell is the size it is flat
// at the band's equator and stays that size up to the pole.
fn fx_sphere_at(p: vec2f) -> vec3f;

// The tab position of a direction on the sphere, which is fx_sphere_at the
// other way round, as an offset from the tab position `near`: a direction
// across the band's seam or over a pole runs on past the tab's edge rather
// than jumping a whole tab back, and wrap() reads the same place there.
fn fx_sphere_uv(dir: vec3f, near: vec2f) -> vec2f;
const fx_tau = 6.28318530717958647;

// Perlin's fade and its derivative, 30t^2(t - 1)^2.
fn fx_fade2(t: vec2f) -> vec2f;

fn fx_fade3(t: vec3f) -> vec3f;

fn fx_fade3_d(t: vec3f) -> vec3f;

fn fx_fade4(t: vec4f) -> vec4f;

// A hashed direction: uniform on the circle, and uniform on the sphere by
// picking the height first, since a sphere's area is uniform in height.
fn fx_grad2(c: vec2i, seed: u32) -> vec2f;

fn fx_grad3(c: vec3i, seed: u32) -> vec3f;

// Uniform on the sphere in four dimensions: the share of the length that
// lies in the first pair of axes is uniform, and each pair turns on its own.
fn fx_grad4(c: vec4i, seed: u32) -> vec4f;

fn fx_noise2(p: vec2f, period: vec2f, seed: u32) -> f32;

fn fx_noise3(p: vec3f, period: vec3f, seed: u32) -> f32;

fn fx_noise4(p: vec4f, period: vec4f, seed: u32) -> f32;

// Value and the analytic derivative with respect to p. The value is
// sum over corners of n_c * W_c(u), so the derivative is the sum of the
// corners' own gradients under the same weights, plus the value's change
// through the weights, which is where the fade's derivative comes in.
fn fx_noise3_d(p: vec3f, period: vec3f, seed: u32) -> vec4f;

// The period a node should ask for, given the feature count it wants: whole
// cells on the axes tiling wraps, 0 on the others. A node writes
// `let period = fx_tile_period(vec2f(frequency));` and scales its domain by
// the period where it is not 0, so a tiled axis always holds whole cells.
fn fx_tile_period(cells: vec2f) -> vec2f;

// A turn of about 37 degrees, from the 3-4-5 triangle: no octave's lattice
// lines up with the last one's for many octaves.
const fx_octave_turn = mat2x2f(0.8, 0.6, -0.6, 0.8);

// Its twin in space: a turn of about 74 degrees about the axis (1, 2, 2),
// from the quaternion (4, 1, 2, 2) over 25, so every entry is exact and the
// angle is no simple fraction of a turn.
const fx_octave_turn3 = mat3x3f(0.36, 0.8, -0.48, -0.48, 0.6, 0.64, 0.8, 0.0, 0.6);

// The mode's deviation from its anchor, and the anchor itself.
fn fx_octave_deviation(n: f32, mode: u32) -> f32;

fn fx_mode_anchor(mode: u32) -> f32;

fn fx_fbm2(p: vec2f, period: vec2f, octaves: i32, roughness: f32, mode: u32, seed: u32) -> f32;

fn fx_fbm3(p: vec3f, period: vec3f, octaves: i32, roughness: f32, mode: u32, seed: u32) -> f32;

// A field read at a point in space, the point on a sphere a tab wraps: xyz
// never has to tile, so every octave turns all three together as fx_fbm3
// turns its plane, and w is the axis Evolution loops through, doubled with
// its period so the lap stays whole. The shift moves every octave off the
// last one's lattice points, on w as well.
fn fx_fbm4(p: vec4f, period: vec4f, octaves: i32, roughness: f32, mode: u32, seed: u32) -> f32;

// Evolution moves noise along a third axis whose lattice repeats, so one lap
// of the knob is one lap of the field: x is the z to sample, y is that axis's
// period in cells. EvolutionRange is how many cells a lap crosses, which is
// how different the picture gets within the lap; 100% is two cells.
fn fx_loop_z(evolution: f32, range: f32) -> vec2f;

struct fx_cell {
	f1: f32,
	f2: f32,
	id: vec2i,
	offset: vec2f,
}

// 0 Euclidean, 1 Manhattan, 2 Chebyshev.
fn fx_distance(d: vec2f, metric: u32) -> f32;

fn fx_cells2(p: vec2f, period: vec2f, jitter: f32, metric: u32, seed: u32) -> fx_cell;

// Where the point of one cell sits, as an offset from the sample's own cell,
// in cells. The point is pushed off its center by a hashed ANGLE and radius
// rather than by a hashed pair of offsets, so that Evolution can turn it about
// its own center without ever leaving the cell: `spin` is that turn in radians
// and `travel` the ceiling on how many whole turns a point takes in one lap,
// which is what keeps the arrangement from coming back to its start half way
// through.
fn fx_cell_spot(home: vec2i, step_to: vec2i, period: vec2f, jitter: f32, spin: f32, travel: f32, seed: u32) -> vec2f;

// The distance from the sample to the WALL of the cell it is in, in cells: the
// web of lines where two cells meet, which is what a vein network, a caustic
// filament and a cracked surface are all drawings of.
//
// Not the gap between the two nearest points (fx_cells2's f2 - f1): that gap
// falls to zero on a wall, but it grows at a rate set by how the two cells
// meet, so a line drawn from it has a width that wanders, and it is wrong
// outright wherever the second nearest point lies outside the cells scanned.
//
// The wall between the nearest point a and a neighbor b is the perpendicular
// bisector of the segment ab, since every point on it is as far from a as from
// b. It passes through the midpoint (a + b) / 2 with the unit vector from a to
// b as its normal, so the distance from the sample to it is what is left of
// (midpoint - sample) along that normal, and the cell's own wall is the nearest
// of them. Three lines, and a width taken off this is a real width.
//
// The scan is five cells across, not three. Three is enough for the distance
// to the nearest point, where being one cell out is a small error in a smooth
// field, but here the nearest point decides which walls exist at all: take the
// wrong one and the bisectors come back NEGATIVE, which draws a bright wedge.
// A point sits within half a cell of its own center, so a point three cells
// away is at least 2 away and the nearest of the twenty-five is at most 1.21:
// five across is exact.
fn fx_cell_wall2(p: vec2f, period: vec2f, jitter: f32, spin: f32, travel: f32, seed: u32) -> f32;

// The same scan in space, for a field read at the point on a sphere a tab
// wraps: one point per cube, the twenty-seven cubes around the sample's own.
// A point sits in a ball of half a cell about its cube's center, uniform over
// the ball at jitter 1, and Evolution turns it about that center in a plane
// of its own, `spin` times a whole number of turns of at most `travel` a
// lap, as fx_cell_spot turns a point in the plane. Space never has to tile,
// so nothing here wraps.
struct fx_cell3 {
	f1: f32,
	f2: f32,
	id: vec3i,
	offset: vec3f,
}

fn fx_distance3(d: vec3f, metric: u32) -> f32;

fn fx_cells3(p: vec3f, jitter: f32, metric: u32, spin: f32, travel: f32, seed: u32) -> fx_cell3;

// Turning a point BACK by an angle, for shapes that are written in their own
// upright frame. Kept here so the module stands alone.
fn fx_sd_turn(p: vec2f, a: f32) -> vec2f;

fn fx_sd_circle(p: vec2f, r: f32) -> f32;

// Outside, the nearest point is on the near face or at a corner, which is what
// the positive part of |p| - half measures. Inside, every component is
// negative and the nearest wall is the least negative one.
fn fx_sd_box(p: vec2f, half_size: vec2f) -> f32;

// A rounded box is the smaller box's field read at a distance r, which is what
// rounding a corner is.
fn fx_sd_round_box(p: vec2f, half_size: vec2f, r: f32) -> f32;

// A regular n-gon with circumradius r. Fold the plane into one of the n
// sectors, each centered on an edge's normal; inside that sector the whole
// boundary is that one edge, and its ends are the polygon's own vertices, so
// clamping the projection to the edge gives the exact distance. The sectors
// are counted from straight down, so every polygon sits on a flat base: a
// triangle points up, a square stands square.
fn fx_sd_ngon(p: vec2f, r: f32, n: i32) -> f32;

// An n-pointed star: fold into one half point, whose boundary is the single
// segment from the outer tip to the inner valley. inner is the valley's
// radius as a fraction of r.
fn fx_sd_star(p: vec2f, r: f32, n: i32, inner: f32) -> f32;

fn fx_sd_segment(p: vec2f, a: vec2f, b: vec2f) -> f32;

// The distance to an arc's center line. The arc is turned upright and folded
// across its own bisector, so one end covers both: inside the sweep the
// nearest point is on the circle, outside it is that end.
fn fx_sd_arc(p: vec2f, r: f32, start_deg: f32, sweep_deg: f32) -> f32;

fn fx_sd_ring(p: vec2f, r: f32) -> f32;

// Growing a shape by r rounds every corner it has, because the set of points
// within r of it is exactly that.
fn fx_op_round(d: f32, r: f32) -> f32;

// A band of half width thickness centered on the boundary: the shape becomes
// its own outline.
fn fx_op_onion(d: f32, thickness: f32) -> f32;

// Coverage of the inside of a signed distance field: 1 well inside, 0 well
// outside, and the pixel's own share where the edge crosses it.
fn fx_aa(d: f32) -> f32;

// step(edge, x) without the stairstep, on any field, not only a distance.
fn fx_aa_step(edge: f32, x: f32) -> f32;

// The shared Softness ramp: 0 outside the shape, rising to 1 at a depth of
// softness percent of size, which is the node's own size so the ramp keeps
// its look when the shape is scaled. A ramp narrower than a pixel is a hard
// edge, and the max below turns it back into fx_aa exactly, so softness 0 and
// the analytic coverage are the same expression.
fn fx_soft(d: f32, softness: f32, size: f32) -> f32;

// One pixel's reach, in whatever units the coordinate handed in is written in.
// It is taken on a coordinate that never FOLDS, which a distance already has:
// abs() at the middle of a ring, fract() at the edge of a cell, a max() where
// two boundaries meet. A derivative across one of those folds is not the
// pixel, it is the fold, and a coverage divided by it lights specks in some
// pixels and nothing in the next. Every hairline below asks for its pixel this
// way, and so the answer is the same all along the line.
fn fx_pixel(q: vec2f) -> f32;

// fwidth(v) of a value built from an angle. atan2 wraps by a whole turn on
// the half line behind its center, and v jumps there with it by a whole
// number of laps, so fract(v) and anything drawn from it never see the jump.
// A derivative taken across it does: it reads the jump as the pixel, every
// pixel on that line is drawn as if a whole lap fell inside it, and a dashed
// line runs from the center to the edge of the frame, dashed because only the
// 2x2 blocks the line passes through take a derivative across it.
//
// turn is the bare angle in turns, atan2(y, x) / radians(360.0) or that plus
// a constant, with the exact center nudged off zero; laps is how far v moves
// for one whole turn of it, a whole number (an arm or repeat count, a number
// of cells round), or 0 where v is not built from the angle at all. A laps
// that is not whole leaves fract(v) a real step on that line, and this would
// then draw it without antialiasing. Between neighboring pixels an angle
// cannot turn half a turn anywhere but within a pixel of its center, so a step
// longer than that is the wrap, and the laps it carried are taken back off.
// Everywhere off that line nothing wrapped and the answer is fwidth(v) itself,
// to the bit, so a node that moves to this keeps its look.
fn fx_angle_fwidth(v: f32, turn: f32, laps: f32) -> f32;

// A line thinner than the pixel it lands on cannot be drawn where it is: the
// edge crosses some pixels and misses the ones between, and what was a line
// comes out as dashes, or as nothing at all. So it is drawn a whole pixel wide
// and dimmed by the share of that pixel it really covers, which is the same
// light in the same place and fades away smoothly as the width goes to zero.
//
// Given the half width a node WANTS and the pixel it is drawing on, this says
// how much wider than that it has to go (x) and what it must then be dimmed by
// (y). Anything a pixel across or more asks for no growth and no dimming, both
// exactly, so a line wide enough to draw is the same line it always was:
//
//   let hair = fx_hairline(half_width, fx_pixel(q));
//   let cover = fx_soft(d - hair.x, softness, depth) * hair.y;
//
// where d is the node's own distance to the line's EDGE. A half width of
// nothing is nothing drawn, which is what a width of nothing means.
fn fx_hairline(half_width: f32, pixel: f32) -> vec2f;

// Columns, so fx_rot(a) * v turns v clockwise on screen and v * fx_rot(a)
// turns it back, which is what placing a shape needs.
fn fx_rot(a_deg: f32) -> mat2x2f;

fn fx_to_frame(p: vec2f) -> vec2f;

fn fx_from_frame(q: vec2f) -> vec2f;

// uv to the shape's own frame space: position in percent from the center,
// rotation in degrees, scale in percent (100 is as drawn), stretch in percent
// from -100 to 100. Stretch widens along the shape's local x and narrows y by
// the same factor, so the shape keeps its area; 100 is four times as wide as
// it is tall, and -100 is the same the other way.
fn fx_place(p: vec2f, position: vec2f, rotation: f32, scale: f32, stretch: f32) -> vec2f;

// The sRGB transfer function, both ways. The linear toe below the knee is part
// of the standard, not an approximation of it.
fn fx_srgb_to_linear(c: vec3f) -> vec3f;

fn fx_linear_to_srgb(c: vec3f) -> vec3f;

// Rec. 709 luminance, the weights the linear chain is built on.
fn fx_luma(c: vec3f) -> f32;

// A cube root that keeps the sign, so a channel that has drifted slightly
// negative comes back rather than turning into a NaN.
fn fx_cbrt(x: f32) -> f32;

fn fx_oklab(c: vec3f) -> vec3f;

fn fx_from_oklab(lab: vec3f) -> vec3f;

// The same space in polar form: lightness, chroma, and a hue in degrees. Hue
// is what a Hue knob turns and chroma is what a gamut clip walks down.
fn fx_oklch(c: vec3f) -> vec3f;

fn fx_from_oklch(lch: vec3f) -> vec3f;

// Hue in degrees, saturation and value in 0..1.
fn fx_hsv(c: vec3f) -> vec3f;

fn fx_from_hsv(hsv: vec3f) -> vec3f;

// The chain is premultiplied; a node that works on color unpremultiplies
// first and premultiplies on the way out. The glue keeps rgb no larger than
// alpha, so the divide below never runs away.
fn fx_premul(c: vec4f) -> vec4f;

fn fx_unpremul(c: vec4f) -> vec4f;

// lowbias32-style integer hash, 0..1, that Dissolve picks its pixels with.
// Fixed across frames: Dissolve must not shimmer.
fn fx_dissolve_hash(p: vec3u) -> f32;

// Polynomial smooth minimum and maximum with width k; k <= 0 is the hard one.
fn fx_smooth_min(a: f32, b: f32, k: f32) -> f32;

fn fx_smooth_max(a: f32, b: f32, k: f32) -> f32;

// The W3C soft-light: Overlay softened, with no hard band at the middle.
fn fx_soft_light(b: f32, f: f32) -> f32;

// One mode on one channel: b the image above, f the card, both straight sRGB
// in 0..1, k the smoothness of Lighten and Darken. The W3C compositing
// spec's formulas, whose Soft Light is the W3C soft light and not Photoshop's
// own; Linear Light and Divide, which the spec leaves out, are Photoshop's.
// Replace, Normal, Behind and Dissolve never arrive here.
fn fx_blend_channel(b: f32, f: f32, mode: u32, k: f32) -> f32;

// The whole Blending section: `top` over `base`, both premultiplied linear,
// in `mode` by `amount` (0..1). The modes by number: 0 Replace, 1 Normal,
// 2 Behind, 3 Dissolve, 4 Add, 5 Screen, 6 Lighten, 7 Color Dodge, 8 Multiply,
// 9 Darken, 10 Color Burn, 11 Subtract, 12 Overlay, 13 Difference,
// 14 Soft Light, 15 Hard Light, 16 Linear Light, 17 Divide.
// `smoothness` (0..1) rounds Lighten and Darken; Dissolve spends the amount on
// its own probability, picking pixels by `pixel` and `salt`.
fn fx_blend(base: vec4f, top: vec4f, mode: u32, amount: f32, smoothness: f32, pixel: vec2i, salt: u32) -> vec4f;

// The variance-preserving blend of Heitz and Neyret (2018), written from the
// paper's formula: a weighed `sum` of readings of one picture, whose weights
// add up to `w1` and whose squares add up to `w2`, keeps that picture's
// contrast where a plain sum would wash it out toward `mean`, the picture's
// average. Premultiplied in and out. It may overshoot, so alpha is clamped to
// 0..1 and color to the alpha.
fn fx_keep_contrast(sum: vec4f, w1: f32, w2: f32, mean: vec4f) -> vec4f;

// Distance from p to the segment ab, and how far along that segment the
// nearest point sits: one quad of a ribbon is this and a width.
fn fx_segment_distance(p: vec2f, a: vec2f, b: vec2f) -> vec2f;

// The join between two segments of a ribbon: the unit normal that bisects
// them, and how far out along it a mitered corner would have to reach, in half
// widths. `into` and `out_of` are the unit directions of travel. A reversal
// has no bisector, so the incoming normal is kept and the reach is enormous,
// which is what a MiterLimit is there to clamp.
fn fx_miter(into: vec2f, out_of: vec2f) -> vec3f;

// The image above, halved. The node writes it into a texture at scale 50.
fn fx_down(p: vec2f) -> vec4f;

// The same thirteen taps over one of the node's own textures, which is how
// every level of the pyramid past the first is built.
fn fx_down_from(t: Texture, p: vec2f) -> vec4f;

// A coarse level rebuilt into a finer one: a 3x3 tent, 1 2 1 / 2 4 2 / 1 2 1
// over sixteen, offsets in the SOURCE's texels. A plain bilinear read of a
// coarse level shows its texel grid; the tent is what takes the corners off.
fn fx_up(t: Texture, p: vec2f) -> vec4f;

// The level of a chain whose footprint is a radius of that many pixels: each
// level doubles the footprint, so the level is the log of the radius. Under
// one pixel there is no level to go to, so level 0 it is.
fn fx_blur_lod(radius_px: f32) -> f32;

// Where a texture of the chain stands, measured rather than assumed: how many
// halvings of the frame's shorter axis its own shorter axis is. A percent
// scale cannot halve exactly at every resolution (50, 25, 12, 6, 3, 2 of 128
// is 64, 32, 16, 8, 4, 3), so a node that asked for six levels gets six levels
// wherever they really landed, and the blend below stays right.
fn fx_level_of(t: Texture) -> f32;

// One step of the rebuild, a coarser level laid over a finer image: the fine
// image where the wanted footprint is no wider than the fine level itself, the
// coarse level brought up with the tent where it is wider, and a blend between
// the two levels in between. Run down a whole chain it is a magnification of 2
// at a time rather than one leap from a tiny texture to the frame, which is
// the difference between a round blur and a blocky one.
//
// The blend is linear in VARIANCE, not in the level. Mixing an image with a
// blur of it by a share w gives a kernel whose second moment is w of the
// blur's, so the width goes as the square root of the share: a half-and-half
// mix of a sharp level and one twice as wide is not half way between them, it
// is at 71% of the wider.
//
// A chain of halvings adds a fixed variance at each level, four times the one
// before it, so the variance at level n goes as 4^n - 1: nothing at level 0,
// which is the image itself, and four times as much per level after that. The
// one cancels between the two differences below, so 4^level is what is
// written; fx_blur_level is the same relation read the other way round.
fn fx_up_blend(fine: vec4f, fine_level: f32, coarse: Texture, p: vec2f, level: f32) -> vec4f;

// The level of a chain whose Gaussian has that many pixels of standard
// deviation, where one level of the chain is worth that many pixels: the inverse
// of sigma = step * sqrt(4^level - 1), which is the variance above written as
// a width. It is smooth through zero, where fx_blur_lod's log has to be held.
fn fx_blur_level(sigma_px: f32, step: f32) -> f32;

// A seed stores its own uv; everything else stores nothing, which is what the
// negative alpha says.
fn fx_jfa_seed(inside: bool, p: vec2f) -> vec4f;

// The offset from one uv to another in FRAME units, where the shorter axis is
// 1, taken the short way round on an axis the stack tiles.
fn fx_jfa_offset(a: vec2f, b: vec2f) -> vec2f;

// One step of the flood: the stride starts at half the frame and halves each
// iteration, which is what iterations() and iteration() are for, and never
// falls under one texel.
fn fx_jfa_step(t: Texture, p: vec2f) -> vec4f;

// How far this texel is from the nearest seed, in frame units. A texel the
// flood never reached is as far as the frame's own diagonal, which is the
// furthest anything inside it can be.
fn fx_jfa_distance(t: Texture, p: vec2f) -> f32;

// A derivative has to be taken in UNIFORM control flow, so both candidates are
// computed for every pixel and the choice is made afterwards.
//
// The position itself jumps at a tile seam, where a warp sends neighboring
// pixels to opposite edges of the image, and a derivative taken across that
// jump reads as a whole image of footprint: the seam would come back the
// average color of the picture. So each derivative is taken twice, of the
// position and of the position moved half an image along, which puts the jump
// where nothing is looking, and the smaller of the two is the real footprint.
//
// Except where BOTH are large. A ground plane near its horizon travels whole
// tiles from one pixel to the next, so the position has wrapped several times
// over and neither reading means anything: which of them is smaller is an
// accident of where the wraps fell, and taking it under-reads the footprint by
// as much as it likes, which is the moire the chain was brought in to stop.
// Past an eighth of the image in one pixel there is no seam left to protect
// against, because the pixel really is covering that much, and the larger
// reading is the honest one. On a Perspective floor with its horizon in
// frame, the middle distance stops rippling and the far tiles stay an even
// gray.
const fx_foot_runaway = 0.015625;

fn fx_foot_one(a: vec2f, b: vec2f) -> vec2f;

fn fx_foot_grad(p: vec2f) -> mat2x2f;

fn fx_above_foot(p: vec2f) -> vec4f;

// How wide a footprint is in the texels of a picture that size: the longer of
// the two derivative vectors. Taken of a gradient rather than of a position so
// that a reader of some OTHER texture (the flat copy the compiler draws of a
// generator under a UV run) asks the same question of the same arithmetic,
// off the one gradient it already has.
fn fx_foot_width_of(g: mat2x2f, size: vec2f) -> f32;

// The same for the image above. A reader with a filter of its own asks this to
// know whether it is magnifying, where its own filter is the sharper answer, or
// minifying, where only the chain can stop the crawl.
fn fx_foot_width(p: vec2f) -> f32;

// One point of a table. `along` and `tangent` are MEASURED:
// fx_table_measure fills them and nothing else writes them.
struct fx_Point {
	position: vec2f,
	size: f32,
	value: f32,
	turn: f32,
	id: f32,
	along: f32,
	tangent: f32,
}

// The table is 512 points by 32 strands: row 0 the header, then two rows a
// strand. A node's @texture says `size: [512, 65]`, which is this.
fn fx_table_size() -> vec2u;

fn fx_table_points() -> u32;

fn fx_table_strands_max() -> u32;

fn fx_table_texel(t: Texture, x: u32, y: u32) -> vec4f;

// What a build pass writes. The header row holds (count, closed) a strand and,
// in its last texel, how many strands there are.
fn fx_table_head(count: u32, closed: bool) -> vec4f;

fn fx_table_total(strands: u32) -> vec4f;

fn fx_table_a(p: fx_Point) -> vec4f;

fn fx_table_b(p: fx_Point) -> vec4f;

// What a reader reads back.
fn fx_table_strands(t: Texture) -> u32;

fn fx_table_count(t: Texture, strand: u32) -> u32;

fn fx_table_closed(t: Texture, strand: u32) -> bool;

fn fx_table_point(t: Texture, i: u32, strand: u32) -> fx_Point;

// The MEASURE pass, whole: at texel `px` of the table `t` just built, the
// same texel with `along` and `tangent` filled in. `span` is
// frame() / min(frame()), so lengths are measured in FRAME space and a path's
// arc length does not stretch with the frame.
fn fx_table_measure(t: Texture, px: vec2u, span: vec2f) -> vec4f;

// ------------------------------------------------------------------ the ribbon
//
// One quad a segment, and the whole of the ribbon a quad draws is decided in
// its own local frame: x runs from the segment's first point towards its
// second, y across it. That frame is a rigid motion of frame space, so the two
// numbers interpolate exactly across the quad and the fragment has the
// segment's own coordinates without reading anything back.
//
// What a quad has to be told about its two ends is ONE number each. Where two
// segments meet, the plane that splits the corner between them passes through
// the shared point along the bisector of their normals; written in the
// segment's own frame, that bisector's component ALONG the segment is enough,
// since the other component follows from it (the join normal always leans to
// the +y side) and so does the miter's reach, which is one over that other
// component. Two values outside -1..1 stand for the two ways a strand stops:
// 2 an open end rounded off, 3 an open end cut flat.
fn fx_ribbon_cap(rounded: bool) -> f32;

// The join number for one end, given the unit directions into and out of the
// corner. `towards` is +x at the first point of a segment and -x at its second.
fn fx_ribbon_join(into: vec2f, out_of: vec2f, towards: vec2f) -> f32;

// How far past its point an end reaches, in half widths: one for a cap, and
// one over the cosine of the half angle for a mitered join.
fn fx_ribbon_reach(k: f32) -> f32;

// The quad's corner in the segment's own frame: (x along, y across, the
// segment's length, the half width at this x). The box holds the ribbon, the
// corners it reaches out to and `margin` more for the pixel the edge is
// spread over.
fn fx_ribbon_box(corner: vec2f, len: f32, hw_a: f32, hw_b: f32, k_a: f32, k_b: f32, limit: f32, margin: f32) -> vec4f;

// The pixel, in that same frame: (the distance to the ribbon's edge, the
// distance to its center line less the half width, whether this segment owns
// the pixel at all).
//
// The bisector plane is the one edge here that is NOT antialiased, on purpose:
// it runs down the middle of the ribbon, where the segment on either side of
// it covers exactly the pixels this one does not, and fading both to a half
// there and taking the larger under `max` leaves a gray line down every
// corner. It carries a hair of slack, far under a pixel and far over the
// rounding, because two segments read the same plane off their own
// interpolated coordinates and where the two roundings disagree in the wrong
// direction NEITHER takes the pixel: a five hundred point strand came out
// peppered with one-pixel holes without it.
//
// The plane runs under EITHER join. Under Round it looks unnecessary, since
// two capsules laid over each other already meet in a circle, and it is not:
// where the ribbon is wider than the gap between two points, a join's disc
// reaches out past the strand's own end and a flat cap has a bulge beyond it.
fn fx_ribbon_pixel(q: vec2f, len: f32, hw: f32, k_a: f32, k_b: f32, rounded: bool, limit: f32) -> vec3f;
```
