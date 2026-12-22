# Particle layers

Light, haze, sparks, smoke, flat ground art, and bodies built of cards. Values are as `effect_set` and an effect file take them. They are starting points: the texture decides whether a layer is good. Find the role, take its row, scale it, recolor it (`color.md`).

## A new emitter

- `effect_add` or an `"effect": "particle"` node makes one that is off, with `EmitCount` 1 and the engine's defaults: Rate 20, Lifetime [5, 10], Speed 5, Size 1, Brightness 1, LightInfluence 1. Write every value the layer needs, LightInfluence 0 included (0.1 on dust and smoke).
- **Burst:** `EmitCount`. **Timed stream:** `EmitDuration` with a Rate and `EmitCount` 0 (particles only: a `forge_mesh`, bezier, lightning or sound then plays nothing, `moving-parts.md`). **Loop:** `Enabled` true. `EmitDelay` delays any.
- One made from code or as a `"class": "ParticleEmitter"` node starts Enabled with no `EmitCount`: it plays in previews and never on a game's emit. Make it an effect node.
- `LockedToPart` false, unless the layer draws a shape that rides a moving body or weapon; its wake stays unlocked at VelocityInheritance 0.1 to 0.3.
- Host: a Part shaped like the area, an Attachment for one point (Shape and ShapeStyle need a Part), a Sphere Part for specks converging or bursting in depth. For something that comes off a character or object, one invisible Part over each limb or piece, ShapeStyle Surface, with `animator`s fading the body in the same window.
- `library_apply` renames an emitter still called `ParticleEmitter` to the asset's name; use the path in `renamed`, or name it first.

## How the engine draws it

- **Size is a radius:** Size 4 draws 8 studs across.
- **Drag is a half-life.** A burst travels about 1.44 x Speed / Drag studs, and a falling layer never passes |Acceleration| / (0.69 x Drag) studs a second. `workspace.Gravity` does nothing to particles.
- **Read every frame:** Size, Transparency, Color, Squash, Brightness, LightEmission, Orientation, Acceleration, Drag. **Fixed at birth:** Lifetime, Speed, Rotation, RotSpeed. Recoloring between two emits recolors what is alive, so give each color its own emitter.
- **SpreadAngle:** X fans across the host's XY plane, Y across its XZ plane. To keep sparks flat (host Up is the normal): EmissionDirection Right, SpreadAngle (small, 180).
- **Orientation:** FacingCamera for soft volumes and sparks; VelocityPerpendicular for flat rings, cracks and slashes; VelocityParallel for streaks and upright sheets; FacingCameraWorldUp for ground fire and smoke. The velocity ones draw nothing at Speed 0: use 0.001.
- **VelocityParallel lays the image's vertical axis across the flight.** A streak drawn vertically needs Rotation 90 or -90, one drawn horizontally 0. `streak_across` checks only vertical ones.
- **Squash** above 0 lengthens. On a texture already twice as long as wide it fires `squash_long`: leave it at 0 there.
- **OneShot** plays the sheet once over each particle's life, whatever `FlipbookFramerate` says; to last longer, add emissions, not Lifetime. **Loop** plays at the framerate; without `FlipbookStartRandom` a burst plays in lockstep. **Random** gives each particle one cell and holds it. **BlendFrames** smooths a slow soft sheet and draws a ghost outline on a crisp one.
- **ZOffset** is studs toward the camera (`SKILL.md`).
- **An emitter sorts as one layer,** by its Attachment's position or its Part's center, never by where its particles are.
- **A FacingCamera particle fades** where it is closer to an opaque surface than its Size. A flat one does not.

## A body of cards

- **Sheets on one center,** several alive at once at different turns and speeds, dark ones over bright ones: the darks make the depth.
- **Shaped sheets draw the outline.** Three or more kinds of torn sheet, of different sizes, reach over it, so it changes every moment. A soft dot is light, not body: behind it, Transparency 0.6 or more, but for a flash's first 0.1 s. An opaque one as large as the body, or a single closed ring around it, makes everything a smooth ball. Only a clean disc in the reference or the idea wants that.
- **A dark layer has a shape too:** the same kind of smoke, wisp or crack sheet in near black at Brightness 0 to 1, behind the bright one, a little larger or a little later. A black soft dot reads as a hole or a stain, unless the reference shows one.
- **A ball drawn as a picture:** one FacingCamera sprite, Transparency 0, two alive (Lifetime 0.6, Rate 3), and over it an animated sheet of a ball (`sphere`, `orb`, `type: "flipbook"`) on its own ZOffset. Its surface moves and it looks the same from every side. A Neon Part with a decal or scrolling pictures looks like plastic; use a Part only as the solid core that other parts pass behind. **Dressed in cards:** an invisible ball Part as host, Shape Sphere, ShapeStyle Surface, Speed 0.001, many small torn sheets.

