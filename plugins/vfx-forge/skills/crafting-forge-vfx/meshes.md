# Meshes

For a hard edge, a form that turns in view, or a body other parts pass behind: funnels, shells, domes, tumbling rocks, crescents, comets. Particles make solids too (`particles.md`, A body of cards). A Part stands still or turns, `forge_mesh` flies copies of a template part, `model_spin` turns a whole Model once an emit (vfx-forge skill, reference/effects/spin.md). Every `forge_mesh` row: vfx-forge skill, reference/effects/mesh.md.

**The template** is a mesh row from the library, a plain Part or Ball, or one you make: `crafting-forge-textures`, mesh-craft.md has a stack for rocks and the recipe cards for domes, discs, funnels and slashes. In an effect file the mesh or `Shape`, the size in studs, `Material` (Neon) and `CastShadow` are the node's `props`.

## Making it read

- **Pose:** a ring, slash or shell keeps its own pose: Orientation None, which a new one has.
- **CastShadow false** on every visible effect part: a glowing body that throws a shadow reads as solid.
- **Growth:** a shape that grows and holds overshoots, Size about 1.2 at 0.15 of its life and 1.0 by 0.3 for light energy, about 1.05 for rock or a large dome. In a hit it appears at near full size.
- **Three scales of rock:** many small, a few large, random Rotation and slow RotSpeed, lit material.
- At most 500 pieces are alive in the place.

## Material and glow

- **Neon** takes no light and maps each channel through about c x c x 3.4, so type c = sqrt(target / 3.4) for the color you want on screen: a purple `#9b45e8` is typed about `#6c4884`. It blooms only where a channel is typed above about 0.55. Nothing renders darker than about `12, 13, 17` under the default Atmosphere; a black Neon ball reads about `26, 21, 37` and is the base of a dark core.
- A glowing edge is a second shell slightly larger at Transparency 0.5 to 0.75 in a lighter shade. An explosion sphere is a lighter inner shell in a darker, more saturated one at 1.25 to 1.5 times its radius.
- **A texture turns Neon off on a MeshPart:** it draws lit like plastic. So does a SurfaceAppearance, even an empty one. A Decal keeps the glow. `library_apply` takes no still texture on a `forge_mesh` template: put a Decal inside it and apply to that.
- **Glow past 255** works only on `Decal.Color3`, `Texture.Color3` and `SpecialMesh.VertexColor`: push only the dominant channel to keep the hue. A Decal pushed past 1 or a SurfaceAppearance's emissive halos only where the texture's alpha is above about 170 of 255, so a soft glow decal never does.
- **A mesh's texture cannot scroll.** A Decal clamps its UVs past 1 and smears; only a MeshPart's own texture and a SurfaceAppearance repeat. Animate with frames: a Material or flipbook row through `library_apply`, or a mesh sequence. A flowing band is a beam, a flowing flat shape a warped sheet (`particles.md`).
- **A Highlight's fill paints over every emitter, beam and trail in front of its part.** A hit flash is a Color tween by an `animator`, never a fill.

## Moving it

- **Path** walks each piece along a drawn curve; `PathEnd` Free, Center or Target; `Bend` Swirl turns every path the same way.
- **Comets into a core:** the host is a Part around the core, as big as the start radius, `Shape` Sphere, `ShapeStyle` Surface; `Motion` Path, `PathEnd` Center, `Bend` Swirl, Orientation None, and a Trail inside the template. From an Attachment the paths have no length and the comets never move.
- **Orbiting rocks:** `Force` Orbit, `OrbitRadius` and `OrbitSpin` from randomizers, spin falling with radius. A tornado: `OrbitRise` about 5 and `OrbitRadius` tweened 2 to 10 over the life. Matter spiraling into a core: `OrbitRadius` tweened down, or Gravity with `OrbitLaunch` and an `OrbitLaunchScale` below 1.
- **States** moves a piece through a list of poses: a rune that unfolds, a blade that sweeps and snaps back.
- **Ground:** `CollisionMode` Bounce for rocks that land; `SurfaceAlign` lays one flat.
- A speck can orbit as a particle: a dot drawn near its frame's edge, spun by RotSpeed at Speed 0.001, travels a circle. From the side its path is a line.
