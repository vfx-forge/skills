# Examples

Four small nodes, one per entry point, each written for a Roblox VFX texture. Each compiles as written. Copy the shape, not the numbers.

## Beam core: a `value` generator that loops vertically

A beam texture scrolls along its length, so it must be seamless top to bottom. Noise along y uses a whole number of cells per frame height and passes that period to the noise, and Phase moves one whole frame height per 100%, so the loop closes.

```wgsl
// @node(id: "beam-core", name: "Beam Core", description: "A bright core with streaky noise along it. Loops vertically.")
// @preview(input: "transparent")

// @number("Width", unit: "%", min: 1, max: 100, header: "Shape")
const width: f32 = 35.0;

// @number("Softness", unit: "%", min: 0, max: 100, header: "Shape")
const softness: f32 = 60.0;

// @number("Streaks", min: 1, max: 16, step: 1, hardMin: 1, hardMax: 64, header: "Noise")
const streaks: f32 = 4.0;

// @number("Breakup", unit: "%", min: 0, max: 100, header: "Noise")
const breakup: f32 = 50.0;

// @number("Phase", unit: "%", min: -100, max: 100, hardMin: -1000, hardMax: 1000, period: 100, header: "Motion")
const phase: f32 = 0.0;

// @seed("Seed", header: "Motion")
const seed: u32 = 1u;

fn value(p: vec2f) -> f32 {
	// Across the beam: distance from the center line, in uv so the width
	// follows the texture, not the frame's aspect.
	let half = pct(width) * 0.5;
	let d = abs(p.x - 0.5) - half;
	let core = fx_soft(d, softness, half);
	// Along the beam: `cells` whole cells per frame height, wrapped with the
	// same period, so the top row meets the bottom row.
	let cells = max(round(streaks), 1.0);
	let q = vec2f(p.x * 6.0, (p.y + pct(phase)) * cells);
	let n = fx_fbm2(q, vec2f(0.0, cells), 4, 0.5, 0u, seed);
	return core * mix(1.0, n * 1.6, pct(breakup));
}
```

## Trail fade: an `effect` that fades the image above toward one end

Trails and beams usually fade out at their ends. Effects return premultiplied color, so scaling the whole `vec4f` fades it correctly.

```wgsl
// @node(id: "trail-fade", name: "Trail Fade", description: "Fades the image above toward its ends.")
// @preview(input: "shape")

// @choice("Direction", "Down", "Up", "Both")
const direction: u32 = 0u;

// @number("Start", unit: "%", min: 0, max: 100)
const start: f32 = 40.0;

// @curve("Falloff")
const falloff = curve_ease;

fn effect(p: vec2f) -> vec4f {
	let t = select(p.y, 1.0 - p.y, direction == 1u);
	let along = select(t, 1.0 - abs(p.y * 2.0 - 1.0), direction == 2u);
	// 1 before Start, then down to 0 at the far end, shaped by Falloff.
	let span = max(1.0 - pct(start), 1e-4);
	let k = clamp((along - pct(start)) / span, 0.0, 1.0);
	return above(p) * curve(falloff, 1.0 - k);
}
```

## Sway: a `map` UV node with a looping Phase

A UV node moves where the nodes below it sample. Returning `p` unchanged is the identity; add an offset to it.

```wgsl
// @node(id: "sway", name: "Sway", description: "Bends the image sideways in a wave along its length.")
// @preview(input: "checker")

// @number("Amount", unit: "%", min: 0, max: 25, hardMin: 0, hardMax: 100)
const amount: f32 = 5.0;

// @number("Waves", min: 1, max: 8, step: 1, hardMin: 1, hardMax: 32)
const waves: f32 = 2.0;

// @number("Phase", unit: "%", min: -100, max: 100, hardMin: -1000, hardMax: 1000, period: 100)
const phase: f32 = 0.0;

fn map(uv: vec2f, p: vec2f) -> vec2f {
	// Whole waves per frame height keep it seamless vertically.
	let w = max(round(waves), 1.0);
	let offset = sin((p.y * w + pct(phase)) * fx_tau) * pct(amount);
	return p + vec2f(offset, 0.0);
}
```

## Spark: a `color` generator from a gradient

A color generator returns premultiplied linear RGBA. Gradients come back straight-alpha, so premultiply on the way out.

```wgsl
// @node(id: "spark", name: "Spark", description: "A four-pointed spark colored by a gradient.")
// @preview(input: "transparent")

// @number("Size", unit: "%", min: 5, max: 100)
const size: f32 = 60.0;

// @number("Thinness", unit: "%", min: 0, max: 100)
const thinness: f32 = 70.0;

// @number("Rotation", unit: "°", min: -180, max: 180, hardMin: -3600, hardMax: 3600, period: 360)
const rotation: f32 = 0.0;

// @gradient("Ramp")
const ramp = gradient_fire;

fn color(p: vec2f) -> vec4f {
	let q = fx_to_frame(p) * fx_rot(rotation);
	let r = length(q) / max(pct(size) * 0.5, 1e-4);
	// Two crossed streaks: thin along one axis, long along the other.
	let k = mix(2.0, 40.0, pct(thinness));
	let rays = max(exp(-abs(q.x) * k * 4.0), exp(-abs(q.y) * k * 4.0));
	let glow = clamp((1.0 - r) * (rays + 0.25 * exp(-r * 4.0)), 0.0, 1.0);
	return fx_premul(gradient(ramp, glow)) * glow;
}
```

Notes that apply to all four:
- Every knob is used. A knob that does nothing is a bug.
- `select(a, b, cond)` returns `b` when `cond` is true.
- Stepped knobs (`step: 1`) still arrive as `f32` here; round them yourself.