## A burning body

Drawn fire round a ball, a hand, a comet. R is the body's radius.

- **Large pieces:** Size from 0.2 R to about 0.85 R, with an envelope of a quarter. Under a third of R the body stays bald.
- **Thrown out fast, stopped fast:** Speed 3 to 6 R a second, SpreadAngle [180, 180], Drag 4 to 6, Lifetime about half a second, Rotation -180 to 180. Slow upright tongues make a candle.
- **One hot color to the end:** `#ff5a10` to `#e03808`, Brightness 6, LightEmission 0.2, Transparency 0. The sheet ends the piece; a ramp to dark red makes scraps.
- 2 or 3 emitters, each with another sheet of thick puffs that break into holes (`puff`, `fire burst`, `flame burst`), Rate about 35, one in front of the body. LockedToPart on for the coat, off for the one it leaves behind as its tail. One wide faint glow behind.

## A sheet that flows: Warp (beta, as of December 2026)

A flat shape that should look like water, energy or cloth (a crescent, a disk, a pool, a shield) is **2 or 3 whole sheets with Warp**, never strips. Warp bends the picture by a second one that scrolls. A fourth sheet has to show something the first three do not. A pool, 14 studs wide:

```json
{ "name": "Mid", "class": "Attachment", "children": [ { "name": "Sheet", "effect": "particle", "values": {
  "Texture": "a thick soft ring", "Orientation": "VelocityPerpendicular", "EmissionDirection": "Top", "Speed": 0.001, "SpreadAngle": [0, 0], "LockedToPart": true, "RotSpeed": [14, 14],
  "Lifetime": [3, 3], "Rate": 1.4, "Size": [[0, 7], [1, 7]], "Transparency": [[0, 1], [0.35, 0.1], [0.65, 0.1], [1, 1]],
  "Color": [[0, "#0fa86a"], [1, "#0fa86a"]], "Brightness": 1.6, "LightEmission": 0, "LightInfluence": 0,
  "WarpEnabled": true, "WarpContent": "a gray noise", "BaseWarpStrength": [[0, 0.35], [1, 0.35]], "WarpSize": [[0, 0.8], [1, 0.8]], "WarpScrollSpeedY": [[0, 0.25], [1, 0.25]] } } ] }
```

- **Host an Attachment:** a Part spawns the sheets anywhere inside it. Three or four overlap, so none is seen to come or go.
- **The other two:** under it the same in near black, a little larger, more strength; over it a thin torn picture at LightEmission 1 and little strength.
- **The sheet's picture is empty at all four edges,** or its square shows by day.
- **The noise is an opaque gray picture that tiles:** `library_search` for `noise`, `caustic` or `streak texture`, `traits: ["opaque"]`, once as it is and once with `for: "beam_or_trail"`. Warp reads its color, so white on transparent only pushes the sheet aside.
- **BaseWarpStrength:** start at 0.3 and raise it until the edge tears; far above 1 it is crumbs.
- **Lines inside the sheet** are 2 or 3 flat beams in its plane, as wide as the shape, scrolling slowly, with pictures that fade at their sides. Turn both attachments' Y axis along the plane's width.
- Warp and Detail numbers are sequences. Detail (a second picture moving inside the first) adds little and comes last.
- **Refused, naming the beta:** "ParticleEmitter Detail & Warp Effects" is off in this Studio. Build without them, and tell the user to turn it on under File > Beta Features and restart. While it is a beta, a published game shows the effect without them: say so.

## Ranges by role

Size is a share of the effect's scale, its biggest layer's peak Size; Speed is that scale a second.

