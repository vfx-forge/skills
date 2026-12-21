# Matching a reference

Read this whenever the user gives a reference: a video, frames, a picture, or an effect in a place you may not read. Make the effect look like it, not only share its idea. The pinned tools enforce the loop below: they find the reference's elements, hold back every number until each is decided, and order each preview's elements by what is most wrong.

## Pin

1. **Open a Lab tab** (lab.zili.dev, signed in): the analysis and every number run there. A gate that says `needs_lab` has none connected.
2. **Cut the frames** of only the stretch the effect plays, at 30 fps or the clip's own rate when lower, and a plate from just before it (vfx-forge skill, reference/effects/files.md, Reference). Look at them as you cut them.
3. **Write the block** on the root of `<Name>.fx.json`: `frames`, `fps`, `start`, `plate` and a `camera` at the shot's own view. Every preview of the tree then pairs the build with its frame; leave `camera` out of previews so `camera_matched` stays true.
4. **Build a `Stage`** matching the reference's backdrop (sky, ground, lighting, ClockTime) beside the root, never inside it, and out of `targets`.

## Inventory

Before any layer value, look at the frames yourself:
- **The identity traits:** the 2 or 3 things a viewer would name the effect by. Build those first, in full. A build that would pass for a generic effect in the same colors is missing one.
- **Light and ink at the peak:** which parts brighten the scene and which darken it (dark smoke, inked rims, shadows). Ink is easy to miss and often what makes it read.
- **What is not a particle:** camera shake, an FOV punch, light on the ground, a hit-stop, an impact frame. Each is an element (`primitives.md`).
- **Each element:** how it is drawn (card, mesh, beam, bolt), its colors at core and edge, its size against the subject, flat or camera-facing, bright or inked, what it does over time, and, from a 2x crop at its peak, its smallest detail and tone count. Build textures and sizes to that detail scale: it does the most for a close match.

## The element loop

Once, before the first layer value:

1. **Read `effect_reference`** once `analysis.state` is `done`: proposals, uncovered regions, `coverage.limit` and the parts' strip.
2. **Decide every proposal and uncovered region** in one save: in an element's `proposed` (several ids merge; one id in two elements splits, each with its own `rect`), or in `dropped` with what it is.
3. **Add what no element names.** `uncovered` checks boxes only (`inside_boxes`): specks falling into a core or rocks orbiting in a disk never show there. Every part in the strip, every moving patch of the reference's change map and every inventory item no element names becomes an element with `from`, `to` and `rect`.
4. **Map nodes:** an element's `nodes` are the hosts that build it and nothing else (never the shared phase Attachment), so its cell shows it alone. One not built yet has no `nodes` and reads absent.
5. **Build every element,** or report it as left out and why; never swap one for a simpler one without saying so.

Then passes, until two in a row raise no element's `match.delta`, or the time is gone:

1. **The preview's `order` is the work order:** absent elements first, then changed, then by `hidden_drop`. An order of `no nodes, changed, file order` means no Lab tab answered or the gate is closed: fix that first. The top three are this pass's targets, however small or late; everything below them is the keep list. Every identity element gets a pass of its own.
2. **Fix each target from its cell:** its `numbers` (`size` in fractions of the frame, `brightness_p50`, `white_pct`, `edge_softness`, `pieces`), its `lint` line, and its picture judged by the reference panel, not your notes.
3. **Try 2 to 4 versions** of each identity element and of any element a pass failed on, against the same moment, differing in approach (texture or footprint, sheet or static, cards or mesh or beam, one layer or a light and dark pair) or in a key value by 30% or more. Keep the closest. When a trait fails the same way twice, change its approach, not its numbers.
4. **Fix or waive every open lint finding in the same save.** Waive only where the reference needs the look, with what it shows: `"waive": { "even_lifetime": "a strobe: every flash lives one frame" }`. Never change a value only to clear a check, and take a waiver out when a preview proves it wrong.
5. **Preview the targets** with `elements` naming them at their last cells' moments, so `match.delta` compares. Revert or retry a fix whose `delta` did not rise, and recheck the keep list in the context pairs.
6. **Check motion at the hold** (fully formed and moving): `effect_preview` with `motion: { at, span, elements }`, a call of its own. Signs first: `radial.sign` and `turn.sign` must match the reference's, or flip the direction (In or Out, the sign of RotSpeed or an orbit). Then divide the element's Speed, RotSpeed and orbit speeds by `speed_ratio`; never read an absolute speed off frames (a compressed reference reads 1.3 to 2 times slow). A still build gets the reference's signs and `direction` first; a still reference means the build should stop; a high `too_fast` means judge the fast pieces by eye.
7. **Past about half way, remove before you add.** Ask of every frame: does anything read as a card, a box, a copy or a pixel? Fix that first.

