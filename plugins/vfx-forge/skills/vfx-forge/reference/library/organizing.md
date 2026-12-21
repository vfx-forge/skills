# Organizing

`library_edit` takes up to 100 ops. Every op is checked against the library before any is written: one bad op refuses the whole call as `bad_request`, naming each problem by its op's number, and nothing changes. A call that lands is one step in the library's own undo history, so the user can take it back with the library's undo button.

It answers `{ "done": n, "made": { "<op number>": "<id>" } }`: `made` holds the id of each folder a `make_folder` op made and each frames row a `split` op made, keyed by the op's position (from 1). A merge, split or delete the library refused at the last moment (an upload started in between) is named in `failed`, by op number, and not counted in `done`.

Each op is checked against the library as the ops before it leave it: after a `merge`, its `other` row is gone and its `kept` row holds both halves. An op cannot name a folder made earlier in the same call, though, since a new folder's id is not known until it is made. Make folders in one call, then move rows into them in the next. A merge or split of a row that is uploading is refused.

## Ops

| Op | Fields | Does |
|---|---|---|
| `rename` | `id`, `name` (1 to 100 characters) | Renames a row. |
| `move` | `id`, `folder` (a folder's id; leave it out, or `""`, for the place's root) | Moves a row. The folder must be in the row's place. |
| `tag` | `ids` (row ids), `name`, `on` (default true) | Adds a tag to rows, or takes it off with `on: false`. Names match whatever their case and spacing. A name the catalog lacks is made when adding, and taking it off does nothing. |
| `favorite` | `id`, `on` (default true) | Marks or unmarks a favorite. |
| `describe` | `id`, `text` (at most 1000 characters; `""` clears it) | Sets a row's description. |
| `make_folder` | `place`, `name`, `parent` (a folder's id in that place, optional) | Makes a folder. |
| `flipbook` | `id`, then any of `columns`, `rows` (1 to 64), `fps` (above 0), `mode` (`Loop`, `OneShot`, `PingPong`, `Random`), `lifetime` (0.01 to 600 seconds), `light_emission` (-100 to 100, a 3D emitter's LightEmission; on a 2D emitter it goes into Blend, which stays 0 to 1), `brightness` (0 to 100) | Sets a flipbook's grid and how it plays. |
| `sound` | `id`, `volume` (0 to 10) | Sets a sound's volume. |
| `skip_apply` | `id`, `skip` (a list; `[]` for none) | Sets what an apply leaves out of the emitter, replacing the row's list: `light_emission` on a texture; that, `fps`, `lifetime`, `mode` and `random` on a flipbook (see assets, What applying writes). Another key, or a row of another type, is refused. |
| `merge` | `kept`, `other` | Joins two halves of one animation into one row (below). |
| `split` | `id` | Parts a row holding both halves into two (below). |
| `delete` | `ids` (1 to 100 row ids) | Deletes exports you queued: only rows `lab_node_export` answered you in this plugin session that are still queued. Any other row (the user's own, an import, an uploaded export) is refused `not_agent_export`, one uploading `busy`. A failed upload job for the row goes with it, and the library's undo brings the row back, queued again. A plugin from before `delete` refuses it `plugin_old`. To change an export rather than drop it, export again with `replaces` (reference/lab-nodes/mesh.md, Exporting again). |

`lifetime` sets the rate that plays the frames once in that many seconds, as the library's Lifetime field does; when both `fps` and `lifetime` are given, `lifetime` wins.

## Merge and split

A flipbook can be added twice as two rows when its sheet and its frames are imported apart (a sheet from one interface, the frames from another). `merge` joins them:

- `kept` and `other` are a flipbook holding only a sheet and one holding only frames, in either order, neither temporary.
- The `kept` row stays, with its id, name and folder, and gains the other's half and its tags. The `other` row is deleted.

`split` does the reverse on a flipbook holding both halves: the row keeps its sheet, and a new row holds the frames. Its id is in `made`.

## Folders and tags

`library_list` answers every folder (`id`, `name`, `place`, `parent`) and every tag (`id`, `name`) with every page; pass `catalogs: false` on later pages to leave them out. Filter a listing by `folder` (`""` is the place's root), `tag` (a name), `type`, `favorite` or `query` (matches names and descriptions).

To find rows wherever they are, use `library_search`: every word of `query` must be in the name, the description or one of the row's tag names; `tags` must all be held and `any_tags` at least one; `places`, `type` and `favorite` narrow it. It finds what the library's own search box finds, best named first, and names in `unknown_tags` any tag name the catalog lacks. A `query` that is a Roblox asset id (`12345`, `rbxassetid://12345` or `http://www.roblox.com/asset/?id=12345`) also finds every row holding that asset, ahead of the rest, each naming where in `holds`: `image`, `sheet`, `frames`, `sound` or `mesh`, or one of those inside `upscaled.`, `unmultiplied.` or a mesh's `texture.`. A mesh sequence is found by frame 1's mesh and a Material by its color frames only. The library's own search box does not search ids, and neither does `library_list`'s `query`. A page comes with one picture of its rows' thumbnails, at most 36 rows, each row naming its `cell` in it, a project drawn from its saved snapshot, a Material from its color slot's first map (else its first slot's), and a mesh sequence from frame 1's mesh (`thumbnails: false` for the rows alone, up to 200 a page; a page where nothing could be drawn comes with no picture); `library_list` answers one with `thumbnails: true`. Look closer at a row with `library_preview`.

## library_search

Best named first: the whole name, then a name starting with the query's first word, then every word in the name, then the rest.

## library_list

A page's thumbnails (`library_list` with `thumbnails: true`; `library_search` unless `thumbnails: false`) come as one picture tiled left to right and top to bottom, `columns` across, each row naming its `cell` and whether it was `drawn`. A sound has no picture, a project shows its saved snapshot, a Material its color slot's first map (else its first slot's), a mesh sequence frame 1's mesh, and a lab export not yet uploaded none; a sheet shows its grid. A page where nothing could be drawn comes with no picture and no cells. `library_preview` looks at one row closely.
