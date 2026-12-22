# Lab textures on real emitters, for a look

For trying Studio's Asset Lab tabs without exporting. In a tree an effect file made, name the output in the file instead (file-textures.md): that survives a rebuild and works with a web Lab project, which `lab_texture` does not.

`lab_texture` reads **Studio's** Asset Lab: `lab_target` with `editor: "plugin"` first, or it is refused `web_target`. The web Lab has to be open too, since it renders the frames.

- **In `effect_preview`** it goes on the copies: `{ "tab": "s1", "onto": ["Workspace.Fx.Glow"] }`, or a list of up to 16, each with its own `onto`. Default: the active tab, on every target that is a ParticleEmitter.
- **In `effect_set`** it goes on the real emitters.

Only the image and its grid are written. Set `FlipbookMode` and `FlipbookFramerate` in `values`; a clip whose first frame is empty shows nothing on a Loop held at frame 0. A call renders at most 128 new frames; a sheet whose tab has not changed is worn again without rendering (`kept: true`).

**A saved place loses the sheet.** The emitter's own texture is kept in its attributes and comes back when the place opens again. `lab_restore: true` puts it back by hand. To keep a look, export it with `lab_node_export` and `library_apply` the row, or name it in the effect file.
