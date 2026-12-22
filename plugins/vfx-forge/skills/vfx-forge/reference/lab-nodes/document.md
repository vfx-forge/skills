# A layer project's document

The same on a web and a Studio target. At most 100 ops a call, 16 texture tabs with 64 cards across them, 16 mesh tabs. A graph project's is in graph.md.

`lab_node_read` answers:

```json
{
  "type": "Sprite", "fps": 24, "duration": 1, "frames": 24,
  "source": { "kind": "none" },
  "active": "s1",
  "tabs": [
    {
      "key": "s1", "name": "Texture", "kind": "color", "export": true,
      "entries": [
        { "key": "e1", "stage": "circle", "enabled": true, "props": { "size": 40, "position": [0, 0], "falloff": [[0, 1], { "at": [0.6, 0.8], "out": [0.8, 0.5] }, [1, 0]] } },
        { "key": "e2", "stage": "tint", "enabled": true, "props": { "colour": [1, 0.5, 0], "amount": 100 }, "modifiers": { "amount": [{ "kind": "tween", "from": 0, "to": 100, "duration": 1 }] } }
      ]
    }
  ],
  "project": { "id": "p1", "name": "Fire burst" },
  "unsaved": false,
  "export": { "rendering": false, "row": "r9", "rows": [{ "id": "r8", "type": "flipbook" }, { "id": "r9", "type": "sequence" }] }
}
```

