# Auras

An aura is a loop wrapped around a character. It reads as power when it has all three scales: a **dark silhouette** of flame around the body, from the feet to about 2 studs above the head; **main flames** in the palette's mid tones in front of it, with a small pale core; and **small detail**, bright specks and a quiet glow on the ground. It reads as bad as a few huge sheets, one flat color, a card flashing behind the body, muddy smoke or a line of sparks.

These are a flame aura's layers. For another kind keep the host, the three scales and the budget, and give layers 1 to 3 its own shape (arcs, ribbons, crystals, rays). Build the flame (2) first, since it is what a viewer names, then 1, 3, 4, 5 and 6. Together they are a complete aura that reads in daylight and at night; anything more stays only if the aura is better with it. Every layer is `Enabled` true, `LockedToPart` true, LightInfluence 0, and flipbooks are OneShot.

## The host

The four body layers sit on **one invisible Part** named `body`: Size (3.6, 5, 2.2), its bottom face 0.8 above the ground, over the HumanoidRootPart, Anchored, Transparency 1, no collision, query or touch. Each emitter uses **Shape Cylinder, ShapeStyle Surface, EmissionDirection Top**, so particles are born on the cylinder's wall: a hollow ring that frames the body. Box Volume buries the face in one blob; Box Surface makes a flat card of flame; an Attachment makes a straight line.

ZOffset sorts the layers: back -1, flame 0.6, core 0.8, specks 2. With one ZOffset for all, the dark back smothers the head.

## The stack

**1. Back, the dark silhouette.** Bigger, darker flames behind everything; negative LightEmission keeps the dark rich against a bright sky.
- Rate 60, Lifetime 0.6 to 1, Speed 1 to 2, Drag 2, Acceleration (0, 3, 0), Rotation -15 to 15, FacingCameraWorldUp.
- Size [[0,1.2],[0.35,3],[1,0.8]], Transparency [[0,1],[0.15,0.2],[0.7,0.45],[1,1]].
- LightEmission -1, Brightness 1, Color [[0,"#6a22c0"],[0.4,"#3d0f78"],[1,"#12031f"]].
- A stylized flame 4x4 flipbook, opened with `library_preview` first. None fits: the Flame recipe in `crafting-forge-textures`, recipes.md.

**2. Flame, the main shapes, built first.** The same flipbook in front, smaller and denser.
- Rate 90, Lifetime 0.55 to 0.9, Speed 1 to 2, Drag 2, Acceleration (0, 3, 0), Rotation -15 to 15, FacingCameraWorldUp.
- Size [[0,0.6],[0.35,1.7],[1,0.4]], Transparency [[0,1],[0.15,0.1],[0.65,0.3],[1,1]].
- LightEmission 0, Brightness 1.5, Color [[0,"#b46cff"],[0.2,"#7b2fd6"],[0.6,"#4a1290"],[1,"#1a0533"]].
- No flame grows past about 3 studs: the silhouette comes from many overlapping licks. At ZOffset 0.6 flames cross the face in about half the frames; when the face must read, move the body layers back together (back -2.9, flame -1.3, core -1.1) so the fire frames the character from behind. Flames bunched on the upper body rise too fast: lower Acceleration and Speed until the legs are covered.

**3. Core, the pale heat.** Small pale licks on the same ring.
- Rate 45, Lifetime 0.4 to 0.7, Speed 1 to 2.5, Drag 2, Acceleration (0, 3, 0).
- Size [[0,0.2],[0.3,0.7],[1,0.1]], Transparency [[0,1],[0.15,0.05],[0.6,0.3],[1,1]].
- LightEmission 0.6, Brightness 2, Color [[0,"#ffffff"],[0.1,"#e0c2ff"],[0.4,"#a35cf5"],[1,"#5c1ab0"]].
- At Size 1 and a long white stop it reads as pale cotton blobs.

**4. Specks, the small scale.** The brightest values in the aura.
- Rate 14, Lifetime 0.8 to 1.4, Speed 1 to 3, Drag 1, Acceleration (0, 2, 0), SpreadAngle (40, 40), FacingCamera.
- Size [[0,0],[0.15,0.6],[1,0]] (0.3 is invisible in daylight), Transparency [[0,0],[1,0.2]].
- LightEmission 1, Brightness 5, Color [[0,"#ffffff"],[0.5,"#f0e0ff"],[1,"#c58bff"]].
- A small four-point star sheet. Stars are drawn on black, which shows as squares at LightEmission 0: read LightEmission back after an `all` apply.

**5. Ground glow.** One flat layer that ties the aura to the floor and never competes.
- An Attachment 0.15 above the ground (local Y -2.85 under the anchor), VelocityPerpendicular, EmissionDirection Top, Speed 0.001, Rate 3, Lifetime 1.4, Rotation -180 to 180, RotSpeed -20 to 20.
- Size `{ "curve": "easeOut", "from": 2.5, "to": 6 }`, Transparency [[0,1],[0.3,0.5],[1,1]].
- LightEmission 0.5, Brightness 2, Color [[0,"#b072ff"],[1,"#6a22c0"]], a soft glowing ring (irregular splats read as a stain).

**6. Light.** A PointLight in the mid shade at the anchor, Brightness 0.5 to 1, Range 8 to 11, Shadows false; a Property Animator with a randomizer on its Brightness makes it flicker.

**Budget.** The five layers keep about 150 particles alive (Rate x average Lifetime: back 48, flame 65, core 25, specks 15, ground 4), the ceiling for a loop on one character. An optional layer (accent specks in the palette's accent at Rate 5) pays for itself by lowering another's Rate.

## Rules that keep a loop clean

- **Overlap, never flash.** A continuous layer keeps at least 4 particles alive (Rate x Lifetime), fading in over at least its first 15% of life and out over its last 40%.
- **No big static card.** A still texture larger than about 4 studs in a loop reads as a card blinking behind the character.
- **Almost no smoke:** at most one toon puff that erodes in its sheet.
- **Upright sprites obey the ground.** `effect_lint`'s `ground_cut` covers them: raise the body Part or shrink the flames' peak Size until it is clear.
- **Other colors:** keep the structure and swap the palette: back mid into near-black, flame light tint into very dark, core white into deep, specks white into tint, ground glow tint into mid. Set a layer's stops for its own Brightness, since bright orange renders yellow (`../color.md`).
- **Fire:** the flame on a shaded sheet. Realistic: Brightness 10 and `[[0,"#ff4800"],[0.4,"#c02000"],[0.7,"#8a1000"],[1,"#1a0400"]]`; drawn: one color for life, its sheet ends it (`../particles.md`, A burning body). Both over a deep red back into near-black, a white-to-pale-yellow core, orange specks and ground glow.

Judge it in daylight and once at night (`Lighting.ClockTime` 0 from code, put back after): all three scales there, the brightest thing small, nothing huge, flashing, lined up or cut by the ground, the face clear, nothing the aura would not miss.
