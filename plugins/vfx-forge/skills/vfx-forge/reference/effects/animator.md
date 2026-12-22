# The Property Animator (`animator`)

A RayValue tagged `PropertyAnimator` that drives one property of an instance with a modifier stack stored on itself, played when it is emitted: on its own, or when the effect it sits under emits. A light flash, a flicker, a hit color tween or a fade of a part needs no custom effect and no game script.

## Rows

- `Target`: the instance animated. Empty animates its parent (past Folders).
- `Property`: the property of the target that is animated, by its name (`Brightness`, `Color`, `Transparency`, a part's `Position` or `Size`).
- `ResetOnFinish` (default on): the property goes back to what it was once the animation ends.
- `Loop` plays the start lane again each time it ends; `LoopCount` says how many times, 0 as many whole cycles as fit in the span of the effect it sits under (one where there is none). Each cycle draws its randomizers again. Hidden while `Enabled` is on or `EmitDuration` is above 0.
- `EmitDelay` (ranged), `Enabled` (keeps the start lane going round until switched off; then the cycle playing runs out, the end lane plays once and the property goes back) and `EmitDuration` (holds that loop on for so many seconds when emitted; 0 plays once).

## The animation

The animator's modifiers are its animation. They are keyed by the property's name and go in the same call or save as `Property` (values.md, Lanes and entries). A value under that name is written onto the target. The `start` lane plays from the emit; the `end` lane plays back from the end of the effect it sits under. A tween takes the property from a value to another over a duration with a curve; a randomizer draws a value per emit or per cycle.

- One run holds a target's property at a time: a newer emit takes over from an older one once it has written.
- An effect whose child animator names one of its own properties leaves that property to the animator.
- In Studio the plugin plays only properties a sandboxed script may write: a light's Brightness, Range and Color, a part's Color, Transparency, Position and Size (everything inside a part rides along with its Position), a beam's Width, `ColorCorrectionEffect` and `Lighting` properties and the like play; a script's or a `Parent` never. The card offers only those; one set by hand outside them plays nothing in Studio and warns. In a game it plays as written.

## Uses

- **A light flash,** up in about 0.03 s and down over 0.1 to 0.3 s, as a node of an effect file:

  ```json
  { "name": "Light", "class": "PointLight", "props": { "Brightness": 0, "Range": 16, "Color": "#ffb060" }, "children": [
    { "name": "Flash", "effect": "animator", "values": { "Property": "Brightness" }, "modifiers": { "Brightness": { "start": [
      { "kind": "tween", "from": 0, "to": 6, "duration": 0.03 },
      { "kind": "tween", "to": 0, "duration": 0.2, "curve": "easeOut" } ] } } } ] }
  ```
- **A flicker:** a randomizer on `Brightness` with `Loop`, or several staggered flashes with rising peaks.
- **A hit on a target:** its `Color` tweened to the flash color and back.
- **An impact frame:** a ColorCorrectionEffect's `Saturation` and `Contrast` driven for a few frames, then reset.