| Role | Lifetime | Peak Size | Motion | Light | Notes |
|---|---|---|---|---|---|
| flash | core 0.035 to 0.15 (two frames at 60 fps, one at 30; 0.07 shows on both); flat one under the hit to 0.6 | 0.3 to 0.9 | still | LightEmission 1, Brightness 15 to 25 | 1 to 3 a burst |
| glow | 0.3 to 2 | 0.05 to 0.9 | still | LightEmission 0 to 1, Brightness 2.5 to 10 | Transparency 0.65 to 0.9 |
| ring | 0.05 to 0.2; a soft pulse to 1.1 | 0.4 to 1, growing | flat | Brightness 1 to 10 | static texture; 0.65 transparent by a quarter of its life |
| shockwave | 0.2 to 0.7 | 0.5 to 1, growing | flat | Brightness 1 to 10 | static, very faint |
| slash | 0.13 to 0.5 | 0.4 to 0.8 | flat, RotSpeed 230 to 3000 of one sign | LightEmission 0 to 1 | `recipes/slashes.md` |
| streak | 0.03 to 0.4 | 0.04 to 0.17 | VelocityParallel, Speed to 6, Drag to 25 | Brightness 1 to 15 | fixed Rotation |
| spark | 0.04 to 0.5 | 0.04 to 0.3, dying to a fifth or less | Speed 0.8 to 4.4, Drag 3.5 to 27 | LightEmission 1 when hot, Brightness 5 to 15 | Size envelope; high Speed with high Drag |
| star | 0.12 to 0.43 | 0.25 to 0.9 | still | Brightness 3 to 25 | opaque, dies by shrinking |
| fire, embers | 0.3 to 0.85 | 0.15 to 0.5; round a body: A burning body | Speed to 1, Drag 3 to 6 | LightEmission -1.25 to 0.35, Brightness 5 to 25 | eroding 4x4 or 8x8 sheet |
| smoke | 0.4 to 1.2 | 0.15 to 0.4 | Speed 0.8 to 3, Drag 4.5 to 10 | Brightness 0.3 to 10 | low saturation, 0.6 transparent at half life |
| dust, debris chips | 0.3 to 1.4 | 0.15 to 0.7 | Drag to 8, falling | Brightness 1 to 15 | 4x4 sheet |
| mist, haze | 0.35 to 0.9 | 0.1 to 0.4 | Speed to 1, Drag 3 to 5 | LightEmission about -0.5, Brightness 1 to 20 | saturated; 8x8 sheet |
| wind | 0.25 to 0.65 | 0.15 to 0.6 | Speed to 3.3, Drag 7 to 13 | LightEmission -2.5 to 0, Brightness 1 to 25 | 4x4 sheet |
| arcs | 0.04 to 0.3 | 0.14 to 0.4, held | flicker by Rate | LightEmission -2 to 0, Brightness 3 to 25 | sparse, some in front of the body, some behind |

- Fire, mist, dust and smoke that die on screen past about 0.3 s need a OneShot sheet that erodes to a near-empty last frame; under a Transparency ramp a still image fades as one card.
- A black background is for LightEmission 1 only: at 0 it draws black squares. `library_apply` mode `all` writes the row's LightEmission and Brightness when it holds them, so read them back.
- Rotation -180 to 180 on round art and on fire thrown from a body; flames that stand on something -15 to 15; art with a lit top 0 to 15 and RotSpeed 0.
- **Brightness goes with LightEmission,** never the top of one range with any value of the other: at LightEmission 0 a deep color takes 3 to 10 on a shaded sheet, 5 to 15 on a thin one, up to 30 on a faint one, 1 to 3 when it shall stay one tone (`color.md`); 10 to 25 at 1 on a hot one, 13 to 100 at -1 to -5 on an inked one. Above that a color turns yellow, then white. A dark layer at Brightness 10 needs a near-black Color.
- A layer that must live one length (a strobe, a clean ring, a warped sheet) waives `even_lifetime`.
- Budget: a burst emits tens; a loop keeps under about 150 alive a character (Rate x average Lifetime, summed). Cost is screen area times overlap, so a few huge translucent cards cost more than hundreds of sparks. The effect still has to read with fewer: Rate thins at low graphics quality.

## Ground

| Layer | Rule |
|---|---|
| Flat ring, crack, glow | VelocityPerpendicular, EmissionDirection Top, Speed 0.01 to 0.05, host 0.05 to 0.6 above the ground, ZOffset 0 or above (a negative one sinks it) |
| Camera-facing | its visible radius stays above the ground (`ground_cut`), or make it flat |
| Upright sheet | host at least its Size above the ground |
| Dust | EmissionDirection Left, SpreadAngle (15 to 20, 180), never down |

`ground-check.luau` (through `studio_execute_luau`, `ROOT` set to your effect) finds what lint does not: flat layers off the window, buried hosts, cut upright sheets, layers emitting into the ground. In mid air there are no ground layers.

What spreads over a surface (frost, corruption, roots) is many patches lighting up outward by `EmitDelay`, or a sheet that grows in its frames. One picture scaled up slides; it does not creep.
