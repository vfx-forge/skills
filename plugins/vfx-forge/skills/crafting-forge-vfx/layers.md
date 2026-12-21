# Particle layers

The particle layer kit and the range for every role, in `effect_set` values: the one place for a particle layer's numbers. Textures are described by shape; pick the closest from the user's library.

The kit's Sizes are for a medium ground impact about 100 studs across at its widest (Size is a radius). Scale every Size, Speed and Acceleration of a layer together by the ratio of your effect's biggest layer to the kit's: about 0.25x for a wind-up, 0.7x for a mid-air hit, 2.5x for an ultimate. Unless a layer says so: `Enabled` false with `EmitCount` (a burst), `LightInfluence` 0, `LockedToPart` false, Transparency 0 for its whole life.

## How the kit is built

- **One kit, reused:** recolored per theme and scaled per hit. A good layer you make is a preset for the next effect.
- **Light and dark copies on one host.** A key shape that must keep its hue against a bright sky (a crack, ring, mist, impact shape, arc) can come twice: a bright copy (light tint, LightEmission 0.5 to 1) and a dark or inked copy (deep shade, LightEmission 0 or below) at 1.1 to 1.33 times its Size, so it rims the bright shape. More often the darks come from a Color that ends in the deep shade.
- **A dense layer is two or three sibling emitters** on one host, splitting its EmitCount and differing in at least two of: a seed variant of the sheet (or, on unlit art, the texture turned 90 or 180 degrees), a shade one step off, Size, Lifetime. One emitter plays its OneShot sheet in lockstep.
- **Two speeds of life.** In a burst the hit layers (flash, impact shapes, rings, streaks, sparks) are gone within about 0.5 s. The soft layers that carry the form, and the residue (glow, shockwave layers, wind, fire, smoke, dust, mist, embers), live 0.3 to 1.5 s. Loops live as long as they need.
- **Hot layers fade out.** A flash that must stay crisp can instead hold Transparency 0 and collapse by size. Rings grow (easeOut) and turn mostly transparent within their first quarter.
- **Stagger outward.** Secondary bursts land farther out and later (EmitDelay 0.25, 0.5, 0.75 s), each smaller and slower. The wind-up is quiet: a faint ring and a little dust.

## Ranges by role

