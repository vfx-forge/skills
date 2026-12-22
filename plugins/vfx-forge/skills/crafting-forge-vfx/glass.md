# Glass and distortion

A bubble, a lens, a shockwave that bends the view, heat haze. Garnish: the effect has to read with all of it gone, since refraction drops out on weak devices.

- **It bends no particle.** A particle or a beam behind a Glass part vanishes. Expect the same inside it and behind a Distortion. Only opaque parts, Neon, Decals and Textures bend. `glass_over_layers` names every box that holds a layer's host or stands before one: move the host out, or waive it with what the reference shows.
- **Glass refracts only with a Highlight child and Transparency above 1** (Fill and OutlineTransparency 1). At 2 the background shrinks to 0.63x, at 3 to 0.41x, at 5 to 0.26x. The bend follows the camera's axis, so near the edge of the view it drops out along a hard seam: keep it near the center, and judge color with it in (about 5 to 7% darker).
- A fade from Transparency 1 to 2 is front-loaded. Drive it with T = 1 + s / (3 - 2s), s from 0 to 1, to look even.
- Keep glass brief, a few tenths of a second in a hit.

**Distortion** is a separate battery and may not be installed: look for it in `effect_read`'s `custom`. Its `Preset` row picks the look: Bubble, Blast, Shockwave, Lens, Vortex, HeatHaze, Trail, Afterimage, Aura. It fades itself (`FadeIn`, `EmitDuration` as the hold, `FadeOut`, with `GrowFrom` and `GrowTime` for growth): leave `Strength` at its level and use modifiers on it only for a pulse. A faint disk left under an Atmosphere is haze over the glass in a version older than 0.2.1: ask the user to update it.
