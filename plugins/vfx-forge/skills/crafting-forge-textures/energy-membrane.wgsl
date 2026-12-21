// @node(id: "energy-membrane", name: "Energy Membrane", description: "An expanding sheet of energy that tears into petals with a lit hairline rim. Drive Progress over the particle's life.")
// @preview(input: "transparent", sweep: "Progress", from: 0, to: 100, frames: 16)

// @number("Progress", unit: "%", min: 0, max: 100, header: "Motion")
const progress: f32 = 40.0;

// @number("Burst", min: 1, max: 4, hardMin: 0.5, hardMax: 8, header: "Motion")
const burst: f32 = 2.2;

// @number("Flow", unit: "%", min: 0, max: 200, hardMin: 0, hardMax: 500, header: "Motion")
const flow: f32 = 80.0;

// @number("Size", unit: "%", min: 20, max: 100, header: "Shape")
const size: f32 = 90.0;

// @number("Ripple", unit: "%", min: 0, max: 100, header: "Shape")
const ripple: f32 = 60.0;

// @number("Tears", unit: "%", min: 0, max: 100, header: "Shape")
const tears: f32 = 60.0;

// @number("Hollow", unit: "%", min: 0, max: 100, header: "Shape")
const hollow: f32 = 85.0;

// @number("RimWidth", unit: "%", min: 0.2, max: 4, hardMin: 0.05, hardMax: 10, header: "Look")
const rim_width: f32 = 0.8;

// @number("Body", unit: "%", min: 0, max: 100, header: "Look")
const body: f32 = 35.0;

// @number("Glow", unit: "%", min: 0, max: 100, header: "Look")
const glow: f32 = 40.0;

// @color("BodyColor", header: "Look")
const body_color: vec3f = vec3f(0.55, 0.5, 0.9);

// @color("RimColor", header: "Look")
const rim_color: vec3f = vec3f(0.9, 0.92, 1.0);

// @seed("Seed", header: "Look")
const seed: u32 = 3u;

// one smooth octave: the shapes come from thresholds and the field, not from octaves
fn smooth_noise(q: vec2f, s: u32) -> f32 {
	return fx_fbm2(q, vec2f(0.0), 1, 0.4, 0u, s);
}

fn color(p: vec2f) -> vec4f {
	let t = pct(progress);
	let grow = 1.0 - pow(1.0 - t, burst);
	let radius = max(pct(size) * 0.5 * mix(0.12, 1.0, grow), 1e-4);
	let q = fx_to_frame(p);
	let r = length(q);
	let u = r / radius;
	let a = atan2(q.y, q.x);
	let motion = t * (0.6 + pct(flow) * 1.5);

	// noise read along a position that FLOWS outward and turns with the wave,
	// so the material evolves while it expands instead of breathing in place
	let turn = a + 0.15 * sin(a * 3.0 + u * 4.0 - motion * 3.0) * pct(ripple);
	let dirn = vec2f(cos(turn), sin(turn));
	let track = r * 7.0 + motion;
	let field_uv = dirn * (1.0 + track * 0.1) + vec2f(track * 0.8, -track * 0.3);
	let broad = smooth_noise(field_uv, seed + 11u);
	let fine = smooth_noise(field_uv * 2.3 + vec2f(motion * 0.5, -motion), seed + 7u);

	// ONE signed field, in units of the radius, positive inside: the outer edge
	// rippled by noise, the hollow eating outward, and holes cut by a threshold
	let outer_r = 1.0 + (broad - 0.5) * 0.3 * pct(ripple);
	let outer = outer_r - u;
	// the hollow never reaches the outer edge: the band keeps a width, and only
	// the holes below are allowed to cut it
	let hollow_r = min(mix(-0.1, pct(hollow), smoothstep(0.1, 0.9, t)) + (fine - 0.5) * 0.25, outer_r - 0.1);
	let inner = u - hollow_r;
	// holes: a threshold on smooth noise that rises with progress, so they open
	// as clean rounded shapes; the sample point rides the flow so they drift with it
	let sheet = smooth_noise(q * 4.5 + dirn * sin(r * 10.0 - motion * 2.0) * 0.2 + vec2f(motion * 0.6, -motion * 0.35), seed + 3u);
	let hole_level = mix(0.28, 0.5, smoothstep(0.2, 0.8, t)) * pct(tears);
	let holes = (sheet - hole_level) * 1.2;
	let f = min(min(outer, inner), holes);

	// to pixel space: coverage and a hairline rim that stays thin at any size
	let dist = f * radius;
	let cover = fx_aa(-dist);
	let rim = max(pct(rim_width) * mix(0.5, 0.15, t), 2e-4);
	let heat = 0.35 + 0.65 * smoothstep(0.3, 0.7, fine);
	let edge = exp(-abs(dist) / rim) * heat;
	let halo = exp(-abs(dist) / (rim * 5.0)) * pct(glow) * heat * 0.4;
	let fill = cover * pct(body) * mix(0.5, 1.0, broad) * (1.0 - smoothstep(0.5, 1.0, t) * 0.6);

	// edge OVER fill, halo behind both: the rim is the rim color at full
	// strength and the body never grays it
	let ea = clamp(edge, 0.0, 1.0);
	let alpha = ea + fill * (1.0 - ea);
	let rgb = rim_color * ea + body_color * fill * (1.0 - ea);
	let fade = smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.9, 1.0, t));
	let halo_rgb = mix(body_color, rim_color, 0.5) * halo * (1.0 - alpha);
	return vec4f((rgb + halo_rgb) * fade, (alpha + halo * (1.0 - alpha)) * fade);
}
