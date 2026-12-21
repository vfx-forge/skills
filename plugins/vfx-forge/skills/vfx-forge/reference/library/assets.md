# Rows

Every row has an `id` (a string, used by every other tool), a `name`, a `type` and a `place`.

## The listing's shape

`library_list` answers each row like this:

```json
{
  "id": "a1b2", "name": "Smoke puff", "type": "flipbook", "place": "textures",
  "folder": "f9", "tags": ["smoke", "particle flipbook"], "favorite": false, "temporary": false,
  "sheet": 123456, "columns": 8, "rows": 8, "fps": 30, "mode": "Loop",
  "frames": [111, 112, 113]
}
```

- `folder` is a folder's id, or absent at its place's root.
- `tags` are names.
- `temporary` is true for a row that is not on Roblox yet: a lab export not yet uploaded, or a texture or flipbook imported from files.
- A `texture` row carries `image`, a `sound` row `sound`, a `mesh` row `mesh`: each a Roblox asset id, except on a temporary row, whose ids are temporary ones until it is uploaded. Never import a temporary row's id as an asset id: it names some other asset.
- A `flipbook` row carries `columns` and `rows` (a sheet's grid), `fps`, `mode` (absent when unset: Apply writes Loop) and `frame_count`, all from the row's data, a lab export's before it uploads too, and the asset ids it holds: `sheet`, `frames` (in order), or both, each only once uploaded (a lab export has none before its upload mints them). `frame_count` is how many frames it plays: the length of `frames`; for a lab export, its frames, while its sheet may hold a few empty cells after the last; for any other sheet every cell. A frame flipbook may carry a decal look, the Color, Transparency and Glow rows of the Texture card it was exported from in the Asset Lab, with their lanes.
- A `material` row (a Material of one frame or a Material flipbook of more, a lab export of a mesh tab's Material card) carries `frame_count`, `fps` and `slots`, the names of the maps it holds (`color`, `emissive`, `normal`, `roughness`, `metalness`). The maps ride the row itself, not the listing.
- A `sequence` row (a mesh sequence, a lab export of a mesh tab whose shape moves) carries `frame_count` (how many frames; a flipbook's `frames` is a list of ids, a sequence has none), `fps`, and `mesh`, its first frame's mesh, absent until it is uploaded. Every frame's mesh rides the row itself, not the listing.

## The full shape

`library_read` adds: `description` (absent on a lab export you made until it uploads, when it becomes "Uploaded with VFX Forge" unless one was set with `library_edit`), `recipe` (true when the row holds the lab document it was made from), `project` (the lab project it was exported from), `output` on a lab export (the output it holds: a layer project's tab key, like `s5`, or a graph project's output id; absent on a row exported before outputs were recorded), `graph_project` on a row a web Lab save of a graph project made (the graph project's row id, `""` while that project was never saved), `light_emission` and `brightness`; a sound's `volume`; a mesh's `vertices` and `triangles`; a mesh sequence's `vertices` (its first frame's), `triangles` (the most of any frame) and `material` (false for a sequence exported now, which is shape only; true on one an older build exported that still wears maps, a color, glow strength or tint, and which applies as before); and a sheet's `lifetime`, the seconds one pass of its cells takes at its rate. A plugin from before these answers still answers, without a queued export's flipbook fields, and a line after the rows says so: ask the user to update VFX Forge from the launcher.

## Types and places

| Type | Place | What it is |
|---|---|---|
| `texture` | `textures` | One image. |
| `flipbook` | `textures` | An animation: a sprite sheet cut by a grid, a list of frame images, or both halves of the same animation. |
| `mesh` | `meshes` | A mesh asset. |
| `sequence` | `meshes` | A mesh sequence: a mesh per frame, shape only, played by a mesh effect. |
| `material` | `textures` | A Material (one frame) or Material flipbook (more): the maps of a Material card (color, emissive, normal, roughness, metalness), frame by frame, applied onto a mesh effect. |
| `sound` | `sounds` | A sound asset. |
| `model` | `models` | A saved model. |
| `project` | `projects` | A saved lab project. |

## Flipbook halves and kind tags

A flipbook can hold two halves of one animation: a **sheet** (one image, a grid of cells, played by a ParticleEmitter's flipbook settings) and **frames** (one image per frame, played by swapping the image). Every catalog holds two tags for them, "particle flipbook" for a sheet and "frame flipbook" for frames. The user may rename them, so read the names from `library_list`'s `tags`.

A row the library already holds is never added twice: an import of the same image, sheet, frame list, sound or mesh is skipped and counted. The exception is a sheet imported over a plain `texture` row of the same image: that row is upgraded in place to a flipbook, and the import returns it in `added` with the id it already had.

## Previewing a Material or a mesh sequence

`library_preview` of a `material` row shows one of its maps: its color slot, else its first slot, as its library tile plays it. When that map stands still the answer is one image (`shown: "pixels"`); when it moves, up to 16 of its frames are tiled (`shown: "frames"`). The answer names the slot shown as `slot` and the maps the picture leaves out as `other_slots`, so read the picture as one map of several.

`library_preview` of a `sequence` row shows its shape pictures, the 128 px previews made when it was exported, one a frame, up to 16 tiled left to right and top to bottom (`shown: "shapes"`, `side`, `columns`, and `frames` with how many are `shown` and the `total`). They ride the row's own data, which may not have reached Studio yet after a load: then the preview answers `loading`, so call it again in a moment. One whose data does not read answers `failed`.

## Looking at textures that are not rows

`library_preview` also takes `asset`, one Roblox asset id, and draws that image at its own pixels the way a texture row is drawn, answering the `asset` and its `width` and `height`; or `assets`, up to 36 ids, tiled into one picture of their Roblox thumbnails, left to right and top to bottom, each of `cells` naming its `cell`, its `asset` and whether it was `drawn`. An id does not say whether it is a sheet, so no grid is drawn over it. These are for studying the textures an effect in the place already wears (read them with `effect_read`); to keep one, import it with `library_import`. Exactly one of `id`, `asset` and `assets` is taken. The preview needs `screenshots`, since an image the user may not load is read off a screenshot.

## What applying writes

`library_apply` with `mode: "all"` (the default) writes the image and, for a sheet, its grid (`FlipbookLayout`, and the size of a grid the engine has no name for) and its playback as the details panel shows it: the framerate (the row's `fps`, else the frames of a row that has them over its cycle, else 16), `FlipbookMode` (the row's `mode`, else `Loop`), `FlipbookStartRandom` (off unless the row says), and a OneShot sheet's `Lifetime`. So an emitter a OneShot sheet went on before plays the next sheet as that sheet says. A Loop sheet raises an emitter's `Lifetime` that is shorter than one pass of the sheet (its frames over the slowest framerate) to one pass, so no particle dies before the sheet ends; a longer one is left. Neither happens when the row's `skip_apply` holds `lifetime`. `LightEmission` and `Brightness` are written only when the row holds them; otherwise they are left as the emitter has them. `mode: "texture"` writes the image and a sheet's grid and nothing else. A row the details panel once saved may hold a `light_emission` of 0 the user never chose (an older panel wrote it); it is written like any other held value.

A row can leave properties out of what `mode: "all"` writes, as the user's Don't apply in the library's details panel does. Its `skip_apply`, on every row a listing, search or read answers (absent when nothing is left out), names them: `light_emission` (`LightEmission`, `Blend` on a 2D emitter) on a texture or a flipbook, and on a flipbook also `fps` (the framerate, and a mesh effect's frame rate), `lifetime` (a OneShot sheet's `Lifetime` and the Loop raise above), `mode` (`FlipbookMode`) and `random` (`FlipbookStartRandom`). The emitter keeps its own value for each. `library_edit`'s `skip_apply` op sets the list (see organizing). The user chose these; change them only when asked.

A temporary texture or flipbook (imported from files, not uploaded yet) is applied with its temporary ids, `rbxtemp://` ones. Only this Studio session draws them: once Studio closes, the effect shows nothing, and a published game never shows it. A temporary flipbook's frames go onto beams, trails and decals, a mesh effect's decal among them, never into a mesh effect's texture set, which takes only uploaded frames. Everything a temporary row is applied to is tagged with the row and the Studio session, so the library leaves it on for the rest of that session, through plugin reloads. When the row is uploaded, those targets move onto the uploaded ids: an image or sheet still showing the temporary id, and a flipbook's frames. In a later Studio session the library clears what was left from an earlier one: a flipbook's frames come off (they show nothing any more), and an image keeps its blank temporary id. A teammate's are left alone.

A lab export still to be uploaded goes on as in-memory content: a texture onto emitters, beams, trails and decals, a sheet onto emitters with its grid and playback, a mesh onto MeshParts and SpecialMeshes. The content shows while the place is open and no save keeps it: a saved place opened again shows nothing there. When the export is uploaded, what it went onto moves onto the uploaded ids. It only lasts while the plugin holds the export: after a plugin reload the export is gone, its targets keep the content until the place closes, and nothing moves them. A lab export of frames, a mesh sequence and a Material are refused `not_uploaded` until they are uploaded, since their frames and maps go on only by asset id, and so is a mesh or mesh sequence still uploading, and an export this Studio no longer holds, which can be neither applied nor uploaded: export it again. Upload a row before an effect is saved or shared.

## Plain picture slots

Outside any effect, a Decal, a Texture, an ImageLabel or ImageButton, a SurfaceAppearance (its color map), a MeshPart (its `TextureID`, or the SurfaceAppearance it wears) and a SpecialMesh (its `TextureId`) are plain picture slots. A part named stands for the Decals and Textures it holds, or, when it holds none, its SpecialMesh; a SpecialMesh named itself always takes the picture. Anything inside a mesh effect or a forge mesh is the effect's, and goes by the effect's route. A plain slot plays no frames: a texture goes on as it is, and a flipbook with frames as its first frame. A sheet-only flipbook that is not a lab export goes only onto an image label, its sheet cropped to its first cell; `mode: "texture"` writes that crop too. A Material's color map shows its first frame on the plain slots other than MeshParts and SurfaceAppearances. A lab export's texture still to be uploaded goes only on Decals and Textures among them, and a temporary flipbook's frames and a lab export's sheet on none; upload it first. The answer's `targets` is how many named instances hold something the apply can write.

## Applying a mesh sequence

`library_apply` of a `sequence` row goes onto mesh effects and forge mesh templates only (name the effect's Model, or select it; for a `forge_mesh` effect, its template mesh): it builds the effect's authored frames, every frame's mesh and size, which the effect then plays at the sequence's `fps`, and needs `effects` and nothing more, since a mesh effect's parts are the effect's. A MeshPart or SpecialMesh of the place's own takes no sequence (`not_applicable`). The frames ride the row's own data, which may not have reached Studio yet after a load: then the apply asks for it and waits up to 20 seconds; if it has not come, it answers `loading`, naming the rows it waited for, and writes nothing, so call it again in a moment. When nothing could be fetched (VFX Forge in this Studio is offline or signed out), the refusal says so: check that Studio is online, then call it again. When the cloud answered that it holds no copy of the data, the apply answers `failed`: each call asks the cloud again, and if it keeps answering so, the row has to be exported again from the Asset Lab. One whose frames do not read is damaged: it answers `failed` and writes nothing. A sequence still to be uploaded is refused `not_uploaded`, since its frames go on by asset id.


## Applying a Material

`library_apply` of a `material` row dresses mesh effects and forge mesh templates (name the effect's Model, or select it; for a `forge_mesh` effect, its template mesh), and needs `effects`: it dresses the effect's mesh with every map the row holds, frame by frame at the row's `fps`, each frame's SurfaceAppearance wearing the row's alpha mode, and writes the effect's glow rows from the row. A mesh effect whose Start is a SpecialMesh Part takes only the color slot, onto Start's decal as a flipbook. With `mode: "texture"` it writes the maps alone: the effect's glow rows stay as they are, and its texture fps is set only when it has none. The effect keeps its mesh sequence, and a mesh sequence applied later keeps the Material. A MeshPart of the place's own takes none of its maps, and a SpecialMesh only the color map's first frame (its TextureId). Its color map alone also plays as frames on Beams and Trails, and as its first frame on the plain slots (see above). A frame flipbook applied onto a mesh effect dresses its color alone, unless it carries a decal look: `library_apply` writes that look onto the mesh effect's decal (its color, transparency and glow, with their lanes), and every other target ignores it. A Material still to be uploaded is refused `not_uploaded`, since its maps go on by asset id. Its maps ride the row's own data, which the apply waits for up to 20 seconds as it does a sequence's frames (above).

## library_preview

The picture of a row (`id`): a texture or sheet at its own pixels, a sheet with its grid drawn over it; up to 16 frames of a frame flipbook, tiled; a mesh rendered from four sides wearing its texture (views around it at yaw 35, 125, 215 and 305 degrees, pitch 25), the answer saying whether each view drew it; a project's saved 256 px snapshot; a Material's map or a mesh sequence's shapes, as above. The answer says what it shows and the image's size. A sound and a model have no picture (`not_applicable`), and an export not yet uploaded is refused `not_uploaded`.

## library_apply

A ParticleEmitter2D takes a row's image into its `TextureContent` and the row's LightEmission into its `Blend`, as a ParticleEmitter takes them into `Texture` and `LightEmission`. A frame flipbook can also go onto a mesh effect, dressing its color (see Applying a Material).
