# Engine facts

How Roblox draws what VFX Forge sets, whatever the style.

## Particles

- **Size is the half-width:** Size 4 draws a particle 8 studs across.
- **Drag is a half-life:** dv/dt = a - ln2 x Drag x (v - wind), so a burst travels about 1.44 x Speed / Drag studs and a falling layer never falls faster than |Acceleration| / (0.69 x Drag) studs a second. `workspace.Gravity` never touches particles.
- **Read live, or fixed at birth.** Size, Transparency, Color, Squash, Brightness, LightEmission, Orientation, Acceleration and Drag are read every frame for every living particle; Lifetime, Speed, Rotation and RotSpeed are fixed at birth. A recolor between two Emits recolors the particles already alive: give each color its own sibling emitter.
- **An emitter is read at the engine's step, not at Emit:** several Emits in one frame all take the last values and pose. A NumberSequence envelope is one draw a particle, held for its life.
- **A point host is a point.** Shape and ShapeStyle apply only with a Part parent; on an Attachment every particle starts at one point and lines up with speed and little spread.
- **SpreadAngle's two values spread in different planes:** X fans particles across the host's XY plane, Y across its XZ plane. To keep sparks in a flat slash's plane (host Up is its normal), use EmissionDirection Right with SpreadAngle (small, 180).
- **Velocity orientations need speed:** at Speed 0 they draw nothing; use 0.001.
- **VelocityParallel lays the image's vertical axis across the flight at Rotation 0.** A vertically drawn streak needs Rotation 90 or -90 to fly along its length (`effect_lint`'s `streak_across`), and a texture already twice as long as it is wide takes no positive Squash (`squash_long`).
- **ZOffset is studs toward the camera:** a glow around a solid core needs at least the core's radius; a negative one sinks a flat ground layer into the ground.
- **LightInfluence 1 lets the scene darken a layer,** black at night; 0 keeps the color you set.

## Flipbooks

- **OneShot plays the sheet once over each particle's life,** at cells / Lifetime a second whatever `FlipbookFramerate` says: to make a sheet layer last longer, add emissions, not Lifetime.
- **Loop plays floor(age x FlipbookFramerate) mod cells.** A framerate above 30 works. A Loop sheet with `FlipbookStartRandom` off starts every particle on the same cell, so a burst plays in lockstep.
- **FlipbookFramerate and StartRandom are read at birth;** Mode, Layout and BlendFrames live.
- **BlendFrames crossfades two cells by the fractional phase.** On a soft sheet that smooths a slow flipbook; on a crisp cel or line sheet it draws two silhouettes at once, a ghost outline around the shape. Keep it off on crisp sheets.
- **Random gives each particle one cell and holds it** for the particle's whole life: one random shape per particle from a variety sheet.

## Color

- **Color x Brightness goes through a tone curve** (`color.md`, section 0).
- **A ColorSequence clamps each channel to 1,** so emitter, beam and trail colors never pass 255. Building one from a keypoint above 1 raises an error.
- **Glow past 255** works only on `Decal.Color3`, `Texture.Color3` and `SpecialMesh.VertexColor`. Push only the dominant channel to keep the hue.
- **Glow needs opaque texels.** A Decal pushed past 1, or a SurfaceAppearance's emissive, halos only where the texture's alpha is above about 170 of 255, so a soft glow decal never glows. A SurfaceAppearance with no emissive mask emits nothing.
- **Neon takes no light and maps each channel through about c x c x 3.4,** clamped: 0.1 renders 1, 0.2 17, 0.3 71, 0.4 153, 0.5 213, 0.6 242, 0.7 and up 255. Type c = sqrt(target / 3.4) per channel. A bloom halo shows only above about 235 rendered, so Neon glows only where a channel is typed above about 0.55. Nothing renders darker than about `12, 13, 17` under the default Atmosphere; a black Neon ball reads about `26, 21, 37`.
- **A texture turns Neon off on a MeshPart.** A Neon MeshPart wearing a texture draws its texture lit and shaded like plastic, with no glow and no Color. A Decal on a Neon part shows, and the part still glows.

## Meshes and decals

- **A Decal on a mesh clamps its UVs:** past 1 the last row and column smear. `Decal.UVScale` and `UVOffset` do nothing on a SpecialMesh, and on a plain part's face they shift the picture but still clamp. Only a MeshPart's own texture and a SurfaceAppearance repeat. So a mesh's texture cannot scroll: a flowing band is a beam, or a flipbook baked for the mesh.
- **A Highlight's fill paints over every emitter, beam and trail in front of its part,** in both DepthModes. A hit flash is a Color tween, never a fill; `effect_lint` names each fill (`highlight_fill`).

## Glass and distortion

- **Glass and distortion parts bend no particle.** A particle inside or behind a Distortion part (Ring, Lens, Bubble) or a Glass part vanishes, Invert or not, and a beam behind Glass dims to about a third. Only opaque parts, Neon, Decals and Textures bend. `effect_lint`'s `glass_over_layers` names every such box that holds a layer's host or stands before one; Invert and FillTransparency do not clear it.
- **Glass refracts only with a Highlight child and Transparency above 1.** At 2 the background shrinks to 0.63x, at 3 to 0.41x, at 5 to 0.26x. The bend follows the camera's axis, so near a viewport edge it drops out along a hard seam. A Transparency fade from 1 to 2 is front-loaded: drive it with T = 1 + s / (3 - 2s), s from 0 to 1, to look even.
- **Distortion clock trap:** past Lifetime / 2 a Distortion reads its lanes at t + EmitDelay, so with a large EmitDelay an end-lane fade breaks and a faint shape lingers. Set base Strength 0 and put the whole fade in the start lane, finished before Lifetime / 2, end lanes empty.
