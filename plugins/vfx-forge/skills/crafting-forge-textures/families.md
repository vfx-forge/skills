# Texture families: what each one must have

What a texture of each kind needs to read, whichever lab makes it and whichever library row is picked. Use it as a checklist for a brief and for judging a candidate.

## Every family

- **Shape first, value second, color last.** Shape says what it is, value grabs the eye, color is Studio's job (the emitter's Color, LightEmission, a gradient). Author grayscale unless the shape needs baked color (Fire, below).
- **Wide value range.** Real blacks (or real transparency) and a few real whites; a histogram bunched at mid gray reads as mush and fails as an opacity mask.
- **Mixed edges.** Hard where the form is (the leading edge, a lick's tip, a crack), soft where it dissipates. All soft is a blur; all hard is a sticker.
- **One focal point.** The brightest, sharpest contrast sits at the leading edge or the core; secondary detail is lower value and lower opacity.
- **Varied, never symmetric.** Lobe sizes, spike lengths, crack spacing and lick heights all differ. A compass rose of equal spikes, a ring of equal dashes, a cigar with a wobble: all read as procedural.
- **Alpha carries the shape, RGB stays bright.** Never a black background under an alpha blended texture (Roblox fringes it with a dark halo, bilinear filtering of transparent black); a black background is only for LightEmission 1.
- **Frame margins.** Nothing touches the cell edge; keep the shape inside about 90% of the cell, and the first and last frames of a sheet are small or empty.
- **Footprint: most of the cell is empty.** An emitter's Size and Brightness are tuned to how much of its cell the texture fills, so a texture that fills more turns the same emitter into a glowing ball or a slab. Typical footprints of realistic textures (share of a cell above alpha 0.5): dots and specs about 1%, radial rays 1%, rings and crescents 3%, streaks 4%, fire licks 5%, dust streaks 6%, cracks 7%, stars 7%, smoke 7%, soft glows 10%, rocks 29%. A dot drawn as a disc of 70% of the cell is a different texture from a 1% dot, not a softer copy. Match a reference's footprint before its shape, and say the footprint when you hand a texture to an effect.
- **Realistic fire comes in small pieces.** A realistic fireball is built from 4x4 and 8x8 sheets of a single small lick or puff per frame (about 5% of the cell), many of them overlapping on the emitter. A fire-mass texture that fills a third of its cell reads as one smooth slab, however much detail is inside it.
- **One family per effect.** Every texture in one effect shares one edge hardness, grain and style: a 128 px cell of an 8x8 sheet beside 1024 px stills, or fine noise beside flat cel shapes, reads pasted on. Vary scale and value across the shapes of one effect; uniform size and color across them is the first thing that reads cheap.
- **The pivot is the cell's center.** A particle scales and spins about it, so a sheet that rises from a surface (flame tongues, spikes, pillars, splash columns) puts its base at the center and the shape in the top half, and its host sits on the surface (prefer 2x2 or 4x4 for the lost half); a sheet meant to orbit puts a dot or short arc near the cell's edge, so the particle's RotSpeed swings it around the center.

## Fire

Fire has no alpha of its own: export it straight (never premultiplied, which drains its reds and its edges). Fire is shaped noise: an upward flow of elongated noise (stretch the noise 2:1 along the flame), masked by a tongue that narrows upward, faded by a vertical gradient, broken by thresholds so licks DETACH at the top. Bright core (white to pale yellow), a thin mid (orange), a dark or transparent edge; under LightEmission 1 the darks vanish, so put the form in the bright tones. Faster and flickerier than feels right. Plan the breaks before the detail. Two noise layers, not three. A loop shows licks rising and breaking off, never a tongue jittering in place.

For baked color, author the gray in three zones first: a dark outer mass near 0, the body near 0.5, broken white hotspots near 1 (about 70% inside the body, 30% crossing its edge). Then map value to a clamped 3 to 5 stop ramp: bright to a tinted near-white, mid to the body hue, dark to a deeper, more saturated edge hue. Do not also tint it strongly in Studio.

## Smoke and dust

A silhouette of lobes (cauliflower: a few circles merged, unequal), lit tops and shaded undersides as flat tones, dark pockets between lobes, a soft or torn outer edge. Stylized smoke is 2 to 3 flat tones with crisp lobe edges; realistic smoke is soft multi-scale warps with highlights on a separate layer so their strength is tunable. A smoke sheet rolls (lobes slide up and over) and dissolves from the edges in chunks, the last frame near empty. A smoke sheet that dies on screen erodes in its frames, so its emitter's Transparency fade is lighter than a static puff's. Its lit tops keep one light direction, so the emitter never spins it (Rotation 0 to 15, RotSpeed 0). A soft smoke picture that reads as mush gets its detail back from a high pass (stack-craft.md, Stage rules).

## Energy, plasma, magic

A sheet or ring with a hairline lit rim, holes and tears with lit edges, a translucent body, flow that advects (material moves outward and turns as it expands). Crisp rims under 1% of the frame; the body 30 to 50% alpha; alpha 1 on the rim. Tears come from thresholds, so they open as shapes. Under LightEmission 1, author bright rims over a dim body; under 0, a dark inked copy of the same shape pairs with it (the light and dark pairing in `crafting-forge-vfx`).

## Shockwave and ring

A crisp outer edge, a broken inner edge, a radial gradient fading inward, little breakup outside and heavy breakup inside. One lead ring brighter than any follower. Irregular radial guide lengths and spacing, never evenly spaced dashes. A Progress sweep: snaps out in the first quarter, then thins and tears, then fades. A rim that grows fast gets a short blur along its travel, or it strobes.

## Impact and hit

A hot center (value falloff, not flat white), sharp irregular spikes (a few dominant, many minor, lengths and angles hashed), an optional cracked ring that outruns the spikes. Over Progress the spikes lead, thin to hairlines and go while the ring expands and breaks; growth is never plain scale. An anime hit's full shape lives one or two frames.

## Sparks, specs and streaks

A tiny bright core in a mostly empty frame (a dot an eighth of the frame wide reads as a spark at any size; a full-frame glow reads as a bubble). A stretched variant for speed (the engine's Squash stretches it further). Keep them sharp: 9 or 16 frames at most, sheets only when they must tumble. Streak textures are comets: a bright sharp head at the leading end and a tail that fades and blurs behind it (about 1 px of blur on a 64 px spark); round spark dots stay round.

## Slash and crescent

A crescent with a broad head and tapered tails (the narrow end says speed and time). Streaks inside run along the sweep, brightest and sharpest at the lead edge, eroded at the trail. The full shape is the climax and lives one or two frames; stray pixels ruin the motion. A black inked copy slid behind the bright one adds contrast.

## Lightning and cracks

Bold, jagged straight segments between a few kinks, the trunk thicker than its branches: a smoothly displaced line reads as rope and a thin even line as weak. Each frame a different bolt (3 or more), the first frame already jagged; in a sheet the bolts flicker with a blank frame between them, branches fading first while the trunk holds. A 1/distance glow: a wide dim pass and a bright core pass. Branches by thresholds on a second noise, a Seed per frame so a sheet flickers. Camera facing and sparse in the effect; a flat sheet of lightning at the same value as the blob under it dissolves into it. A bolt that strikes from one point to another is the Lightning effect's mesh bolt (`crafting-forge-vfx`); a sheet is for crackle, arcs on a surface and flickers.

## Beam and trail

Beam textures loop VERTICALLY (seamless top to bottom, whole noise periods per frame height): set the tab's `tiling` to Vertical so every card that can wrap draws without a seam. Trail textures tile along their length or stay a static shape. Highest value at the edges for a ribbon look; soft ends by a multiplied gradient, not by the texture edge. Streaks run along the length, never across.

## Glow and flare

A small sharp core and a long soft tail, about 20% core and 80% falloff, the glow filling about 70% of the card, falling off close to inverse square rather than linearly or as a plain blur, and reaching 0 before the margin. A little shape or noise in the tail; never a perfect disc.

## Orb, shield, bubble

A rim-lit disc on a camera-facing particle: a mostly clear center, a bright rim just inside the silhouette, a soft falloff from the rim to 0 outside it. A hard silhouette or a filled ball reads as a sticker. Never a Highlight fill (it paints over layers in front) or a Glass shell (it hides particles behind or inside it) for the rim.

## Rocks and debris

A chip is a faceted silhouette with hard edges, a lit face and a darker face, never a soft blob. A debris sheet is a variety sheet: 4 to 8 different chips, one random cell per particle, each chip a different size and outline. In the texture half, cut chips with `cell-edges` and give each its own value with `pieces`, then `depth-shade` Curvature for the facets (stack-craft.md). Debris that must tumble in 3D, catch the light and land is a mesh, not a sheet: mesh-craft.md, Debris from one rock.

## Flipbooks, in Roblox

- A ParticleEmitter sheet is 2x2, 4x4 or 8x8 on a square texture served at 1024, so frames are 512, 256 or 128 px. Build and export at 2048 (the original is kept) and let the crop carry the detail. Leave gutters between cells; mip filtering may want more. A particle wider on screen than its served cell is upscaled and goes soft: use a coarser grid before blaming the texture. Crisp emissive edges show it first; soft smoke tolerates 8x8.
- FlipbookMode OneShot plays the sheet across the lifetime (the usual choice): cells / Lifetime per second whatever FlipbookFramerate says, so hand a sheet over with the clip length it was made for (frames / fps) and keep the layer's Lifetime near it. Loop and PingPong take FlipbookFramerate (its documented cap of 30 is not enforced). FlipbookStartRandom desyncs particles; FlipbookMode Random turns a sheet into random static sprites, one cell held per particle.
- **Retime inside the sheet.** OneShot steps cells evenly over each particle's life, and no emitter row changes which frame shows when: an ease lives in the frames. Give the sheet's motion tweens a curve (`easeOut` for a burst that snaps then settles, points for a slow start), so the frames bunch where the motion is slow (stack-craft.md, Ease the motion inside the sheet).
- 4x4 is the stylized norm (16 frames over the particle's life); 8x8 buys smoothness at a quarter of the pixels per frame. A sheet replays identically on every particle: vary Size, Speed, Rotation and Lifetime, and never spam the same flipbook across layers. A hero sheet that many particles of one burst play is exported in 2 to 4 seed variants (the same stack, only the Seed changed), one per sibling emitter. A variety sheet holds 4 to 8 distinct shapes, one random cell per particle (`FlipbookMode` Random holds one cell for each particle's life).
- FlipbookBlendFrames crossfades neighbor cells by the fractional phase: on soft, slow sheets (smoke, mist, a low-framerate loop) it smooths few frames. On a crisp cel or line sheet it draws two silhouettes at once, a ghost outline around the shape: keep it off there. Aim for about 20 to 30 cells a second on soft realistic sheets, 12 to 24 on crisp drawn ones.
- Studio's Frames type (one image per frame) feeds the plugin's frame flipbook rows, played by swapping textures; Sprite feeds a ParticleEmitter grid.
- Mesh and frame flipbooks in Roblox are one texture per frame, each a load: keep them to 16 frames (a 4x4's worth), under 40 at the outside, make only the generic ones a whole game reuses, and expect the first play to flicker unless the images are preloaded.
