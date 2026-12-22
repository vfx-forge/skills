# Pinning a reference

A `reference` block on an effect file's root names what the effect should look like. Every `effect_preview` in that tree then shows the reference at the same moment (judging.md), until a sync applies the file without the block.

## Cutting frames

Only the stretch the effect plays, at 30 fps, or the clip's own rate when it is lower, and a plate: one frame of the same shot without the effect.

```sh
mkdir -p refs/<name>
ffmpeg -ss <from> -t <seconds> -i clip.mp4 -vf fps=30 refs/<name>/%04d.png
ffmpeg -ss <before> -i clip.mp4 -frames:v 1 refs/<name>/plate.png
```

- One folder of the project holds one numbered run of `.png` or `.jpg` files, four digits or a name before the number (`0001.png`, `frame_12.png`; a bare `012.png` is refused). Nothing else but the plate.
- At most 511 images (17 s at 30 fps), each up to 8 MB.
- Stills that are not from one video are numbered by the moment they stand for: at `fps` 10, 1.5 s in is `0016.png`. A run may skip numbers.
- No `ffmpeg`: ask the user to install it. `yt-dlp -o clip.mp4 <url>` fetches a link.

## The block

```jsonc
"reference": {
  "frames": "refs/portal",       // the folder, from the project folder
  "fps": 30,                     // the rate the frames were cut at
  "start": 0.4,                  // seconds into the cut where the effect begins
  "camera": { "target": [0, 10, 0], "distance": 26, "pitch": 2, "fov": 40 },
  "plate": "plate.png",          // a file name in the folder
  "elements": [
    { "id": "swirl", "proposed": ["a91c07e3.p7", "a91c07e3.p8"], "nodes": ["Portal.Swirl", "Portal.SwirlGlow"] },
    { "id": "rim", "from": 2.08, "to": 5.6, "rect": [0.4, 0.33, 0.2, 0.3] },
    { "id": "sparks", "proposed": ["a91c07e3.p2"], "nodes": ["Portal.Sparks"],
      "rect": [{ "at": 2.08, "rect": [0.3, 0.4, 0.4, 0.22] }, { "at": 2.5, "rect": [0.08, 0.3, 0.84, 0.45] }] }
  ],
  "dropped": { "a91c07e3.p12": "the video player's play button, not the effect" }
}
```

- **`start`:** effect time is clip time less `start`, and clip time counts from the first frame of the folder, not of the video.
- **`camera`:** a camera as `studio_screenshot` takes one, set to the shot's own view. Required once there are `elements`.
- **`plate`:** without one the backdrop is estimated from the frames, and reads partly as effect when it moves or is covered for long.
- **`elements`,** at most 64, are the parts you build and judge one at a time:
  - `id`: 1 to 32 lowercase letters, digits and `_`.
  - `proposed`: analysis ids it stands for. Several merge into one element; an id that two elements name is split between them.
  - `from`, `to` (effect seconds) and `rect` (`[x, y, width, height]` in fractions of the frame from its top left, or keyed over time). Left out, they come from the proposals. An element with no proposal needs all three, and each part of a split its own `rect`.
  - `nodes`: paths from the root's name. A node and everything under it is the element. Without them it reads as not built.
  - `identity`, `shape`, `with`, `version_of`, `waive`: this list is the file's plan too (plan.md), so the file has no `plan` beside it. A version stands at its element's own crop and span unless it gives others, so both get a cell beside one picture.
- **`dropped`:** a proposal or uncovered region that is no element, with why, 8 to 200 bytes.

## The gate

Numbers come once every decision is made. `gate.left` lists what is missing, in previews, `effect_reference`, `effect_lint` and the sync line:

| `why` | Do |
|---|---|
| `needs_lab` | ask the user to open lab.zili.dev in front; if it is, the tab may need its local network access allowed |
| `analyzing` | wait and ask again with `effect_reference` |
| `no_camera` | add `camera` |
| `undecided`, `uncovered` | name the id in an element's `proposed` or in `dropped` |
| `no_crop` | give `from`, `to` and `rect` |
| `stale` | the frames, `fps`, `start` or plate changed, so the ids did too: read `effect_reference` and rename them |
| `no_elements` | add one |

Changing the frames makes every id new, so settle the cut first.

## When frames cannot be read

`reference_unavailable` names the cause: no sync running (start it: only a sync of the file without its block lifts the pin), the folder missing or holding no single numbered run, an image too large or damaged, a plate that is not there, or an old server file (fetch it again: files.md, Starting). Two pinned trees in one preview are refused: preview one at a time.
