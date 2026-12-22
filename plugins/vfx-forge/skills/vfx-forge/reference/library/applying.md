# library_apply

Puts rows onto instances, as one undo step. Needs `effects`, and `place` to swap a MeshPart's mesh.

| Row | Goes onto |
|---|---|
| `texture` | emitters, beams, trails, decals, Textures, image labels and buttons, SurfaceAppearances, a MeshPart's or SpecialMesh's texture |
| `flipbook` with a sheet | ParticleEmitters and ParticleEmitter2Ds; an image label shows its first cell |
| `flipbook` with frames | beams, trails, decals; a mesh effect, as its color; other plain slots show frame one |
| `mesh` | MeshParts and SpecialMeshes |
| `sequence`, `material` | mesh effects: name the effect's template (its Model for the old Mesh) |

- **`renamed`** lists targets that took the asset's name, which happens to one still named after its class, or by an earlier apply, unless the user turned that off. Use the new path from there on.
- **`mode: "all"`** (the default) writes the image, a sheet's grid, `FlipbookMode` (the row's, else Loop), `FlipbookFramerate` (else 16) and `FlipbookStartRandom`; a OneShot sheet's `Lifetime`; and raises a Loop emitter's `Lifetime` that is shorter than one pass. `LightEmission` and `Brightness` are written when the row holds them, so read the emitter back when your own values matter. `mode: "texture"` writes the image and grid alone.
- What the row's `skip_apply` names stays as the emitter has it.
- A Material dresses every map frame by frame and writes the effect's glow rows. A mesh effect whose template is a SpecialMesh takes only the color, on its decal.
- A part named as the target stands for the Decals and Textures it holds.

## Rows that are not uploaded

- A **lab export** of a texture, sheet or mesh goes on as content in memory. ImageLabels, ImageButtons, SurfaceAppearances and the texture of a MeshPart or SpecialMesh take it only once it is uploaded (`not_applicable` until then). It shows while the place is open and no save keeps it. Once uploaded, everything it went onto moves to the uploaded ids. After a plugin reload the export is gone: make it again.
- A **file import** goes on by temporary ids that only this Studio session draws.
- Frames, mesh sequences and Materials need the upload first (`not_uploaded`), and so does any effect before it is saved, shared or published.

A sequence's or Material's data may not have reached Studio yet: `loading` after 20 seconds, so call again. `failed` that repeats means the cloud holds no copy: export it again from the Lab.
