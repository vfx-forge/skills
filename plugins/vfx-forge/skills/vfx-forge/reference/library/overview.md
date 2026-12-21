# The asset library

VFX Forge keeps an asset library in the user's Studio: the textures, flipbooks, meshes and sounds they work with, sorted into places, folders and tags. The library_ tools read and change it through the plugin, once its Studio Bridge is on. They need no Lab tab.

## What it holds

- **Places**: `textures` (textures and flipbooks), `meshes`, `sounds`, `models`, `animations` and `projects` (lab projects). A row lives in exactly one place, picked by its type. These are the places under Library in the asset library's sidebar. Packs, Shared, Resources and Ephemeral are not reached here: there the user can only Import an asset, and the imported row then lands in its place.
- **Folders**: each folder sits in one place, under that place's root or under another folder of the same place.
- **Tags**: a catalog of names. A row carries any number of them. Tag by name; a name the catalog lacks is made.
- **Temporary rows**: a lab export not yet uploaded, a frame flipbook, a Material (or Material flipbook), a mesh or a mesh sequence. Its pixels and meshes live only in Studio's memory until it is uploaded (see reference/library/uploads.md).

## The tools

| Tool | What it does | Permission |
|---|---|---|
| `library_list` | Places, folders, tags, and one page of rows. | none |
| `library_search` | Rows across the places matching words and tags, best named first, with their thumbnails as one picture. | none |
| `library_read` | Up to 100 rows in full. | none |
| `library_preview` | One row up close: a texture at its own pixels, a sheet with its grid, frames tiled, a mesh from four sides, a project's saved snapshot, a Material's color slot, a mesh sequence's shape pictures. Or a texture by asset id, or up to 36 asset ids as one picture. | `screenshots` |
| `library_jobs` | Upload jobs and queued conversions. | none |
| `library_scan` | Finds image elements, sounds and meshes in Studio that can be imported. | `library` |
| `library_import` | Adds rows: by asset id, the selection, instance paths. | `library` |
| `library_edit` | Renames, moves, tags, describes, makes folders, sets flipbook and sound settings, merges and splits. | `library` |
| `library_apply` | Puts rows onto ParticleEmitters, ParticleEmitter2Ds, Beams, Trails, Decals, Textures, ImageLabels and ImageButtons, SurfaceAppearances, MeshParts and SpecialMeshes, and a mesh sequence or a Material onto mesh effects and forge mesh templates. | `effects`, and `place` to swap a MeshPart's mesh |
| `library_upload` | Uploads a temporary row, or converts a flipbook between a sheet and frames. | `upload` |

`upload` is Blocked until the user allows it in VFX Forge's settings. When a call answers `permission_blocked`, tell the user which setting to change; do not retry. `permission_required` means call `studio_request_permission` with the rows named, and wait while the user answers in Studio.

## The loop

1. `library_search` for what the user names, `library_list` to browse (or `library_scan` for what Studio holds).
2. `library_import` what the user wants kept.
3. `library_edit` to name, sort and tag it, and to set a flipbook's grid and rate.
4. `library_preview` each row that landed. Check a sheet's grid against the picture: the grid lines should fall between frames.
5. `library_apply` onto the effects that should wear it.
6. `library_upload` for a temporary row, then `library_jobs` until it is done.

Read reference/library/assets.md for the row shapes, reference/library/importing.md before a scan, reference/library/organizing.md before an edit and reference/library/uploads.md before an upload.

## Refusals

| Code | Meaning |
|---|---|
| `unavailable` | The library has not started yet, or uploads are not available in this Studio. Try again in a moment. |
| `loading` | The library is still loading its rows, or a mesh sequence's or Material's data has not reached Studio yet: a preview answers this at once, and an apply after waiting up to 20 seconds for it. Try again in a moment. |
| `busy` | A permission prompt is open, the row is already uploading, or (for an apply) Studio is recording another change or a game is running. |
| `bad_request` | The input is wrong; the message names each problem, with the op or item it is in. Nothing was written. |
| `not_found` | A row id, folder or path that does not exist. |
| `not_applicable` | A row that cannot go onto the targets: a sound, model or project, a mesh with no MeshPart among them, or a mesh sequence or Material with no mesh effect or forge mesh template among them. |
| `not_uploaded` | Not uploaded and nothing to put on yet: a lab export whose frames, mesh sequence or Material go on only by asset id, one this Studio no longer holds, or a mesh or mesh sequence still uploading. Upload it before applying it, or export again one this Studio no longer holds. A temporary texture or flipbook imported from files goes on as its temporary ids instead, and a held lab export's texture, sheet or mesh as in-memory content (see reference/library/assets.md). |
| `failed` | Something Studio was asked for did not happen: a mesh that would not load, a tag that could not be made, an answer that could not be written, a mesh sequence's or Material's data the cloud holds no copy of. |
| `not_temporary` | An upload of a row that is already uploaded. |
| `not_agent_export` | A `delete` (or a lab export's `replaces`) of a row that is not an export `lab_node_export` answered you in this plugin session, still queued. Nothing was written. |
| `plugin_old` | The user's VFX Forge plugin is from before what the call asks (`library_edit`'s `delete`). Ask them to update it from the launcher; nothing was sent to it. |
| `not_convertible` | A conversion the row has no half for. |
| `not_agreed` | The user has not answered the upload agreement in Studio yet. It stays open; call again once they have agreed. |
| `not_started` | The upload did not start: the user declined the upload agreement, or it failed at once. |
| `not_ready` | VFX Forge is still starting in Studio. Try again in a moment. |
| `too_large` | The answer would be too large to send; ask for fewer rows or a smaller page, or list with `catalogs: false`. |
