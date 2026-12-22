# Seeing it: lab_node_render

```json
{ "tab": "s1", "frames": [0, 3, 6, 9, 12, 15], "backdrop": "alpha" }
```

A texture tab needs `frames` (indices from 0; `[0]` for a still) or `times` (seconds), exactly one, at most 16. `size` is each frame's long side, 64 to 512, default 256. Without `tab` it draws the open one; a part renders alone without being opened. The web Lab has to be open and in front. A graph project takes `lab_graph_render` with `output` or `node` (graph.md), a mesh tab `frame` and `preview` (below).

- **`backdrop`:** `dark` (default) for white and light textures, `light` for dark ones, `checker` to see through it, `alpha` for coverage alone, the clearest read of a shape and its edges. Never add a stage just to see a texture against something.
- A frame with `drawn: false` says why in `problem`; a card that does not compile names its error.

## Footprint

Each frame answers how it fills its cell. An emitter's Size and Brightness are tuned to that, so match it before the shape.

| Field | Means |
|---|---|
| `covered` | share of pixels above half presence |
| `box` | the shape's width and height as shares of the frame |
| `pieces` | separate patches, specks left out |
| `value` | mean brightness of covered pixels |
| `detail`, `grain` | how busy the edges are; above 0.5 they stand upright, below they lie flat |

## Comparing, on a Studio target

`lab_target` with `editor: "plugin"` first: Studio reads the pixels, and draws the document the user has open there. On a web project, look at both pictures yourself, or name the output on the effect's emitter and `effect_preview` it (reference/effects/file-textures.md).

**`compare`:** `{ "id": "<row>" }` or `{ "asset": 123, "columns": 4, "rows": 4 }`. Each frame lies beside the target's at the same point of the clip: `match` (pixel for pixel), `overlap`, `layout` (where the mass sits), `stats` (how near the footprints are). Judge noise, fire and smoke by `stats` and `layout`, shapes by `match`. Needs `screenshots` and a square tab.

**`reference`,** one of:

- `{ "tree": "Workspace.Portal", "element": "swirl", "at": [2.5] }`: an element of a pinned reference, at its peak when `at` is left out;
- `{ "tree", "rect": [x, y, width, height], "at" }`: a part of its frame;
- `{ "path": "refs/flap/", "cycle": [3, 14] }`: a folder of numbered frames in the folder `effect_sync` serves, `cycle` naming one loop by frame numbers from 1;
- `{ "path": "refs/flap.png", "grid": [4, 3] }`: a sheet.

Each frame lies beside the reference at the same point of the clip, with `numbers` for both. They are read over the `backdrop`, so pick the one nearest the reference's own background.

## A mesh tab

`{ "tab": "m1", "frame": 1, "preview": "checker" }` draws it from four sides with its triangle count. `frame` counts from 1 on the mesh half's clock. It takes no `frames`, `times`, `size` or `backdrop`.

- `checker` (default) shows how the UVs run, `flat` the shape alone, `material` what it wears. `wireframe: true` draws every edge.
- On a web target `material` always draws the maps flat, whatever the `wait`: judge them on their own tabs. On a Studio target read `stale` and `note`: a map named there is from before the last edit or never came, so render again with a longer `wait` (seconds, up to 90).
- Glass shows only in the world. Ask the user to look when it matters.
