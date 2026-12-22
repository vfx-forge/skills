# Matching a reference

For a video, frames or a picture the effect has to look like. The build loop in `SKILL.md` sets the pace; this page is how to pin the reference, take it apart, and read the numbers beside it.

## Pin it

1. A Lab tab (lab.zili.dev, signed in, not Safari) runs the analysis and the numbers. Without one, `gate` says `needs_lab`: tell the user what to open and write the element list meanwhile.
2. Cut the frames of only the stretch the effect plays, at 30 fps or the clip's own lower rate, and a plate from just before it (vfx-forge skill, reference/effects/reference-block.md, Cutting frames). Look at them as you cut, with 2x crops of each part at its peak.
3. Write the `reference` block on the root of the effect file (`frames`, `fps`, `start`, `plate`, `camera` at the shot's own view) with no layers yet, and save.
4. Build a `Stage` like the reference's backdrop (sky, ground, lighting, ClockTime) beside the root, never inside it, and leave it out of `targets`. Sky, light and ClockTime are the user's `Lighting`: write the old values in the notes file before you change them, and put them back for the finish views and for good.

## Take it apart

The analysis proposes regions that change, not parts: the list is yours. Write it from the frames:

- **Identity traits:** what a viewer would name the effect by. A build that would pass for a generic effect in the same colors is missing one.
- **Form in space:** a frame is one view of a thing with depth. For whatever stays longer than about half a second, write its parts and the plane or volume each fills, what each passes in front of and behind, and what a player sees from the side and above. One shape in the frame is often two parts overlapping. A part that lines up only after an offset, a squash or a roll toward the camera lies in another plane than you think.
- **Light and ink:** which parts brighten the scene and which darken it. Dark smoke, inked rims and shadows are easy to miss and often what makes it read.
- **What is not a layer:** camera shake, an FOV punch, light on the ground, a hit-stop, an impact frame.
- **Each element:** its outline (torn, soft or a clean curve, and what crosses it), colors at edge and core, the edge's being the one to type (`color.md`), size against the subject, flat or camera-facing, what it does over time, its smallest detail and how many tones it has.

Then, in one save: decide every proposal and uncovered region `effect_reference` lists (in an element's `proposed`, or in `dropped` with what it is), add an element with `from`, `to` and `rect` for what no box shows (`uncovered` checks boxes only, never what sits inside one), and list identity elements first, since unbuilt ones come back in file order. An open gate means every region is decided, not that the list is complete.

## Rebuild it, one element at a time

1. **Name its 1 to 3 main elements,** what is left when everything small is hidden.
2. **For each, write what the frames show:** a picture of a thing or a solid, how many sizes and how large against the body, see-through or not, does its picture change while it lives, is it hard, soft or torn, how fast does it leave and stop. Its picture changes and its outline stays (a ball whose skin moves): try one sprite with an animated sheet first (`library_search`, `sphere` and `orb`, `type: "flipbook"`); a solid ball may sit inside it.
3. **Pick its picture beside the reference,** with the calls in `SKILL.md`, Textures: by what it is as well as by role, 20 or more seen, the best two each next to the same crop of the frame. Compare outline, holes, edge and detail size. No setting repairs the wrong picture.
4. **Build that one element alone,** step 4 of the build loop for it, the crop beside the picture. Only when its line says "none" comes the next one.
5. **Then the small things that are in the frames,** and nothing else: no ring, crack, flash or sparkle because such effects usually have one.

## Compare two versions

Give each version its own element: `disk`, and `disk_b` with `"version_of": "disk"` and its own `nodes`, which takes the crop and span of `disk`. One `effect_preview` with `elements: ["disk", "disk_b"]` draws each alone beside the same crop. Judge by the pictures, since the numbers include both. Then delete the loser and its element.

For the view from the side, pass a `camera` of your own, turned 90 degrees, with `solo` on the element. The element cells keep the block's camera. Otherwise leave `camera` out, so the pairs match.

## Read the numbers

Field by field: vfx-forge skill, reference/effects/judging.md. What misleads:

- `numbers` measure the whole crop with everything playing, though the picture beside them shows the element alone. Read `present.adds` first: near 0 they describe the other layers.
- A dark element has a negative `adds`. That is working ink, not a missing layer.
- Keep background in every `rect`: past half of the crop, `drawn`, `pieces` and `edge_softness` stop meaning the element.
- `match.delta` compares with the element's very last cell. Preview one moment, edit, preview the same moment with nothing between. Particles draw anew each play, so preview once twice without an edit: a change inside that spread is noise.

A change is kept when `match.delta` rose; without `match`, when `mismatch.change` is below 0 and the pair looks closer (say so in the report). A score chased alone drifts brighter and denser: the identity traits decide a tie.

**Motion,** once the whole is up: `effect_preview` with `motion: { at, span, elements }` at the hold. Fix a direction when both sides answer with a high `share` and opposite signs, then divide the element's speeds by `speed_ratio`. A slow turn: two stills 0.5 s apart.

**Past half way, remove before you add.** If something reads as a card, a box, a copy or a pixel, fix that first.

## Limits

- A served sheet cell is 1024 / grid pixels. A particle wider on screen than its cell goes soft: use 2x2 or one image for large near layers.
- Preview a long clip 4 to 8 frames a call; 16 at `maxSide` 2048 can time out.
- A dense realistic explosion hides its layer count: `recipes/realistic-blast.md`.
