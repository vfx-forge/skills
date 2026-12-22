# Moving parts: carriers, trails, layered beams

## First question

Before any layer, write one line for each identity element: **"<element> moves from ... to ..., carried by ..."**, or "stands still, its surface moves by ...". A slash, a thrust, an orbit, a projectile, water winding round a ball: the shape is what something leaves behind as it moves.

| Moves and leaves | Built as |
| --- | --- |
| Water, energy, a blade, a ribbon | trails on the carrier draw the shape |
| Fire, smoke, dust, sparks | emitters on the carrier drop it: LockedToPart off, a steady Rate (`particles.md`, A burning body). A trail beside them is a few thin streaks |
| Nothing: a hovering blade, a shield, a disk, a still ribbon | no carrier. Its life is scroll and Warp (`particles.md`, A sheet that flows; Layered beams below) |

- **A band that switches on all at once stands still,** also when it is a beam called "trail". Step 4 of the build loop has the two calls that show it.
- **More than about 30 pieces that together draw one outline are a shape cut into strips,** beams included. They show as steps from near. Use a trail for a path, a sheet for a surface.
- **Look at the carrier with its trails alone** before any burst: the motion has to read.

## Budget

Count motions, not pieces: up to 3 different motions in one detail, and pieces on the same arc are one motion. 2 to 4 trails a carrier. One burst where it sets off and one where it lands, 3 to 6 layers each.

## Which carrier

| Motion | Carrier |
| --- | --- |
| Along a curve | `forge_mesh`, Motion Path, Transparency 1 |
| Round a center | a Model with `SpinTurn` and `SpinDuration` |
| Winding up round something | the path piece inside the spinning Model |
| Forward while turning (drill, thrust) | one `forge_mesh`: Motion Path plus `RotSpeed` |
| One part from A to B | a Part with an `animator` on `Position` (`Size` works too). Everything inside rides along |

Traps, all silent:

- `forge_mesh`, bezier, lightning and sound emit `EmitCount` pieces at **every** step of a window: EmitCount 1 with Rate and EmitDuration. With 0 nothing plays (0 with a Rate is for particles only); lint says so from plugin 3.7.1.
- A path is drawn along -Z, and that points along `EmissionDirection`. Top makes it rise, Front go forward.
- In an effect file write `Trail` and `Beam` as class nodes with `props`: before plugin 3.7.1 an effect node refuses Attachment0 and Attachment1. Write the spin as `"class": "Model"` with attributes: before 3.7.1 `model_spin` brings a gray part that shows.
- An animator puts the part back in one step when it ends. Close the lane with a delay as long as the trail's Lifetime.

## Trail on a carrier

Two attachments across the direction of travel. Their gap is the widest the trail gets.

- **Lifetime** 0.2 to 0.4 s. It is the length: speed times Lifetime.
- **WidthScale** gives the outline: a crescent is widest in the middle and 0 at both ends, a ribbon opens in its first fifth and thins to about a quarter. Full width at the start is fine behind something that hides it, or for a picture that fades by itself; on a bare trail it is a cut edge.
- **Ends:** Transparency reaches 1 at the tail. The carrier lives on for the trail's Lifetime: `DestroyDelay`, or `ResetDelay` on a spin.
- **Start:** hold a path piece still for its first 0.04 to 0.06 s (`Progress` 0 to 0). From emit module 3.6.2 the runtime does it; an older one in a game loses the first frame.
- **On a spin** the trail's `EmitDuration` is no longer than the turn, or it draws a straight line home.
- **Corners:** a trail has one corner a frame. At 60 frames a second and 3 studs from the center, 600 degrees a second is round, at 900 the corners show from near, from 1200 it is a polygon. Farther out or at 30 frames it shows sooner. For a denser coil add a second pair of ribbons on the other side, not speed.

### Three copies on the same attachments

The picture decides more than the numbers. White on transparent burns to flat white, thin lines alone look like string.

| Copy | Picture | LightEmission | Brightness |
| --- | --- | --- | --- |
| Base | soft gray, fills the width | 0 | 2 |
| Body | gray with folds or veins | 0 | 3.5 |
| Light | thin white veins, nothing between them | 1 | 8 to 14 |

A **dark copy** where shapes run into each other: near black of the same hue, strands with gaps, half the width, Lifetime a little longer.

### Worked example: a swing