- `type` is Sprite (one sheet), Frames (one image per frame) or Image (one frame, the texture's playhead frame). `frames` is `fps` times `duration`, rounded, at least 1. These are the project clock. Every tab plays at its `fps`; a tab may keep a length of its own, and such a tab answers `timing` (`duration`). Every tab answers its own `frames`.
- A tab is one sheet of the texture. Its `kind` is `color`, `data` or `normal`. Keys are what ops name: `s1` for a tab, `e1` for an entry. Entry keys are unique across all tabs.
- Entries run in order: the first is drawn first and each later one works on what is under it.
- `modifiers` holds each animated prop's modifiers, in the format `animate` takes (see below).
- `orphaned` lists, in order, the props an entry keeps that its node no longer has: what a card kept of a knob a node file renamed or dropped. They still read in `props` (and `modifiers`), but nothing renders from them. Carry a value over to the knob that took its place if you want it, then `set` each orphan to `null`, which clears it and its modifiers. It is left out when there are none, and on a card of a node the library does not name.
- `folded` is true on a card the window shows folded. `lab_node_fold` folds or opens cards by key: how the window looks, not the document, so it is no undo step and saves nothing of the user's first. Fold the ones you are done with.
- The mesh half's tabs come in `mesh_tabs`, and the active one again in `mesh` (mesh.md). The mesh half plays on a clock of its own, `mesh_timing`.
- `project` is the project the document is linked to, if any. `unsaved` is true when the user has work that no project holds.
- To read part of a long document pass `tabs`, `keys` or `props: false`; what it does not hold comes back in `missing`.
- `export` (a Studio target only) follows the last export: `rendering` while it runs, then `rows`.

## Prop values

Each prop's type is in `lab_node_catalog` with the stage's id in `ids`:

| Type | Value |
|---|---|
| `number` | A number within `min` and `max`, whole when `int` is true. |
| `seed` | A whole number from 0 to 9999. |
| `boolean` | true or false. |
| `vector2` | `[x, y]`, each within `min` and `max`. |
| `vector3` | `[x, y, z]`, each within `min` and `max`. A mesh node's alone. |
| `Color3` | `[r, g, b]`, each from 0 to 1. |
| `dropdown` | One of its `options`, by name. |
| `gradient` | A list of stops in time order, each `{ "time", "r", "g", "b", "a" }` from 0 to 1. |
| `stack` | Another tab's key: on a texture stage, a texture tab's picture as an input; on a mesh node, a tab of the half the node reads (`mesh`). The catalog gives that half as `stacks`. |
| `image` | The Image node's picture (`source`): the `image` a `lab_image_import` answered, whole, or `{ "image": "<id>" }` of one another card holds. `not_held`: import it again. `wrong_count`: several pictures on a card whose Type is not Frames. The tab takes the clip's length as its own. |
| `range` | None: no card can set one (`readonly`). |
| `curve` | `"linear"`, `"easeIn"`, `"easeOut"`, `"easeInOut"`, or 2 to 64 points from x 0 to x 1, each `[x, y]` (a corner) or `{ "at": [x, y], "in": [x, y], "out": [x, y] }` (smooth; a handle is where it stands, not an offset). The first has no `in`, the last no `out`. y is the value, 1 at the top. |

`default` is what a card that never set the prop draws; `start` is what a new card gets where the two differ. `null` puts a prop back on its `start`. A name the stage lacks refuses the call and lists the stage's props.

## Edit ops

Applied in order, so a later op sees what the earlier ones did. One bad op refuses the call and nothing changes.

```json
{ "op": "add", "stage": "circle", "tab": "s1", "at": 1, "props": { "size": 40 }, "enabled": true }
```
Adds a stage, starting each prop on its `start`, or its `default` where it has none, under `props`. `tab` defaults to the active tab, `at` (a position from 1; a position past the end is the end) to the end, `enabled` to true. Its key is in the answer's `added`.

```json
{ "op": "add", "stage": "tint", "after": "e1" }
```
`after` puts the card right after the entry it names, in that entry's tab, in place of `at`: give one of the two. A `tab` beside it has to be that entry's.

```json
{ "op": "remove", "key": "e2" }
{ "op": "move", "key": "e2", "at": 1, "tab": "s2" }
{ "op": "set", "key": "e1", "props": { "size": 55, "invert": true, "softness": null } }
{ "op": "enable", "key": "e1", "enabled": false }
```
`move` takes the entry to position `at` in `tab` (default its own), or right `after` another entry, keeping its key and props. `enable` switches a card on or off with `enabled`, the name `add` and `lab_node_read` use; `on`, its old name, is still taken.

```json
{ "op": "add_tab", "name": "Mask", "kind": "data" }
{ "op": "rename_tab", "tab": "s2", "name": "Alpha" }
{ "op": "remove_tab", "tab": "s2" }
```
```json
{ "op": "open_tab", "tab": "s2" }
```
```json
{ "op": "aspect", "tab": "s1", "aspect": "16:9" }
```
`aspect` is one of 1:1, 16:9, 2:1, 4:1, 8:1, 9:16, 1:2, 1:4, 1:8. A sprite sheet and a Material need a square tab; Frames takes any.

```json
{ "op": "tiling", "tab": "s1", "tiling": "Both" }
{ "op": "tiling", "tab": "s1", "tiling": "Sphere", "from": 0, "to": 90, "sweep": 360 }
```
`tiling` (Off, Both, Horizontal, Vertical, Sphere) makes every card in the tab that can wrap draw a picture whose opposite edges meet: Vertical for a beam or trail, Sphere for a sphere's unwrap, where `from`, `to` and `sweep` are the band's latitudes and longitudes in degrees.

A new tab's key is in the answer's `tabs`. The last tab cannot be removed. Adding a tab does not make it the active one; `open_tab` does, the way clicking it in the window would, and is one step in the lab's undo history like any other op.

## Building with tabs

A stage with a `stack` prop reads another tab's picture:

| Stage | Reads a tab as |
|---|---|
| Input (`Source`) | A layer, blended over what is under it like any other. |
| Dissolve (`Map`, Source set to Tab) | What eats the image away, darkest first. |
| Mask (`Map`, Source set to Tab) | Where the image is kept, by brightness or coverage. |
| Scatter (`Source`, Shape set to Tab) | The shape it scatters. |
| Directional Blur (`Guide`, Source set to Tab) | The field it smears along. |

- Build each part (the shape, its erosion map, a ring) on a short tab named for what it makes, and one tab that puts them together. The user can follow it, and each part renders alone with `tab`.
- `add_tab` answers the new keys: the next free `s2`, `s3`, so ops later in the same call can name them.
- A tab may read a tab that reads another, never itself.
- A tab read through a `stack` prop is drawn at the reading tab's size and shape, and sampled at the reader's second, repeating over its own length.

```json
{ "op": "settings", "type": "Frames", "fps": 30, "duration": 2 }
```
`type` is Sprite, Frames or Image.
`fps` is a whole number from 1 to 60, `duration` 0.05 to 60 seconds. `settings` sets the texture half's, the project clock; `timing` sets either half's, each left as it is when not given:

```json
{ "op": "timing", "half": "texture", "fps": 30, "duration": 2 }
```

A texture tab can keep a length of its own, for a loop shorter or longer than the rest (a 0.5 s noise loop beside a 2 s flash). Every tab plays at the project's `fps`; only the length is the tab's. `timing` with `tab` sets that tab's `duration`, starting from the project's, and `inherit` puts it back on the project's length. A tab takes no `fps`:

```json
{ "op": "timing", "half": "texture", "tab": "s2", "duration": 0.5 }
{ "op": "timing", "half": "texture", "tab": "s2", "inherit": true }
```

A Material or Texture card plays its maps over the length of the tab it shows.

## Animating

A prop changes over the clip through its modifiers. Every stage in the catalog is still on its own; modifiers are what make the frames differ.

```json
{ "op": "animate", "key": "e1", "props": {
  "rotation": [{ "kind": "tween", "from": 0, "to": 360, "duration": 1 }],
  "size": [{ "kind": "delay", "wait": 0.25 }, { "kind": "tween", "to": 80, "duration": 0.5, "curve": "easeOut" }],
  "scale": null
} }
```

Each named prop's list replaces the modifiers it had; `null` or `[]` takes them away. Entries play one after another from the clip's first frame, and past the last one's end the value holds.

- `tween`: `to`, optional `from`, optional `duration` (seconds, or a percentage of the clip as a string, `"25%"`; without one it runs for the rest of the clip), optional `curve` (`"linear"`, `"easeIn"`, `"easeOut"`, `"easeInOut"`, or points as `[x, y]`, x from 0 to 1 in order), optional `fps` (a number: the tween moves in steps at that rate). Without `from` it starts from the prop's own value, or where the entry before it left off.
- `delay`: `wait` before the next entry, seconds or a percentage of the clip.
- `randomizer`: `from`, `to`, optional `weight` (a curve), optional `duration`. It draws once per clip, so a re-render draws the same value.

Endpoints are values of the prop's own type and held to its bounds: a `number` or `seed` within `min` and `max` (whole when the prop is), a `vector2` as `[x, y]`, a `Color3` as `[r, g, b]` from 0 to 1. A `curve` or `gradient` prop is animated in Studio's editors only; it reads back as `[{ "kind": "unsupported", "text": "..." }]`, and so does any entry the format cannot say. A `boolean`, `dropdown`, `stack` or `vector3` prop takes no modifiers.

The clip is `duration` seconds at `fps`, the tab's own when it keeps one: render frames across it (or `times`) to see the animation.

The answer is `{ "added": ["e3"], "tabs": ["s2"], "saved": { "id": "p4", "name": "Untitled project" } }`; `saved` is there only when the user's work was saved first (saving.md).
