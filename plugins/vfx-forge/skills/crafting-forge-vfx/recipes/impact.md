# Impact

A hit, layer by layer. Build the inked shape first, then the flash, the ground, the sparks. Three kinds of picture, never swapped: the impact shape is sharp, uneven and broken; the flash has a filled bright middle; the shockwave is round and open.

Made for a very large ground impact, about 100 studs across. Decide your effect's width in studs (light melee hit 6 to 10, heavy hit 15 to 25, ground slam 30 to 50, ultimate 80 or more), then multiply every Size, Speed, Acceleration and ZOffset by width / 100. Keep specks and dots at a peak Size of 0.6 or more, and use fewer of them. Layers that share a host each take a ZOffset of their own. Bursts, Transparency 0 unless given, LightInfluence 0 to write.

A key shape against a bright sky can come twice on one host: a light copy, and a dark one (LightEmission 0 or below, 1.1 to 1.33 its Size, mostly transparent) that rims it.

| Layer | Values |
|---|---|
| Core flash (2 or 3 soft glows) | FacingCamera, Speed 0.01 to 0.3, Size [[0,48],[0.5,35],[0.75,19],[1,3]], Lifetime [0.035, 0.07], LightEmission 1, Brightness 25, ZOffset 3 |
| Bloom behind it | Size [[0,1.4],[0.25,9],[0.5,15],[1,21]], Transparency [[0,0],[0.25,0.14],[0.5,0.5],[1,1]], Lifetime [0.11, 0.14], LightEmission 1, Brightness 25 (0.6 and 3 to keep the hue on a bright sky) |
| Inked impact shape (radial spikes) | Size [[0,32],[0.25,19],[0.5,9],[1,2]], Lifetime [0.04, 0.11], LightEmission -3 to -5, Brightness 15 to 25, ZOffset 2 |
| Shockwave (a round open sheet, uneven rim) | flat on the ground (VelocityPerpendicular, Top), EmitCount 2, Speed 0.01, Rotation -180 to 180, Size [[0,10],[0.25,38],[0.6,50],[1,54]], Transparency [[0,0.1],[0.4,0.25],[1,1]], Lifetime [0.26, 0.34], LightEmission 0.2, Brightness 6, the palette's mid tone, ZOffset 1 |
| Dark backing, a smoke sheet | Size [[0,48],[0.5,32],[1,15]], Transparency [[0,0.8],[0.5,0.86],[1,1]], Drag 4, Lifetime [0.38, 0.5], LightEmission 0, Brightness 10, near black |
| Crack pair (light at LightEmission 0.5, Brightness 10; dark at 0 and 4) | flat, Size 40 held, Lifetime [0.36, 0.44], EmitCount 2, Rotation -360 to 360, a crack sheet OneShot |
| Speed lines (texture under 2:1) | host 7 to 10 studs under the hit, VelocityParallel, Top, Speed [400, 1500], Drag 49 to 65, Lifetime [0.07, 0.11], Size [[0,0],[0.25,7],[0.5,4.8],[1,0]], Squash [[0,-0.5],[0.25,0.4],[0.5,1.3],[1,3]], LightEmission 0, Brightness 25 |
| Spark streaks (texture under 2:1) | VelocityParallel, SpreadAngle (180, 180), Speed [200, 560], Drag 17, EmitCount 5, Size [[0,0],[0.1,2.6],[0.5,3.2],[1,0.9]], Squash [[0,1.7],[0.5,1.3],[1,0.9]], Lifetime [0.11, 0.13], LightEmission 0, Brightness 10, ZOffset 5 |
| Spark dots (a hard dot an eighth of its frame wide) | FacingCamera, SpreadAngle (180, 180), Speed [80, 360], Drag 14 to 27, EmitCount 15, Size [[0,0],[0.1,1.6],[0.25,1.2],[0.5,3.8],[0.75,2.5],[1,0]] with an envelope of 2.4, Lifetime [0.04, 0.5], LightEmission 1, Brightness 10, mid tone |
| Ground dust (12, and 3 in a darker shade) | Left, SpreadAngle (15, 180), Speed [98, 170], Drag 7, Acceleration (0, -78, 0), Size [[0,0],[0.1,5.3],[0.25,7],[0.5,9.9],[1,14]], Transparency [[0,0.5],[0.25,0.57],[0.5,0.75],[0.75,0.93],[1,1]], Lifetime [0.21, 1.4], LightEmission 0, LightInfluence 0.1, two shades darker or lighter than the floor (in its own color it cannot be seen), a smoke sheet OneShot |
| Arcs (a lightning sheet flickering in place) | FacingCamera, Shape Disc, Rotation -360 to 360, OneShot, Size held 2 to 30, Lifetime [0.04, 0.3], EmitDuration 0.35 to 1 at Rate 10; two shades at LightEmission -1 to -2 with Brightness 8 to 15, a white core at 1 and 12 |

These speeds are a heavy hit's. A light hit or drifting specks use Speed up to about 30 with Drag about 4, unscaled. Secondary bursts land farther out and later (`EmitDelay` 0.25, 0.5, 0.75), each smaller.
