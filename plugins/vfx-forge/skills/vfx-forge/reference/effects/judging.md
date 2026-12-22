# Previews beside a reference

What a pinned `effect_preview`, its `motion` form and `effect_reference` answer. Making the block: reference-block.md. How to use the numbers to match a video: crafting-forge-vfx, reference-match.md.

## The picture

1. **Context pairs,** at most 4: the reference frame on the left, the whole build on the right, cut to one view. The block's `camera` takes them unless the call gives its own; a camera of yours and `solo` apply to these pairs only. `frames[i].reference` names the frame, or `missing` when none is within half a frame.
2. **Cells,** at most 8: the reference's crop of an element beside the build's same crop, that element's nodes alone. While the gate is closed, each undecided proposal and uncovered region gets one instead, with everything playing.

`elements: ["disk", { "id": "halo", "at": [2.5, 4] }]` picks the cells. Without it the file's elements come in the order that needs work most: unbuilt or adding nothing, then changed since their last cell, then those whose nodes help the match least. `order` says how they were ordered.

A cell is at the element's `peak`: its proposal's peak when it names exactly one, else the middle of its `from` and `to`; or at the time in `at` nearest that. `panel` says what the build side shows: `alone`, `all` (time ran out, `late`) or `plate` (no nodes yet). `cut_from_view: true` means the cell was cut from the whole view instead of shot close, so it is softer. `with_host` names what else is drawn because the element's nodes sit inside it.

## The numbers

They come from the Lab tab, once the gate is open. `numbers_cover` says it: they describe the **whole crop with everything playing**, not the element alone.

| Field | Means |
|---|---|
| `present.drawn` | share of the crop the element's nodes change against the empty background |
| `present.adds` | share of the crop's light lost when the element is hidden: near 0 it adds nothing, negative it darkens |
| `match.hidden_drop` | how far the crop's likeness to the reference falls without the element: larger is better |
| `match.delta` | how far the likeness moved since the element's last cell at the same reference frame; null on a first cell |
| `mismatch` | the largest `difference` between the two sides' `numbers` (0 to 1), which `number` it is, and its `change` since that last cell: below 0 is closer. It needs no model, so it is there while `match` is null |
| `weak: "dominated"` | the element alone makes under a tenth of the crop's light, so judge it by eye or crop it tighter. A layer buried under others can add 0.03 and not be weak |
| `numbers.reference`, `.build` | `brightness_p50`, `brightness_p90` (0 to 100), `saturation_p50`, `black_pct`, `white_pct`, `size` (fractions of the crop), `edge_softness`, `pieces` (count, length, width, elongation) |

- The effect's pixels are told from the background by how far they are from the `plate`, with the crop's middle value taken as background: keep the effect under half of each crop.
- `match.delta` moves with any cell in between, a `motion` call's included. Preview, edit, and preview the same moment.
- Whole-frame pairs carry no numbers.
- An element without a cell in this call carries its `last` one, with `ago` in seconds.
- `changed: true` means its nodes were edited since its last cell; `unpreviewed_change` in lint clears when a cell of it is drawn in time.

## When numbers are missing

| Answer | Means |
|---|---|
| `gate.open: false` | decisions are left; `left` names them (reference-block.md, The gate) |
| `lab.why: "no_engine"` | no Lab tab is open |
| `match_loading` | the model is loading: only `match` is null, and it clears by itself |
| `match_failed` | only `match` is null until the user reloads the Lab tab |
| `engine_asleep`, `blocked`, `unreachable`, `timeout` | bring the tab to the front; `blocked`: the user has to allow the tab's local network access |
| `captures_unavailable` | why Studio's captures did not reach the sync server: `old_server` and `binary_body` want a current server file (files.md, Starting), `held_max` and `deadline` fewer cells |
| `notes` | what ran out of time: fewer moments, a shorter `warmup` or fewer elements make room |

## Motion

`motion: { at, span, elements, about }` instead of `at`. The picture is the reference and the build at `at`, and under each a map of where it changes over `span` (0.1 to 2.5 s, default 2; from a third of a second up), black for still to pale yellow for most. `change` holds both means. It is missing when too few pictures came to compare, which is not stillness: ask again.

On a pinned root each listed element (up to 8) also gets `reference` and `build`:

- `radial: { sign, share }`: `in` or `out`, with the share of moving pixels that agree. The most reliable.
- `direction`: degrees, 0 right and 90 up the screen; null when the pieces cancel out.
- `turn: { sign, share }`: `cw` or `ccw` on screen, only when two thirds agree.
- `along_length`: 0 for a streak flying along its length, 90 across it.
- `too_fast`: the share of pieces that jumped too far to follow. High means the numbers describe only the slow ones.
- `speed_ratio`: the build's speed over the reference's. The only speed worth reading, since a compressed clip reads slow.

`about: "anchor"` reads in, out and turning about the root's first part or attachment instead of each crop's center. An element with no motion is in `missing` with why. A flash that swells in place answers null everywhere. Cut the reference at 24 fps or more.

## effect_reference

`{ target }`: any path in a pinned tree. Nothing plays, and it never waits.

- `analysis.state`: `done`, `analyzing` (`frames_done` of `frames`), `none`, or `needs_lab` (open lab.zili.dev; a refused tab reads this for 30 s).
- `proposals`: regions that change, each `{ id, crop, from, to, peak }`. They are regions, not a list of the effect's parts.
- `uncovered`: regions no element covers, names or drops. `coverage.limit` says what it cannot see: `inside_boxes` always, so an empty list never means yours is complete.
- `elements` as resolved, and `gate`.
- `parts`: what changes when, as a hint. Nothing can name one.
- The picture: every proposal's and uncovered region's crop at its peak, all at one scale, then the strip of `parts`.
- `shed` names what was left out to fit; `too_large` means only the gate and the spans came: settle what the gate names and read again.
