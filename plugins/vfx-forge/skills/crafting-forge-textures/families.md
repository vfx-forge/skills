# What each kind of texture must have

A checklist for a brief and for judging a candidate, from the library or your own. Read the one heading you need; `SKILL.md`, What makes it read, holds for all of them.

**Footprint.** An emitter's Size and Brightness are tuned to how much of its cell the texture fills, so a fuller one turns the same emitter into a slab. Shares of a cell above half alpha in realistic textures: dots and rays 1%, rings and crescents 3%, streaks 4%, fire licks 5%, cracks, stars and smoke 7%, soft glows 10%, rocks 29%. Match a reference's footprint before its shape.

**Pivot.** A particle scales and turns about its cell's center. A shape that rises from a surface puts its base at the center and fills the top half; one that orbits sits near the cell's edge.

## Fire

Noise stretched along the flame, under a tongue that narrows upward, broken so licks detach at the top. A bright core, a thin mid, an edge that is clear (LightEmission 1) or dark (0). Faster than feels right. A realistic fireball is many small sheets of one lick each, about 5% of the cell; one mass that fills a third reads as a slab. Drawn fire thrown from a body is the other kind: a thick puff with no up or down that opens in holes and breaks into scraps, 4x4. If color must be baked, author three gray zones first (dark outer mass, body near 0.5, broken white hotspots), then a 3 to 5 stop ramp: tinted near-white, body hue, a deeper and more saturated edge.

## Smoke and dust

Unequal merged lobes. Stylized: 2 or 3 flat tones, crisp lobe edges, lit tops, dark undersides, chunks tearing off. Realistic: soft warps at several scales with a crumbling edge. It rolls and ends near empty. A lit top keeps one light direction, so the emitter never spins it.

## Energy, plasma, magic

A hairline lit rim under 1% of the frame, holes and tears with lit edges, a translucent body at 30 to 50% alpha, material flowing outward. For LightEmission 1 bright rims over a dim body; for 0, a dark inked copy pairs with it.

## Vortex, disk, portal

Bands that wind toward the center, tighter and brighter inside, with gaps of clear space between them; a hollow middle if a body sits there. Unequal arms, never a pinwheel. One texture turning whole reads as a plate, so make two or three with different winding and texture scale to turn at their own speeds. For a mesh or beam disk the texture is a band that tiles along the turn and fades to 0 at its inner and outer borders.

## Shockwave and ring

A crisp outer edge, a broken inner edge, a fade inward. Uneven radial breaks, never equal dashes. As a sheet it snaps out in the first quarter, then thins and tears.

## Hit burst

A hot center, a few dominant spikes and many minor ones, angles and lengths uneven. The spikes lead, thin to hairlines and go while the ring outruns them. The full shape lives one or two frames.

## Sparks and streaks

A tiny bright core in a mostly empty frame: a dot an eighth of the frame wide reads as a spark at any size, a full-frame glow as a bubble. A streak is a comet, a sharp bright head and a fading tail. A still is enough unless it tumbles.

## Slash and crescent

A broad head and tapered tails, streaks along the sweep, sharpest at the lead edge and eroded at the trail. For a water slash the trail breaks into foam cells and droplets instead of streaks. The full shape lives one or two frames.

## Water

A dark, saturated body, a bright broken foam line along the leading edge (`cell-edges` or `threshold` over a noise), a few hard highlights and loose droplets with a bright rim. Alpha blended, not additive: added light makes it read as energy. It falls and stretches, it never fades in place.

## Lightning and cracks

Straight segments between a few kinks, the trunk thicker than its branches; a smooth wobble reads as rope. A wide dim pass under a bright core. A sheet draws another bolt each frame, with a blank frame between flickers. A bolt between two points is a `forge_lightning` effect; a sheet is for crackle on a surface.

## Beam and trail

Set the tab's `tiling` to Vertical, so it is seamless top to bottom. Streaks run along the length. The profile across is a bright core or bright borders with soft ends inside the frame.

## Glow and flare

About 20% core and 80% falloff, close to inverse square, reaching 0 before the margin, with a little shape in the tail.

## Orb, shield, bubble

A mostly clear center, a bright rim just inside the silhouette, a soft falloff outside. A filled disc reads as a sticker.

## Rocks and debris

A faceted outline, a lit face and a darker face. A variety sheet holds 4 to 16 different chips, one held by each particle. What tumbles, catches light and lands is a mesh (`mesh-craft.md`).

## Sheets

- 2x2, 4x4 or 8x8 on a square texture served at 1024, so a cell is 512, 256 or 128 px. Export at 2048. A particle wider on screen than its cell goes soft: use a coarser grid.
- 4x4 is the stylized norm. 8x8 is for soft slow sheets. 12 to 24 cells a second for crisp drawn art, 20 to 30 for soft.
- OneShot plays the sheet over the particle's life, so hand it over with its clip length and keep Lifetime near it.
- `FlipbookBlendFrames` helps few soft frames and ghosts a crisp sheet.
- Siblings that play one sheet get 2 to 4 seed variants of it.
- A flipbook on a mesh or a frame row is one texture a frame, each a load: up to 16 frames, 40 at the outside.
