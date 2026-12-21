# Importing assets you own

Import only assets the user owns or has the rights to use. Trust what the user tells you about ownership; when they have not said, ask before importing.

## Sources

| Source | How |
|---|---|
| The Studio selection | `{ "selection": true }` imports every asset in what the user has selected. |
| Instances in the place | `{ "paths": ["Workspace.Fx.Emitter", "StarterGui.Hud.Icon"] }` imports the assets those instances use. |
| An asset id | `{ "texture": 123 }`, `{ "sound": 123 }`, `{ "mesh": 123 }`. |
| A frame list | `{ "frames": [101, 102, 103], "fps": 24 }`, the ids in play order. |
| A sprite sheet | `{ "sheet": 123, "columns": 8, "rows": 8, "fps": 30 }`. |
| Studio's interface (CoreGui and PluginGuiService) | `library_scan` with `sources: ["core_gui", "plugin_guis"]`, then import the ids it reports. |

Imports carry kind tags: a row lands with the library's catalog kind records that fit it ("particle flipbook" for a sheet, "frame flipbook" for frames, a mesh sequence's own, and so on), beside any `tags` the item names. The user may rename them (read `library_list`'s `tags`).

Every item but `selection` and `paths` takes an optional `name`; every item takes `folder` (a folder's id) and `tags` (names). A `paths` item reaches the place only; for CoreGui and PluginGuiService, scan and import by id.

`selection` and `paths` take what these instances use:

- A ParticleEmitter or a ParticleEmitter2D (its `TextureContent` read as the texture, its `Blend` as `LightEmission`): a flipbook row holding its sheet when its `FlipbookLayout` cuts the image into a grid, with the grid, `FlipbookMode`, framerate and start random it plays with (a OneShot sheet's rate is read off its `Lifetime`, which the sheet plays over), else its texture. Either carries `LightEmission` and `Brightness` when they differ from a new emitter's. Applying the row onto a new emitter plays the same.
- A Beam or a Trail: its texture, or a Beam's frame flipbook when it plays one.
- A Decal or a Texture: its texture, or its frame flipbook when it plays one.
- A mesh effect (its Model) or a forge mesh's template (the part its pieces copy): one `sequence` row for the frames it plays and one `material` row for the Material it wears, rather than a mesh row a frame.
- A MeshPart or a SpecialMesh: two rows, a mesh row for its mesh and a separate texture row for its texture when it has one.
- A Sound or an AudioPlayer: a sound row.

An ImageLabel or an ImageButton is not taken by `selection` or `paths`: scan it, and import the `image` id the scan reports as a `texture` item, or what it plays as a `frames` or `sheet` item (below).

## Scanning

`library_scan` walks `sources` (`place`, `core_gui`, `plugin_guis`; default `place`), optionally only `under` one path, for `types` (`images`, `sounds`, `meshes`; default all), and answers at most 500 elements:

```json
{
  "elements": [
    { "path": "CoreGui.Toolbar.Icon", "class": "ImageLabel", "image": 555, "offset": [0, 0], "size": [0, 0], "visible": true },
    { "path": "Workspace.Fx.Embers", "class": "ParticleEmitter", "image": 444, "columns": 4, "rows": 4, "mode": "Loop" },
    { "path": "Workspace.Rock", "class": "MeshPart", "mesh": 777, "texture": 778 },
    { "path": "Workspace.Ambience", "class": "Sound", "sound": 999 }
  ],
  "total": 3,
  "truncated": false
}
```

`images` covers ParticleEmitters, ParticleEmitter2Ds, Beams and Trails too. An emitter that plays a sprite sheet carries its `columns`, `rows` and `mode`; import it by its path to keep its rate and lighting with it. A mesh effect's frames show as meshes one by one: import the effect by its path for the one sequence row.

`truncated` is true when there were more than were answered; scan again `under` a narrower path. `under` has to lie inside the `sources` asked for: to scan under a CoreGui path, name `core_gui` in `sources` too.

VFX Forge's own interface carries the `VFXForgeUI` attribute on its roots, and the scan never answers anything under one.

## Recovering flipbooks from ImageLabels and ImageButtons

Interfaces often animate an image element in one of two ways, and each is a flipbook you can import.

- **A frame sequence** swaps the element's `Image` from one asset to the next. The ids in the order they appear are the frames, the swaps per second are the rate, and a return to the first id after the others means it loops.
- **A sprite sheet** keeps one `Image` and moves `ImageRectOffset` over it, with a fixed `ImageRectSize`. The sheet's size divided by `ImageRectSize` is the grid (columns across, rows down), the distinct offsets in the order seen are its frames, and the steps per second are its rate.

`watch_seconds` (up to 10) watches every visible ImageLabel and ImageButton the scan found, every frame, for that long, and answers what each one did under `watched`. Elements that did not change are left out. At most 100 elements are read out (`watched_truncated` says more changed), and each holds at most 64 ids or offsets (its `read.truncated` says it went on past them). Make sure the animation is playing while you watch: ask the user to open the widget or start the effect first.

### A sequence

```json
{ "path": "PluginGuiService.Loader.Spinner", "read": { "kind": "sequence", "ids": [201, 202, 203, 204], "fps": 12, "loops": true } }
```

becomes the import item

```json
{ "frames": [201, 202, 203, 204], "fps": 12, "name": "Spinner" }
```

### A sheet

```json
{ "path": "CoreGui.Hud.Flame", "read": { "kind": "sheet", "image": 301, "cell": [128, 128], "offsets": [[0, 0], [128, 0], [256, 0], [384, 0], [0, 128]], "fps": 20, "columns": 4, "rows": 4 } }
```

becomes the import item

```json
{ "sheet": 301, "columns": 4, "rows": 4, "fps": 20, "name": "Flame" }
```

`columns` and `rows` are present when the sheet's image could be loaded to measure. When they are missing, work them out from the offsets: the largest x offset over `cell`'s width, plus one, is the columns, and the same down for rows. Then `library_preview` the new row and check that the grid lines fall between the frames; fix a wrong grid with a `library_edit` `flipbook` op.

A watch that saw an element step only once or twice is not enough to tell a rate; watch for longer.

## What an import answers

```json
{ "items": [{ "added": ["a1b2"], "skipped": 0 }, { "added": [], "skipped": 1, "held": [{ "id": "e5f6", "name": "Fire burst" }] }] }
```

One entry per item, in order: the ids of the rows it added, how many it skipped because the library already held them, and in `held` the rows that hold them, each once, by `id` and `name`: use that id as you would a new row's. A row held under another name is still the same asset. Every item is checked, and every path found, before any lands: a bad item refuses the whole call as `bad_request`, and a path that names nothing as `not_found`.

A large import (a selection or paths holding thousands of assets) is classified and added a little at a time over several frames, so Studio stays responsive; the call answers once every row has landed. The whole call is one step in the library's own undo history, "Agent import", unless the user changed the library while it ran, which leaves the rest of the import in a step of its own after theirs.

An answer has room for about 4,500 ids. Past that, an item's `added` is cut short, the item says how many ids it left out in `more`, and the answer carries `"truncated": true`; `held` goes in after every item's `added`, and is cut the same way, counted in `held_more`:

```json
{ "items": [{ "added": ["a1b2", "c3d4"], "skipped": 3, "more": 1200 }], "truncated": true }
```

Every row was still added. To find the ones left out, import into a folder of their own (`folder`) and list it with `library_list`, or tag them (`tags`) and search for the tag.
