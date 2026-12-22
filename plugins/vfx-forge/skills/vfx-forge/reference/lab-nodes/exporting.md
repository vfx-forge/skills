# lab_node_export

Saves a texture or a mesh into the asset library as temporary rows, queued for upload.

```json
{ "tab": "s1", "type": "Sprite", "size": 2048, "name": "Smoke puff" }
```

| `lands` | Takes | Lands |
|---|---|---|
| `texture` (default) | `type` and `size`; `tab`, or `output` on a graph project | one image or flipbook row |
| `mesh` | `mesh_tab` | a mesh row, or a mesh sequence when its shape moves. No maps |
| `both` | `mesh_tab`, `size` | the shape, then its Material card's maps as a `material` row, or its Texture card's tab as a frame flipbook |
| `texture` with `mesh_tab` | `size` | that tab's Texture card as a frame flipbook with its glow |
| `material`, a graph's mesh output only | `output`, `size` | the shape and its Material; a Texture card's flipbook alone |

**Types and sizes.** Sprite is one sheet, 512, 1024 or 2048 a side, and needs a square tab; 4, 16 or 64 frames fill a ParticleEmitter's 2x2, 4x4 or 8x8. Frames is one image a frame, 256 to 2048 each. Image is one frame, at the playhead. Frames and Materials have a budget: 64 frames at 2048, 256 at 1024, 1024 at 512.

**What has to be open.** A texture or a Material needs the web Lab. On a Studio target a mesh, still or moving, does not. A web target saves through a connected Studio signed in to the same account (`no_studio`).

## After it

- `rows` holds each row's `id` and `type` in the order they landed. Nothing uploads until `library_upload`, or the user presses Upload all. Tell them which rows wait, and give each a `description` first (`library_edit`), or it uploads with a stock one.
- A texture, sheet or mesh can be applied at once and shows for this session; frames, sequences and Materials only once uploaded (reference/library/applying.md).
- A bare mesh wears nothing: `library_apply` its Material or flipbook onto the mesh effect.
- `rendering: true`: it is still running, so do not start it again. On a Studio target read `lab_node_read`'s `export` every half minute; from a web target its rows land in the library.
- `project: null` with `project_why` says why the row does not reopen a project. Harmless.

## Exporting again

On a Studio target, `replaces` names the queued rows the new export takes the place of (one, or for `both` one a row): it keeps the name, folder, tags and place in the queue. `wearing` counts instances that still wear the old one: `library_apply` the new row to them. Only rows you exported in this session and still queued (`not_agent_export` otherwise).

A web target refuses `replaces`: export again, then delete the old row with `library_edit`'s `delete`.

## From a graph project

Name `output`, a texture or a mesh output; `tab` and `mesh_tab` are refused. A mesh output lands `both` by default when a Material or Texture node with a map dresses it, else `mesh`. A tab too big for Studio (past 64 renders or 64 steps) can only be downloaded, by the user, from the web Lab's Export window.