**The instrument is the numbers, never a score.** Read the paired `numbers`, `match.delta` and the motion signs, not your own rating: a score you chase drifts brighter, denser and more saturated. When the run allows, a fresh subagent that sees only the pairs and the identity traits can name the trait furthest off; check its answer in the numbers.

| Thought | Reality |
|---|---|
| "`uncovered` is empty, so every piece is named" | It checks boxes only. Read the strip and the change map. |
| "The top element is small or late; I'll build it at the end" | It is first because it is missing: this pass's first target. |
| "A range clears `even_lifetime`" | On a strobe that is a waiver with its reason. |
| "This pass looks better overall" | Only a raised `match.delta` and a kept keep list say so. |

## What frames hide

A build from frames alone gets a dense realistic effect's beats right and misses these patterns:

- **Density:** up to about 150 emitters and 2,400 particles a hit, most layers faint and invisible alone. Expect several layers per element. Nearly all emit at time 0, timing in the curves.
- **Fire is many small licks, not one mass:** about ten layers of 4x4 or 8x8 lick or puff flipbooks (frames about a quarter of the cell), 15 to 45 particles each, Size 50 to 100 for a 100-stud blast, Speed 190 to 560 with Drag 2 to 9. Each runs orange to near black over its life at LightEmission -0.5 to -2.6, so the top goes dark by itself and hands off into smoke; a separate dark layer over the fire reads as a dome.
- **Saturated color against a bright sky** is LightEmission -0.3 to -10 with Brightness 3 to 155, about 30 for most, on licks, dots, specs and debris; Brightness 1 to 6 at LightEmission 0 or above washes to cream.
- **Sparks that reach the frame edge are fast:** two to four dot layers of 150 to 200 particles, Speed 500 to 1,600 with Drag 5 to 20, ZOffset 27 to 37 over the fire.
- **The floor is dozens of faint flat layers** (rings, crescents, cracks, wind slashes, dust) at 100 to 280 studs, life 0.25 to 1 s, LightEmission 0.3 to 1 at Brightness 0.1 to 1.5, rarely more opaque than Transparency 0.4.
- **The smoke tail is many faint, long, lit particles:** 8x8 smoke sheets, 25 to 35 particles a layer, lives of 4 to 20 s, Transparency never below about 0.92, and here, unlike the Look rules' LightInfluence 0, LightInfluence 1 so the sky lights them gray.
- **Textures are plain and their footprint sets the numbers:** grayscale, simple, mostly 512 px or less, filling little of their cells (dots 1%, rings 3%, licks 5%, smoke 7%, glows 10%). Fuller textures on the same numbers read as white balls and a slab: scale Size by the ratio of the footprints' widths and lower Brightness for a fuller one.

## Preview limits

- A served sheet cell is 1024 / grid px. A particle wider on screen than its cell goes soft: use 2x2 or one frame for large near layers.
- `effect_preview` cannot render past the duration it reports. For a long clip, render 4 to 8 frames a call; 16 at maxSide 2048 can time out and slow the calls after it.
