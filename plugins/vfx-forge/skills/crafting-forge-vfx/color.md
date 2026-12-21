# Color

## 0. What you set is not what renders

Pick the palette as the colors you want on screen, then work out the inputs; never type the on-screen color into Color. The numbers below are opaque particles at LightInfluence 0 on a sand backdrop, read back from `effect_preview`.

- **Color x Brightness runs through a tone curve that flattens highlights.** Gray input renders as 64 -> 60, 128 -> 135, 192 -> 190, 255 -> 221, 255 x1.5 -> 236, x2 -> 243, x2.5 -> 252, x3 -> 255.
- **Brightness turns orange yellow, then white:** `#ff8a2a` renders `#dc901f` at Brightness 1, `#f3bf32` at 2, lemon `#fff16d` at 3, cream at 10; a blue climbs toward cyan and white. Fire typed as orange at Brightness 3 or more reads yellow.
- **LightEmission washes a hue to cream over a light background:** that orange renders `#f1cc73` at LightEmission 0.5 and `#fef7d8` at 1; even 0.25 turns peach to cream. Colored bodies stay at LightEmission 0; 0.5 to 1 belongs to white-hot cores, small sparks and the bright copy of a light and dark pair, and below 0 to inked layers.
- **So the input is redder and darker than the target.** For a bright orange at hue 20 to 28, type a hue about 10 degrees redder with less green, at Brightness 2 to 2.5. Inputs at Brightness 2.5, LightEmission 0:

  | on screen | input |
  |---|---|
  | `#fefefa` white core | `#ffffdb` |
  | `#fdf5a4` pale yellow | `#ffcf5a` |
  | `#fcda88` gold | `#ff8650` |
  | `#fbb880` peach, the fire's body | `#fc6944` |
  | `#fba85e` orange | `#fc5c32` |
  | `#f27d43` red-orange edge | `#e84a28` |
  | `#965030` burnt edge | `#5e321f` |
  | `#615751` dark ink | `#3c3633` |

  A fire gradient at Brightness 2.5: `[[0,"#ffffdb"],[0.08,"#ffcf5a"],[0.2,"#ff8650"],[0.45,"#fc6944"],[0.7,"#fc5c32"],[1,"#e84a28"]]`. Brightness applies to the whole gradient, so solve every stop at the emitter's one Brightness.
- **Matching a reference's colors:** read its rendered palette (crop frames, cluster the pixels the effect changed, note each cluster's share), set swatches, read them back, and correct the inputs until each lands within a few hue degrees. Judge on a backdrop like the reference's ground. Where its peak is blown out (`white_pct` high), read shape and color from the frames around it, or a copy with the near-white band stretched (`ffmpeg -i in.png -vf colorlevels=rimin=0.75:gimin=0.75:bimin=0.75 out.png`).
- **A Color ramp is over time, not space.** A shape white-yellow inside and orange at its edge in the same frame needs a two-tone texture, baked color (SKILL.md, Textures), or a small hot emitter (white to gold) over a body emitter (gold to orange).
- **Check the value shares, not only the hues.** Hues can match while the effect reads wrong: a bright tier (white, pale yellow, gold) at a few percent of the pixels against a reference's 35 to 45%. The fix: more hot particles, a lighter dark copy, ramps shifted one stop lighter so the body tone holds most of the life, and a gold stop held only briefly (gold at 15% of a large shape's life turns it lemon).
- **Translucent pale layers over a colored ground read as mud.** Tint every translucent layer with the palette's warm inputs, never cream.
- **Bloom and ColorCorrection change the inputs** (Bloom at Threshold 1.2 lifts bright swatches toward white): calibrate with the place's own and say which the effect was tuned under.

## 0b. Neon parts

Neon maps each channel through a curve (`engine-facts.md`, Color): a part typed in a mid tone renders as its light tint, pushed toward its strongest channel (`#9b45e8` renders near `242, 60, 255`). Type c = sqrt(target / 3.4) per channel: that purple is about `#6c4884`. A deep Neon color renders dark and flat; a black Neon ball is the dark core. A Neon shell's glowing edge is a second shell slightly larger at Transparency 0.5 to 0.75 in a lighter shade; an explosion sphere is a lighter inner shell inside a darker, more saturated outer one at 1.25 to 1.5 times its radius.