One spin, one arm, three trails. 14 studs wide, over in 0.6 s. Paths start at the file's root, here a Folder named `Fx`: put your root's name there.

```json
{ "name": "Swing", "class": "Model",
  "attributes": { "SpinTurn": { "Vector3": [0, -190, 0] }, "SpinDuration": 0.3, "SpinSpeedDuration": 0, "ResetDelay": 0.35 },
  "children": [
    { "name": "Arm", "class": "Part", "props": { "Size": [0.2, 0.2, 0.2], "Transparency": 1, "Anchored": true, "CanCollide": false },
      "children": [
        { "name": "In", "class": "Attachment", "props": { "CFrame": { "position": [3, 0, 0] } } },
        { "name": "Out", "class": "Attachment", "props": { "CFrame": { "position": [7, 0, 0] } } },
        { "name": "Body", "class": "Trail", "attributes": { "EmitDuration": 0.3 },
          "props": { "Attachment0": "Fx.Swing.Arm.In", "Attachment1": "Fx.Swing.Arm.Out", "Texture": "gray with folds", "TextureMode": "Stretch",
            "Color": [[0, "#18c9b4"], [0.4, "#0d7f8f"], [1, "#062a3f"]], "Brightness": 3, "LightEmission": 0, "LightInfluence": 0, "Lifetime": 0.24, "FaceCamera": false,
            "WidthScale": [[0, 0.15], [0.2, 1], [1, 0.25]], "Transparency": [[0, 0.1], [0.45, 0.3], [1, 1]], "MinLength": 0 } } ] } ] }
```

Base: the same, soft gray, Brightness 1.5. Light: thin veins on the outer stud only, Brightness 6, LightEmission 1, Lifetime 0.17. A heavier swing gets a second arm a few hundredths later and 1 stud wider, then the matter it throws. Keep it at 0.2 s or more: a game that drops frames cuts a shorter arc.

### Worked example: ribbons climbing round something

```json
{ "name": "Coil", "class": "Model",
  "attributes": { "SpinTurn": { "Vector3": [0, 1620, 0] }, "SpinDuration": 3.6, "SpinSpeedDuration": 0 },
  "children": [
    { "name": "Hub", "class": "Part", "props": { "Size": [0.2, 0.2, 0.2], "Transparency": 1, "Anchored": true, "CanCollide": false },
      "children": [
        { "name": "Side", "class": "Attachment", "props": { "CFrame": { "position": [5, 0, 0] } },
          "children": [
            { "name": "Riser", "effect": "forge_mesh",
              "values": { "Motion": "Path", "EmissionDirection": "Top", "Orientation": "None", "LockedToPart": true,
                "Path": [ { "position": [0, 0, 0] }, { "position": [0, 0, -11] } ],
                "Lifetime": 0.9, "Progress": [[0, 0], [0.05, 0], [1, 1]],
                "EmitCount": 1, "Rate": 3, "EmitDuration": 2, "DestroyDelay": 0.5, "Transparency": 1, "Size": 1 },
              "children": [ "attachments A and B at x -0.7 and 0.7, and the swing's trails between them with FaceCamera true, Lifetime 0.5, Enabled false, no EmitDuration" ] } ] } ] } ] }
```

The path rises, the Model turns it: a spiral. `Side` sets the radius, turn speed times the trail's Lifetime how far each ribbon winds: under half a turn it is a stack of dashes. Two or three in the air, all on one kind of path. A second path or speed beside it is a tangle. **Coil behind something that flies:** one `forge_mesh`, `EmissionDirection` Front, `RotSpeed` up to 600, attachment pairs on both sides. Only turning is a ring on the spot, only travelling is two flat bands.

## Layered beams

A ribbon is 3 or 4 beams from one attachment to the same end, straight (CurveSize 0), FaceCamera on. The wave is in the picture and its scroll.

- **Each another picture and another job:** the widest soft and slow, one of crossing strands, one of thin lines, narrower and faster, and a short dense one at the root, about half as long. The narrower, the brighter: 2 to 3 for the wide ones, twice that for the lines, three times at the root.
- **No two in step:** TextureSpeeds within a factor of two of each other, TextureLengths that are no whole multiples.
- Width0 near 0. Transparency 1 at both ends, about half at the middle, nearly gone by 0.85.
- **By day** beams with LightEmission 1 turn white: the wide ones stay at 0. A picture with a black background draws its black at 0: take one with a clear background.
