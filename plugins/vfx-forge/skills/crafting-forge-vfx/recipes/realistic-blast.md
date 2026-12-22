# Realistic fire, smoke and explosions

Only for a realistic look or a reference that has one. Read the reference's density first.

**Sparse:** soft, wispy, desaturated mist textures that dissolve in their own frames, never hard-edged puffs; specks in three sizes; one focus a phase (flash, a fireball wider than tall with ragged edges, then a translucent smoke column about its size). Main layers hold 6 to 16 particles, about 18 emitters in all.

**Dense:** a busy, grainy fireball full of sparks. Frames alone hide how it is built:

- **Density:** up to about 150 emitters and 2,400 particles a hit, most layers faint and invisible alone, nearly all emitted at time 0 with the timing in their curves. Reach it one element at a time.
- **Fire is many small licks, not one mass:** about ten layers of 4x4 or 8x8 lick or puff flipbooks, 15 to 45 particles each, Size 50 to 100 for a 100-stud blast, Speed 190 to 560 with Drag 2 to 9. Each runs orange to near black over its life at LightEmission -0.5 to -2.6, so the top goes dark by itself and hands off into smoke. A separate dark layer over the fire reads as a dome.
- **Saturated color against a bright sky:** LightEmission -0.3 to -10 with Brightness 3 to 155, about 30 for most, on licks, dots and debris.
- **Sparks that reach the frame edge are fast:** two to four dot layers of 150 to 200 particles, Speed 500 to 1,600 with Drag 5 to 20.
- **The floor is dozens of faint flat layers** (rings, crescents, cracks, dust) at 100 to 280 studs, life 0.25 to 1 s, LightEmission 0.3 to 1 at Brightness 0.1 to 1.5, rarely more opaque than Transparency 0.4.
- **The smoke tail is many faint, long, lit particles:** 8x8 smoke sheets, 25 to 35 particles a layer, lives of 4 to 20 s, Transparency never below about 0.92, LightInfluence 1 so the sky lights them.
- **Textures are plain and their footprint sets the numbers:** grayscale, mostly 512 px or less, filling little of their cells (dots 1%, rings 3%, licks 5%, smoke 7%, glows 10%). Fuller textures on the same numbers read as white balls and a slab: scale Size by the ratio of the footprints' widths and lower Brightness.
