# Slashes and swings

A swing that leaves a band behind it is an arm with trails: build the worked example of `../moving-parts.md` first and judge it alone. A short cut may be one picture instead: a flat spinning crescent in the swing's plane. Both take a dark copy, the matter they throw and, for a heavy one, a mesh shell.

- **The swing plane is a flat layer at the height of the blade:**
  - VelocityPerpendicular, with the host Attachment turned so `EmissionDirection` Top is the plane's normal (Top itself for a horizontal swing);
  - the host sits 0 to 1 studs above the anchor, at chest height, in front of the character (the anchor's -Z is its front);
  - Speed 0.01 to 0.2.
- **Crescent:** a crescent or slash flipbook, OneShot, Rotation set so the arc faces the swing, Size `{ "curve": "easeOut", "from": 0, "to": 7 }` for a sword swing (a radius: 14 studs across), up to 20 to 35 only for an ultimate, Lifetime 0.15 to 0.35, Transparency [[0,0.35],[1,1]], RotSpeed about -700 to -2000 so the arc sweeps. A white core copy plus a theme-hue copy (LightEmission negative), EmitDelay 0 to 0.05 between copies.
- **The leading end:** the crescent's broad, brightest end leads the sweep. With the negative RotSpeed, set Rotation so the head points along the spin; a reversed taper reads as the slash going backwards.
- **The dark copy** needs the same fixed Rotation and RotSpeed as the bright one (no ranges), or the two drift apart into separate bands.
- **Shell:** a `forge_mesh` crescent (Orientation None; Neon for energy, a textured mesh for water or stone), its life 0.1 to 0.2 s, appearing at near full size. No crescent in the library: the Lab's Slash Crescent recipe (`crafting-forge-textures`, mesh-craft.md).
- **Then the matter it throws,** along the swing and in its plane (VelocityParallel, Speed 100 to 170 with Drag about 12 at an ultimate's size, a third of that Speed for a sword, EmissionDirection Right, SpreadAngle (small, 180)): sparks for steel and energy, droplets and foam that fall for water, chips for stone, embers for fire. Preview from the top and the side to check the plane.
- **A flat slash vanishes edge-on:** the shell is its side partner, or see `../beams.md`, The edge-on partner.
- **Timing:** the slash fires with the swing, never before it (EmitDelay matches the animation). Snappy: shorten Lifetime before anything else when it drags.