Start a layer the kit lacks inside its role's range. Size is a share of the effect's scale (its biggest particle layer's peak Size), Speed that scale a second, Lifetime seconds. Specks and dots are spark, embers fire, cracks and debris dust, an aura or haze mist.

| Role | Lifetime | Peak Size | Motion | Light | Notes |
|---|---|---|---|---|---|
| flash | core 0.012 to 0.15; a flat flash under the hit to 0.6, faded by half life | 0.3 to 0.9 | still | LightEmission 1, Brightness 15 to 25 | 1 to 3 a burst, ZOffset 3 |
| glow | 0.3 to 2 | 0.05 to 0.9 | still | LightEmission 0 to 1, Brightness 2.5 to 10 | held faint, Transparency 0.65 to 0.9 |
| ring | 0.05 to 0.2; a wide soft pulse to 1.1 | 0.4 to 1, growing | flat | Brightness 1 to 10 | Transparency 0.65 or more by a quarter of its life; static texture |
| shockwave | 0.2 to 0.7 | 0.5 to 1, growing | flat | Brightness 1 to 10 | very faint; static texture |
| slash | 0.13 to 0.5 | 0.4 to 0.8 | flat, RotSpeed 230 to 3000 of one sign | LightEmission 0 to 1 | `recipes/slashes.md` |
| streak | 0.03 to 0.4 | 0.04 to 0.17 | VelocityParallel, Speed up to 6, Drag up to 25 | Brightness 1 to 15 | Rotation 90 or -90, ZOffset 5 |
| spark | 0.04 to 0.5 | 0.04 to 0.3, dying to a fifth or less | Speed 0.8 to 4.4, Drag 3.5 to 27 | Brightness 5 to 15; LightEmission 1 when hot | Size envelope; ZOffset 0.35 to 5 |
| star | 0.12 to 0.43 | 0.25 to 0.9 | still | Brightness 3 to 25 | held at Transparency 0, shrunk out |
| fire | 0.3 to 0.85 | 0.15 to 0.5 | Speed up to 1, Drag 3 to 6 | LightEmission -1.25 to 0, Brightness 7 to 25 | eroding 4x4 or 8x8 sheet, Transparency near 0 |
| smoke | 0.4 to 1.2 | 0.15 to 0.4 | Speed 0.8 to 3, Drag 4.5 to 10 | Brightness 0.3 to 10 | about 0.6 transparent at half life; low saturation |
| dust | 0.3 to 1.4 | 0.15 to 0.7 | Drag up to 8, falling | Brightness 1 to 15 | 4x4 sheet, about 0.5 transparent at half life |
| mist | 0.35 to 0.9 | 0.1 to 0.4 | Speed up to 1, Drag 3 to 5 | LightEmission about -0.5, Brightness 1 to 20 | saturated; 8x8 sheet |
| wind | 0.25 to 0.65 | 0.15 to 0.6 | Speed up to 3.3, Drag 7 to 13 | LightEmission -2.5 to 0, Brightness 1 to 25 | 4x4 sheet |
| arcs | 0.04 to 0.3 | 0.14 to 0.4, held | flicker by Rate | LightEmission -2 to 0, Brightness 3 to 25 | some in front of the body, some behind |

Brightness runs with LightEmission: about 3 to 4 at LightEmission 0 or above on a soft layer, 13 to 100 on inked layers (LightEmission -1 to -5), 10 to 25 on hot layers; 1 to 2 reads dim on a lit layer. A bolt is `forge_lightning` (`primitives.md`).

## Ground

| Layer | Rule |
|---|---|
| Flat ring, crack, glow | VelocityPerpendicular, EmissionDirection Top, Speed 0.01 to 0.05, host 0.05 to 0.6 above the ground, ZOffset 0 or above |
| Camera-facing particle | `effect_lint`'s `ground_cut`, or make it flat |
| Upright sheet (VelocityParallel) | Host at least its Size above the ground |
| Dust | EmissionDirection Left, SpreadAngle (15 to 20, 180), never downward; Acceleration down with Drag 6 to 8 |
| Debris, craters | `shockwave_debris` and `shockwave_ring` raycast the ground themselves |
| Beams | Both attachments above the ground, unless the beam rises out of it |
| No ground under it | A mid-air hit, or past the floor's edge: no ground layers; say so |

`ground-check.luau` checks what `effect_lint` does not: flat layers outside the height window, buried hosts, upright sheets cut by the ground, layers emitting down into it, and beam attachments under it.

## The kit

### Flash and glow

**Core flash.** A soft round glow, 2 or 3 copies at different heights and sizes. FacingCamera, Speed 0.01 to 0.3, `EmitCount` 1, Size [[0,48],[0.5,35],[0.75,19],[1,3]], Lifetime 0.012 to 0.07 (or a fade over the same life), LightEmission 1, Brightness 25, ZOffset 3, light tint. Still a white blob at 0.05 s: shorten it toward 0.012 or shrink it.

**Bloom.** The same glow growing out behind the flash: Size [[0,1.4],[0.25,9],[0.5,15],[1,21]], Transparency [[0,0],[0.25,0.14],[0.5,0.5],[1,1]], Lifetime 0.11 to 0.14, LightEmission 1, Brightness 25, ZOffset 3. To keep the hue over a bright sky, light tint into deep at LightEmission 0.6, Brightness 3.

**Streak flash.** A big flash that collapses sideways into a line: Size [[0,81],[0.25,40],[0.5,27],[1,0]], Squash [[0,0],[0.5,-0.9],[1,-3]], Lifetime 0.19, LightEmission 1, Brightness 15, ZOffset 2.2, mid tone.

**Spinning ring burst.** A soft ring texture spun so fast it reads as a burst: FacingCamera, EmissionDirection Front, Drag 74, RotSpeed -13000, Rotation -360 to 360, Size [[0,1.4],[0.25,4.5],[0.5,6.7],[1,8.3]], Transparency [[0,0],[0.5,0.29],[0.75,0.64],[1,1]], Lifetime 0.034 to 0.068, LightEmission 0, Brightness 25, ZOffset 4, white; plus an inked copy at LightEmission -2.5, Brightness 1, Transparency from 0.7.

### Shape and contrast

**Inked impact shape.** A radial burst of soft spikes around a dark center, collapsing: FacingCamera (or flat), Size [[0,32],[0.25,19],[0.5,9],[1,2]], Lifetime 0.04 to 0.11, LightEmission -3 to -5, Brightness 15 to 25, ZOffset 2, mid tone.

**Dark impact shape.** The same in the near-black shade behind it: Size [[0,36],[0.25,23],[0.5,14],[1,7]], Transparency [[0,1],[0.1,0.87],[0.5,0.93],[1,1]], Lifetime 0.1 to 0.38, LightEmission 0, Brightness 12, ZOffset 0.

**Dark backing glow.** Huge, faint, dark soft glows that give the hit depth, two copies, Drag 4 to 5, Lifetime 0.38 to 0.5, LightEmission 0, Brightness 10:
- Size [[0,48],[0.5,32],[1,15]], Transparency [[0,0.8],[0.5,0.86],[1,1]], deep shade (`#21345f`), ZOffset -0.01;
- Size [[0,24],[0.5,16],[1,7.5]], Transparency [[0,0.65],[0.5,0.75],[1,1]], near-black (`#090d18`), ZOffset 0.
A flat copy of each on the ground adds the same under the hit.

### Ground layers

All flat as in the Ground table.

**Ring stack.** One ring texture three times, a bright ring with an inked rim: Speed 0.01 to 0.03, SpreadAngle (10, 10), Rotation -360 to 360, Size [[0,0],[0.1,3.6],[0.25,16],[0.5,27],[1,31]], Transparency [[0,0],[0.1,0.13],[0.25,0.85],[1,1]], Lifetime 0.04 to 0.17. Copies: LightEmission -1 at Brightness 100; -2.5 at 0; 0.5 at 1.2.

**Pulse ring.** A wide soft ring that snaps out and fades early: Size `{ "curve": "easeOut", "from": 0, "to": 52 }`, Transparency [[0,0],[0.1,0.19],[0.25,0.9],[1,1]], Lifetime 0.56 to 1.1, LightEmission 0.5, Brightness 1, white.

**Implosion ring.** Shrinks to the center while the others grow: SpreadAngle (40, 40), `EmitCount` 3, Size [[0,37],[0.25,22],[0.5,11],[1,3]], Lifetime 0.04 to 0.1, LightEmission 0 to -5, Brightness 10 to 15.

**Wind rings.** Faint spinning swirls: Speed 2 to 8, Drag 7 to 8, RotSpeed -330 to 330, `EmitCount` 4, Size [[0,14],[0.5,36],[1,43]], Transparency [[0,0.6],[0.5,0.72],[0.75,0.86],[1,1]], Lifetime 0.14 to 0.47, LightEmission 1, Brightness 0.4, white.

**Shockwave layers.** Several different shock and swirl textures, very faint, drifting and turning: Speed 0.05 to 18, RotSpeed 5 to 350, Size up to 45 to 90 (easeOut), Transparency [[0,1],[0.1,0.91],[0.5,0.93],[1,1]], Lifetime 0.1 to 1, LightEmission 0, Brightness 1 to 5. One may be inked: LightEmission -4, Brightness 50, Transparency about 0.96.

**Crack pair.** Size 40 held, Lifetime 0.4, `EmitCount` 2, Rotation -360 to 360, a crack sheet OneShot; light copy LightEmission 0.5, Brightness 10, mid tone; dark copy LightEmission 0, Brightness 4, deep shade.

### Motion

These are a heavy hit's; on a light hit or for drifting specks, Speed up to about 30 with Drag about 4.

**Speed lines.** Shot through the hit from 7 to 10 studs under it: VelocityParallel, EmissionDirection Top, Rotation 90 or -90, Speed 400 to 1500, Drag 49 to 65, Lifetime 0.09, Size [[0,0],[0.25,7],[0.5,4.8],[1,0]], Squash [[0,-0.5],[0.25,0.4],[0.5,1.3],[1,3]], LightEmission 0, Brightness 25 (and a copy at 2), ZOffset 2.

**Spark streaks.** VelocityParallel, SpreadAngle (720, 720), Speed 200 to 560, Drag 17, `EmitCount` 5, Rotation -90, Size [[0,0],[0.1,2.6],[0.5,3.2],[1,0.9]], Squash [[0,1.7],[0.5,1.3],[1,0.9]], Lifetime 0.11 to 0.13, LightEmission 0, Brightness 10, ZOffset 5, a streak sheet OneShot.

**Spark dots.** A small hard dot about an eighth of a mostly black frame (a full-frame soft glow at these sizes reads as bubbles): FacingCamera, SpreadAngle (360, 360), Speed 80 to 360, Drag 14 to 27, `EmitCount` 15, Size [[0,0],[0.1,1.6],[0.25,1.2],[0.5,3.8],[0.75,2.5],[1,0]] with an envelope of about 2.4, Lifetime 0.04 to 0.5, LightEmission 1, Brightness 10, ZOffset 0.35, in the mid tone, not the light tint. A shard copy: the same motion with a spinning shard sheet, LightEmission 0, deep tone.

### Arcs

A lightning flipbook flickering in place: FacingCamera (flat for ground arcs), Shape Disc, Rotation -360 to 360, the sheet's layout OneShot, Size held (2 to 30), Lifetime 0.04 to 0.3, `EmitDuration` 0.35 to 1 at Rate about 10. Two shades of the hue at LightEmission -1 to -2, Brightness 8 to 15, plus a white core arc at LightEmission 1, Brightness 12. Some draw in front of the body (ZOffset above it), some behind. Keep them camera-facing and sparse.

### Residue

**Ground dust.** Puffs thrown sideways, tinted to the floor's color (a shade darker for the second copy): FacingCamera, EmissionDirection Left, SpreadAngle (15 to 20, 180), Speed 98 to 170, Drag 6.4 to 7.6, Acceleration (0, -78, 0) for a big hit (Speed 28 to 42, Acceleration (0, -19, 0) for a small one), Size [[0,0],[0.1,5.3],[0.25,7],[0.5,9.9],[1,14]] with an envelope of about 1.8, Transparency [[0,0.5],[0.25,0.57],[0.5,0.75],[0.75,0.93],[1,1]], Lifetime 0.21 to 1.4, LightEmission 0, LightInfluence 0.1, `EmitCount` 12 and a darker copy with 3, a smoke sheet OneShot.

**Inked mist.** A dark-edged mist bursting sideways: FacingCamera, EmissionDirection Left, SpreadAngle (40, 180), Speed 160 to 400, Drag 10 to 27, `EmitCount` 1 to 5, Size [[0,0],[0.1,12],[0.25,19],[1,28]], Transparency [[0,1],[0.1,0.89],[0.25,0.01],[0.5,0.15],[0.75,0.38],[1,1]], Lifetime 0.2 to 0.9, LightEmission -2, Brightness 10, a mist sheet OneShot; under it a dark muted copy (`#351f5d`) at LightEmission -0.5, Brightness 5, ZOffset -1.

**Embers.** Bright chips thrown up that fall hard: FacingCamera, EmissionDirection Back, SpreadAngle (-360, 360), Speed 30 to 360, Drag 8 to 17, Acceleration (0, -75 to -480, 0), Size [[0,0],[0.1,4.3],[0.5,8.8],[1,13]], Transparency [[0,0],[0.25,0.29],[0.5,0.47],[0.75,0.62],[1,1]], Lifetime 0.16 to 0.65, LightEmission 1, LightInfluence 0.1, Brightness 1, ZOffset 3, `EmitCount` 16, light tint. For a rippling blast, rings of ember hosts farther out (about 46, 67 and 85 studs for an ultimate) at `EmitDelay` 0.25, 0.5 and 0.75.

### Charge and loops

**Light pillars.** 8 vertical beams around the caster, from below the ground to above the head (Attachment0 at local (5, -8, 0), Attachment1 at (5, 2.3, 0), each pair turned around the center): Width 10, TextureMode Stretch, TextureLength 0.3, TextureSpeed 1.5, FaceCamera false, Transparency [[0,1],[0.1,0.18],[0.25,0.15],[0.5,0.43],[0.75,0.72],[1,1]], LightEmission 0, Brightness 1, deep tone.

**Charge pulse.** The ring stack, inked shape and shockwave layers at a quarter size, re-emitted with `EmitDuration` 0.9, and a star flash at the end.

**Glow motes on a weapon.** `Enabled` true, Rate 2 to 10, LockedToPart, Lifetime 0.5 to 3, Size 0.3 to 0.9, RotSpeed 20 to 30, a gradient from near-white through the saturated shade to a deeper one, LightEmission 1, Brightness 1 to 1.5.
