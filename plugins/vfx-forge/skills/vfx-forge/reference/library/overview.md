# The asset library

The textures, flipbooks, meshes and sounds the user keeps in Studio, sorted into places, folders and tags. The tools go through the plugin and need no Lab tab.

| Looking for | Page |
|---|---|
| A row's fields, what a preview shows | assets.md |
| `library_apply`: what goes on what, and what it writes | applying.md |
| `library_edit`: names, folders, tags, settings, merge | organizing.md |
| Adding assets: ids, sheets, the selection, a scan | importing.md |
| Uploading a temporary row | uploads.md |

## Finding a texture fast

Pictures are slow and Studio draws them one page at a time: a second picture call waits behind the first, and the wait counts against its own time (60 seconds for a list or search, 120 for a preview). Send them one after another. Names cost nothing.

1. **Names.** `library_search` with one or two words, a `type` and `thumbnails: false`. When the user names a folder or a pack, search that name: `folders` answers up to 20 folders whose name holds it (`folders_cut` counts the rest: add a word), and `folder` with its id then searches inside, subfolders included, with or without a query.
2. **One page of pictures,** up to 36 rows: the same search with thumbnails, or `library_preview` with `assets`, the ids you picked by name. A smaller `size` is faster; `maxSide` is not.
3. **`library_preview`** with `id` for the last two or three.

- `library_search` wants every word of the query in the row's name, description or tags. An empty answer usually means one word too many. A Roblox asset id finds every row that holds it. `unknown_tags` names a tag that does not exist.
- `library_list` browses: `folder` is that folder's own rows only, without its subfolders, and `query` is one piece of text, not words. 50 rows a page (up to 200, or 36 with thumbnails). `size: 1` once gives the folder tree and the tags; `catalogs: false` leaves them out after that.
- `cursor` is the `next` a page answered.
- A search refused `plugin_old` for `folder`, or answered with a line saying folder names were not searched: find the folder in `library_list`'s `folders` and list it and its subfolders by `parent`.
- Thumbnails need no permission; `library_preview` needs `screenshots`.

## The shared packs

Where `library_search` lists `from`, `from: "resources"` searches the shared Resources packs, with no Studio and no permission. It answers textures and flipbooks as rows without pictures.

- **By `role`,** what the texture shows. A hit has three: `impact` (sharp, uneven spikes or shards), `flash` (a bright filled middle) and `shockwave` (round and even, open in the middle; `ring` holds more of them). Or by `query`, `traits`, `type`, or `like` with the asset id of one that is near.
- **`for: "beam_or_trail"`** for what lies along a strip. Without it the answer is particles.
- `person: "approved"` stands first. A row without `person` carries no verdict here; `unchecked` after a role is a guess.
- **Look before choosing:** `library_preview` with `from: "resources"` and up to 6 `assets`.
- The `asset` id goes straight into a texture value. `folder`, `tags`, `places` and `favorite` are the user's own library's and are refused here.

## What it holds

- **Places:** `textures` (textures, flipbooks, Materials), `meshes` (meshes and mesh sequences), `sounds`, `models`, `projects`, and `animations` while it holds any. A row's type picks its place. Resources is searched apart (The shared packs, above). Packs and Shared in the user's window are not reached here: the user imports from them.
- **Folders** sit in one place. **Tags** are names shared by all places.
- **Temporary rows** (`temporary: true`) are not on Roblox yet: a lab export, or a file the user imported. They are lost or go blank after the session unless uploaded.

## Refusals

| Code | Do |
|---|---|
| `loading`, `unavailable`, `not_ready` | call again in a moment |
| `timeout` | the picture is still being drawn: wait a little, then send one call alone, with a smaller page |
| `busy` | a prompt is open, the row is uploading, the place is running, or more than 10 calls came in a second |
| `bad_request` | nothing was written; the message names each problem by op or item |
| `not_applicable` | that kind of row does not go onto those targets (applying.md) |
| `not_uploaded` | its frames, sequence or Material go on only by asset id: upload it. One this Studio no longer holds has to be exported again |
| `failed` | a mesh that would not load, or data the cloud holds no copy of: export it again |
| `not_temporary` | it is already uploaded |
| `not_agent_export` | only exports you made this session can be deleted or replaced |
| `not_agreed`, `not_started` | uploads.md |
| `too_large` | fewer rows, or `catalogs: false` |
