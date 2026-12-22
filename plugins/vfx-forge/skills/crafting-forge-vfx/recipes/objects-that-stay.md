# Objects that stay

An orb, a portal, a shield, a tornado: anything on screen long enough to be walked around. It holds a steady form whose surface keeps moving. This is the order of your element list. If the first three do not read, no later layer saves it.

1. **Body:** what sits at the center. Cards on one center or on a ball's surface (`../particles.md`, A body of cards), with an opaque Part or mesh inside when other parts have to pass behind it.
2. **Plane or shell:** the large shape that crosses or wraps the body.
3. **Rim:** light at the body's edge, the brightest part.
4. **Matter:** pieces moving around or into it.
5. **Air:** glow and haze, last and faintest.

| Object | Body | Plane or shell | Rim | Matter | How it usually fails |
|---|---|---|---|---|---|
| Energy orb | a ball drawn as a picture (`../particles.md`), or dressed in cards | a torn shell slightly larger, turning on a tilted axis | a soft glow around it | arcs off the surface, motes falling in | one glow standing still |
| Portal that floats | swirl sheets on one center, facing the camera | dark swirls over bright ones | a torn bright edge | specks crossing it, some against the turn | a pinwheel with no depth |
| Portal in a frame | a frame with depth | swirl discs set back inside it on both faces of a dark plate, the inner ones faster, and a cone of torn light leaning out of each face | the frame's inner edge | wisps pulled in at the edge | a bare frame from the side |
| Shield | none: the inside stays clear | a Ball Part in ForceField material (its edge lights up, its middle stays clear), or a dome mesh with a rim-lit texture | where it meets the ground | a ripple at each hit | a filled bubble that hides the player |
| Tornado | nested funnel meshes, the inner faster | a dust skirt on the ground | lit streaks up one side | debris climbing | one shape in one color |

## One center

- Every layer shares the center; sizes are multiples of the body's radius R. Layers scattered a few studs off it look right from the front only, and lopsided from above.
- ZOffset is the layer list (`../SKILL.md`): no two layers equal.
- **Around an opaque body** depth does the work: a flat disk through a ball needs no ZOffset, its near half draws in front and its far half is hidden.
- A camera-facing card centered on an opaque ball is a rim from every side at ZOffset 0 to 0.3 R. It fades near the surface (opacity is the gap in studs over its Size), so a glow that has to cover the ball needs a ZOffset of about R plus its Size. Flat cards and beams do not fade.
- A Highlight on the body paints its fill over everything in front of it: leave it off.

## Holding a shape

- Keep the surface alive: streams with overlapping lives (`EmitDuration` with a Rate), several copies at different turns, or a Part, mesh or beam with movement on it. A single long-lived card that stands still is only for a faint glow.
- An ability's object opens fast with a small overshoot, holds, and closes faster than it opened. One that stays in the map is a loop: `Enabled` true and plain Parts.
- Matter turns faster nearer the center, at three radii or more: one texture turning whole reads as a plate.
- A flat disk is not drawn at all exactly edge-on. Give each ring an upright twin of the same radius, 0.2 to 0.5 R tall, or build the disk as two shallow cones that meet at the rim. One dish sits off the center, and puffs read as loose smoke.

## Look around it

`effect_preview` at the hold, pitch 5 to 10, yaw 0, 90, 180 and 270 at a player's distance, then from above, at least once under the place's own sky with no `Stage`. A round outline that never changes is fine. A fail:

- parts that belong together sit apart, or hang below or beside each other: they have different centers;
- a layer that was in front is behind from another side: equal ZOffsets, or a difference smaller than the distance between them;
- a layer covers something that stands in front of it: its ZOffset is larger than the distance between them;
- a part that carries the shape thins to a line: it has no edge-on partner;
- a dark layer reads as smoke or dirt on the sky;
- you could not name the object from that view alone.
