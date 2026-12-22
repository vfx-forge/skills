# Color

## What you set is not what renders

**One deep Color and a high enough Brightness paint the whole ramp.** The dim parts and the edge of a sheet keep the hue you type, its bright parts climb toward yellow, cyan or pink. So type the color of the layer's edge, never of its middle, and raise Brightness until the middle arrives. Measured on shaded sheets, opaque, LightEmission 0, the same at night and by day, soft edges aside:

| for | Color, Brightness | on screen, edge to middle |
|---|---|---|
| fire | `#ff4800`, 10 | red, orange, yellow |
| fire with a cream core | `#ff4823`, 10 | red, orange, cream |
| drawn fire round a body | `#ff5a10`, 6, LightEmission 0.2 | orange to yellow, by day and at night |
| dull fire | `#ff4800`, 3 | dark red to orange; `#ff2000` at 10 is red to orange |
| embers, a fire's end | `#8a1000`, 10 | dark red to red orange |
| red | `#a00008`, 10 | dark red to pure red |
| red with a hot pink core | `#ff1428`, 10 | red to hot pink |
| gold | `#ff9a00`, 3 | brown gold to yellow |
| deep violet | `#4a00ff`, 3 | blue violet to violet |
| violet | `#7a1fff`, 1 to 2 | dark violet to violet; magenta at 3, pink at 10 |
| deep blue | `#1a5cff`, 1 | navy to blue; azure at 3, cyan at 10 |
| mint green | `#19ff7f`, 2 | dark green to aqua |

- **A typed middle kills a fire:** `#ffb020` at 2.4 is olive brown to flat yellow.
- **These fit a shaded sheet.** One of flat light areas gets there at a third of the Brightness, a faint one takes three times as much. Fine floor lines stay at 1 to 3: brighter they grow wide and white by day.
- **The second strongest channel makes the ramp,** so pure `#ff0000` is one flat red. (value / 255)^2.2 x Brightness of it is 0.1 to 0.2 for the first step (orange, hot pink, violet) and 0.4 to 0.7 for the light one (yellow, pink).
- **The weakest channel burns it white.** The same sum for it: up to 0.1 adds no white, 0.3 is pale, 1 is white. A soft `#9933ff` dot at Brightness 1, 3, 10, 30 renders `#9c1fde`, `#f373fe`, `#fedefe`, `#fffbff`. Leave it at 0 for a hue that never whitens, at 0x20 to 0x30 for a cream core at Brightness 10.
- **By day LightEmission 1 is white** at any Brightness from 1: over pale ground `#9933ff` renders `#fcf1ff` and orange `#fdf8e9`. At 0 a hard sheet keeps its hue, but a soft edge at Brightness 10 gets a pale rim: use -1 there, which keeps the hue and adds a dark rim, or Brightness 3. An effect whose hot layers are all at 1 is gone by day.

**A layer that shall have one tone** (flat picture, LightEmission 0, Brightness 2.5): type it redder and darker than the target, about 10 degrees of hue for an orange. `#ffcf5a` renders pale yellow `#fdf5a4`, `#ff8650` gold `#fcda88`, `#e84a28` red orange `#f27d43`, `#5e321f` burnt `#965030`. Color x Brightness flattens toward white: gray 128 renders 135, 255 renders 221, and 255 at 3 is full white.

- **LightEmission washes a flat hue to cream over light ground:** at 0.5 an orange is cream, at 1 white. Colored bodies stay at 0, a deep one up to 0.35.
- **A ColorSequence clamps each channel to 1.** Glow past that needs a mesh's decal (`meshes.md`).
- **A Color sequence is over time.** The ramp inside one frame comes from the sheet's shading, as above. Bake it into a texture only when the sheet's light parts sit in the wrong place.
- **Bloom and ColorCorrection change the inputs,** and two of either stack. Calibrate with the place's own.

## Palette

- One hue is enough, also for something that stays, when its values run from near white to near black. Blue, as it looks on screen: `#ffffff #dbe4ff #a9b9ff #6d82ff #2f3a9e #141a4a #080a1c`. The darks make it read.
- One hue family covers 60 to 90% of the pixels, an accent about 10% or less on a few small elements, never two saturated hues at near-equal shares. Keep the accent less saturated than the body, unless the style is a hard two-color graphic. A reference's own shares win.

## Value

- The brightest value is the focal point and small specks; mid values carry the main shapes; the darkest are outer layers and shading behind. Bright everywhere is a mess, mid everywhere is flat. Where additive layers merge into a white blob, cut the overlap before lowering Brightness.
- Each layer differs in value from the one behind it, and the effect from its ground and sky.
- **Where a dark may sit:** inside or directly behind a bright shape, where it draws an edge, or flat on the ground. A loose dark haze with nothing bright in front reads as soot on a daytime sky: keep it low, give it a clear hue and a torn edge, or cut it. Judge it under the place's own sky, not only over a dark `Stage`.
- A deep shade never reads as black: keep a dark copy mostly transparent (0.65 or more).

## Over a particle's life

- Energy, embers, smoke and realistic fire take 4 or 5 stops that darken as they die, starting at the layer's own hue: `[[0,"#a35cf5"],[0.35,"#7b2fd6"],[0.7,"#4a1290"],[1,"#1e0538"]]` at Brightness 1 to 2, realistic fire at 10 `[[0,"#ff4800"],[0.4,"#c02000"],[0.7,"#8a1000"],[1,"#1a0400"]]`. Frost, foam and holy light go paler and thinner instead. Drawn fire whose sheet breaks up keeps its hot color.
- Keep one hue down the ramp of a burst. Yellow and orange darken through red toward crimson; by value alone they turn olive and brown.
- A cel look steps: hold each tone and switch at two keys a hair apart (0.5 and 0.501).
- Fire smoke holds its start color to about a quarter of its life, then goes mid gray, then near black.

## Light

A bright burst lights the floor: a PointLight in its color flashed by an `animator`, or one flat faint glow under the hit, wider than the flash. A loop gets a steady PointLight in its mid color.