## 1. Build a palette first

Write it down before touching an emitter:
- **Core hue** and **3 to 4 shades of it:** a near-white tint, a mid tone, a deep shade and a near-black. Blue: `#ffffff #dbe4ff #a9b9ff #6d82ff #2f3a9e #141a4a #080a1c`. One hue across every value reads well alone; the darks make it read. Every effect uses at least 3 values.
- **An accent, optional,** for when it still feels bland: a complementary or neighboring hue on a few small elements (purple: hot pink or cyan; orange fire: a little blue at the base). Calm it into the scene: pale values dying into a shade that leans to the core hue (against blue, cream-gold `#fff6e8`, `#f0d19e`, `#f0a466` into dusky violet `#5d4a6a`). Saturated orange beside blue reads as rust. Never red, never neon.
- **Shares:** one hue family covers 60 to 90% of the pixels, an accent about 10% or less, at most three families, never two saturated ones at near-equal shares. A reference's own shares win.
- **Saturation by focus:** the core near white, the peak saturation in the body or fringe around it, support layers (ground rings, shockwaves, dust, secondary sparks, mist) a clear step lower, never down to cream. Rings, shockwaves and slashes sit near white, dust and smoke low, fire, sparks and mist saturated.
- **White** for the hottest points only. Keep values off the extremes: `#9b45e8`, not `#8000ff`.

## 2. Value hierarchy

The eye goes to the brightest values first: the brightest is the focal point only (an aura's core, an impact's hit point, a slash's leading edge) plus small specks; mid values carry the main shapes; the darkest are the supporting and outer layers and the shading behind. Dark next to bright makes the bright pop, and rich darks only work when the focal point pushes close to white. Bright everywhere reads as a mess; mid everywhere reads as flat.

## 3. Gradients over each particle's life

- Main layers get a ColorSequence of 4 or 5 stops that darkens as the particle dies, starting in the hue at the layer's own value: `[[0,"#a35cf5"],[0.35,"#7b2fd6"],[0.7,"#4a1290"],[1,"#1e0538"]]`. A white start hooks the eye, so it belongs to hot cores and flames: `[[0,"#f3e6ff"],[0.15,"#c58bff"],[0.45,"#8a35e0"],[0.8,"#4a1290"],[1,"#1e0538"]]`.
- Keep one hue down the ramp. Yellow, gold and orange darken through orange and red toward crimson, never by value alone (olive, mustard, brown). When an effect still reads flat, let its darks drift cooler and stay saturated (about S 0.9 on dark keys against 0.2 on lit ones).
- Between two distant hues, add a bridging key or end one before the next starts. A cel look steps: hold each tone and switch at two keys a hair apart (0.5 and 0.501).
- Smoke and dust are never flat gray: tint them a little toward the palette, the ground or the fire's complement, desaturated. Fire smoke holds its start color to about a quarter of its life, then goes mid gray, then near black.

## 4. Lighting

- **Judge in the game's lighting,** never on a dark baseplate that makes everything vibrant. In the dark, lower Brightness rather than raising it.
- **Count the post effects** under Lighting and the Camera: two BloomEffects or ColorCorrectionEffects stack. Look once with Bloom off (from code, put back after) and every hot layer at LightEmission 0 in the preview's one-off `values`: the hierarchy, the hues and each texture's real shape must still read.
- **A bright burst lights the floor under it:** a PointLight in its color flashed by a Property Animator, or one flat faint glow under the hit, wider than the flash, brightest in the first frames.

## 5. Check

Read the peak pair's and a late pair's `numbers` beside the reference's (brightness_p50 and p90, saturation_p50, black_pct, white_pct), and look:
- the brightest region is the focal point;
- at least three value tiers, real darks around 0.1 to 0.3 and highlights near 1;
- each layer differs in value from the one behind it, and the effect from the ground and sky;
- from 0.05 s on, clipped white (`white_pct`, every channel above 245) sits only on the focal core: where additive layers merge into a white blob, cut the overlap before lowering Brightness;
- no support layer is more saturated than the body, and nothing looks like a maxed-out pure color.
