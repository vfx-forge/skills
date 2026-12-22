# Rows and previews

`library_list` and `library_search` answer each row in brief, `library_read` up to 100 in full.

```json
{
  "id": "a1b2", "name": "Smoke puff", "type": "flipbook", "place": "textures",
  "folder": "f9", "tags": ["smoke", "particle flipbook"], "favorite": false, "temporary": false,
  "sheet": 123456, "columns": 8, "rows": 8, "fps": 30, "mode": "Loop", "frame_count": 64
}
```

| Type | Carries |
|---|---|
| `texture` | `image` |
| `flipbook` | `sheet` with `columns` and `rows`, or `frames` in order, or both halves of one animation; `fps`, `mode` (absent: an apply writes Loop), `frame_count` |
| `mesh` | `mesh`; in full its `vertices` and `triangles` |
| `sequence` | a mesh for each frame, shape only: `frame_count`, `fps`, `mesh` (its first frame's) |
| `material` | the maps of a Material card, one frame or more: `slots`, `frame_count`, `fps` |
| `sound` | `sound`, `volume` |
| `model`, `project`, `graph` | a saved model; a lab project; a graph project, which opens only in the web Lab |

- Asset ids are there once a row is uploaded. A temporary row's ids are temporary too: never import one as an asset id, since it names some other asset.
- `upscaled` (`quality`, `factor`) or `unmultiplied`: the user keeps a changed copy, and the ids answered are the ones an apply writes.
- `skip_apply` names what an apply leaves out, as the user chose.
- In full: `description`, `light_emission`, `brightness`, a sheet's `lifetime` (seconds for one pass), and for a lab export `project` and `output`, what it was made from.
- "particle flipbook" and "frame flipbook" are tags for a sheet and for frames. The user may have renamed them: read `tags` from `library_list`.
- A line after the rows about an older plugin means some of these fields are missing: ask the user to update it.

## library_preview

Exactly one of:

- **`id`, a row.** A texture; a sheet with its grid drawn over it; up to 16 frames of a frame flipbook; a mesh from four sides wearing its texture; a mesh sequence's first frame's mesh from four sides, never its motion; one map of a Material, named in `slot`, the rest in `other_slots`; a project's snapshot. Sounds and models have none.
- **`asset`, one asset id,** for a texture an effect wears that is no row.
- **`assets`, up to 36 ids** as one picture of thumbnails, each named by its `cell`.

`shown` says what was drawn. `thumbnail` is Roblox's 700 px copy, with no size: to check a dense grid or fine detail ask for `maxSide` over 1024, which reads the image's own pixels and takes longer. `pixels` comes with `width` and `height`.

It is drawn on dark gray, so a gray surround means transparent and pure black means an opaque background. An export that is not uploaded is refused `not_uploaded`: look at it with `lab_node_render`.
