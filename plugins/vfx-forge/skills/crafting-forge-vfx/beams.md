# Beams and trails

A band, stream, ring, disk or light shaft with flow. A ribbon of layered beams, or a trail on a carrier: read `moving-parts.md` first. A flat disk or crescent whose surface flows is not a ring of beams: `particles.md`, A sheet that flows. In an effect file write a beam or trail as a `"class": "Beam"` or `"Trail"` node: that names its attachments in every plugin version (vfx-forge skill, reference/effects/files.md).

## Start values

Width 3 to 30, LightEmission 0 and Brightness 1 to 3 for a colored band, LightEmission 1 and Brightness 3 to 10 for a thin hot one inside it, TextureMode Stretch, TextureSpeed 1 (texture repeats a second from Attachment0 to Attachment1, the way the energy travels; about 0.1 for ambience), Segments 10, FaceCamera false, Transparency fading toward both ends. CurveSize0 and CurveSize1 bend it (10 and -2 bends one way, then back). Both attachments sit above the ground, unless the beam rises out of it.

- **Never one scrolling texture alone:** 2 or 3 beams on the same Attachments with different textures, the inner one fastest, speeds within 0.7x to 2x of each other, TextureLength ratios that are not whole numbers. A colored beam over a larger black one (0.05 of ZOffset between them) gets an inked edge.
- **A beam's ZOffset moves it toward the camera for real:** it grows and shifts on screen, unlike a particle's. Tenths are enough.
- **A beam sorts as one layer,** by the midpoint of its Attachments.
- **Growth:** Width, CurveSize, Transparency and TextureSpeed take modifiers over the beam's `EffectDuration`, so it grows, bends and thins without a script. End a beam attack by shrinking its Width to 0, never right as the explosion lands.

## Ring and disk

N beams around a circle of radius r, each from one attachment to the next in the direction of travel, every attachment's X axis along the ring, its Y axis pointing out from the center for a flat ring, or along the ring's axis for an upright one (a wall):

CurveSize0 = CurveSize1 = 4/3 x r x tan(90 / N degrees), so 0.552 r for four quarter arcs (about 10 Segments each) and 1.33 r for two halves (20 or more).

- Recompute CurveSize, which is in studs, when the ring's size changes. `TextureOffset` lines the textures up into one band.
- Check from pitch 70 which way the band lies: turned wrong, the ring stands up like a fence.
- A card through the middle of a ring draws under the near arcs and over the far ones, with a hard seam where they join. Build that layer from beams too.

## The edge-on partner

A FaceCamera false beam is a line from its edge, and so is any flat ring, disk or slash. When it carries the shape, give it a partner that reads from the side: a second beam turned 90 degrees about its axis, for a ring an upright ring of the same radius, a camera-facing glow on the same footprint, or a mesh band. A light shaft is two crossed beams and a glow at its base. Ground rings stay flat.

## Trails

How to dress one and what carries it: `moving-parts.md`.

- TextureMode Wrap with TextureLength in studs keeps a pattern steady while the trail grows; Stretch lays the picture once over the whole trail: right for a short swing.
- Two close Transparency keypoints leave a hard edge.
- A preview draws a trail: judge length and fade in stills. Its window and flipbook rows: vfx-forge skill, reference/effects/trail.md.
