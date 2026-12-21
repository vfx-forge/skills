# Slashes and swings

A slash is a flat spinning crescent in the swing's plane, with a dark copy, sparks along the swing and, for a heavy one, a mesh shell.

- **The swing plane is a flat layer at the height of the blade:**
  - VelocityPerpendicular, with the host Attachment turned so `EmissionDirection` Top is the plane's normal (Top itself for a horizontal swing);
  - the host sits 0 to 1 studs above the anchor, at chest height, in front of the character (the anchor's -Z is its front);
  - Speed 0.01 to 0.2.
- **Crescent:** a crescent or slash flipbook, OneShot, Rotation set so the arc faces the swing, Size `{ "curve": "easeOut", "from": 0, "to": 20 to 35 }`, Lifetime 0.15 to 0.35, Transparency [[0,0.35],[1,1]], RotSpeed about -700 to -2000 so the arc sweeps. A white core copy plus a theme-hue copy (LightEmission negative), EmitDelay 0 to 0.05 between copies.
- **The leading end:** the crescent's broad, brightest end leads the sweep. With the negative RotSpeed, set Rotation so the head points along the spin; a reversed taper reads as the slash going backwards.
- **The dark copy** needs the same fixed Rotation and RotSpeed as the bright one (no ranges), or the two drift apart into separate bands.
- **Swirl:** the same flat host with RotSpeed -700..700 to -1400..1400 and EmitCount 4, so the arc sweeps.
- **Shell:** a `forge_mesh` crescent (Neon, Orientation None), its life 0.1 to 0.2 s, appearing at near full size.
- **Then:** sparks flung along the swing (VelocityParallel, Speed 100 to 170) kept in the swing's plane with EmissionDirection Right and SpreadAngle (small, 180) (`../engine-facts.md`, Particles), and a little gray smoke. Preview from the top and the side to check the plane.
- **A flat slash vanishes edge-on:** give it a side partner (`../primitives.md`, Beams).
- **The cut is the focal point:** the brightest, sharpest layer, above the soft glow layers by ZOffset. A dark or inverted copy of the slash sliding behind it adds contrast.
- **A cross slash reads as a cross:** two crescents whose arcs cross at the hit.
- **Timing:** the slash fires with the swing, never before it (EmitDelay matches the animation). Snappy: shorten Lifetime before anything else when it drags.
- **Fire slashes** that are pale inside and orange at the rim in the same frame need baked color (SKILL.md, Textures).
