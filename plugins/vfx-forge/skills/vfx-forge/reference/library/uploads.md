# Uploads

A **temporary** row is one not on Roblox yet: `temporary: true` in a listing. It is either a lab export, which lives only in Studio's memory and is lost when the plugin reloads, or a texture or flipbook imported from files, whose ids are temporary ones. A file import goes on as its temporary ids, which only this Studio session draws; a lab export's texture, sheet or mesh goes on as in-memory content, which shows while the place is open and no save keeps (its frames, mesh sequence or Material cannot, `not_uploaded`). An upload of either moves what it was applied to onto the uploaded ids (see reference/library/assets.md, What applying writes). Upload either to keep it.

A lab export lands queued for upload: one row, which is a texture, a mesh or a mesh sequence, or for an export of both two rows, the mesh or mesh sequence and then a Material (or Material flipbook) when its Material card names a texture tab. Nothing uploads until the user presses Upload all in the library's uploads, or `library_upload` uploads each row. A mesh sequence uploads each distinct mesh of its frames once, and a Material each distinct map once.

`library_upload` takes one row's `id` and an `action`:

- `upload`: uploads a temporary row to Roblox under the user's account. The row becomes an ordinary row with real asset ids.
- `to_sprite`: packs a flipbook's frames into one sprite sheet and uploads it, so the row gains a sheet.
- `to_frames`: cuts a flipbook's sheet into one image per frame and uploads them, so the row gains frames.

It needs the `upload` permission, which is Blocked until the user allows it in VFX Forge's settings.

## The agreement

The first upload ever asks the user, in Studio, to agree to the terms of uploading. The call waits on their answer. If they decline, it refuses as `not_started` and nothing uploads; do not ask again unless the user says to.

## One job per row

A row has at most one upload job at a time. A second `library_upload` on a row that is still uploading refuses as `busy`. `library_upload` answers `{ "started": true, "row": "<id>" }` as soon as the job starts; it does not wait for it to finish.

## Following a job

`library_jobs` answers every job:

```json
{
  "jobs": [{ "row": "a1b2", "kind": "upload", "state": "running", "completed": 3, "target": 16 }],
  "queued": [{ "row": "c3d4", "conversion": "sheet" }, { "row": "e5f6", "conversion": "export" }]
}
```

`kind` is `upload`, `sheet` (a `to_sprite`), `frames` (a `to_frames`), `unmultiply` (a copy with its black background turned into transparency, which the user queued from the library's right click and which lands as a new row beside the original) or `upscale` (an upscale the user kept). `state` is `running`, `done` or `failed`; a failed job carries `error`. `queued` lists what waits to upload: conversions (`sheet`, `frames`, `unmultiply`), lab exports this Studio session saved (`export`), and upscales the user kept this session (`upscale`), which only the user's Upload all or the tile's Upload next sends; `library_upload` does not. Call it every few seconds while a job runs, not in a tight loop, and read the row again with `library_read` once it is done.
