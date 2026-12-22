# Values and modifiers

`effect_read` answers, and `effect_set`, `effect_add` and `effect_preview` take, the same two maps:

```json
{
  "values": {
    "EmitCount": 12,
    "EffectDuration": [0.5, 1],
    "FadeCurve": "easeOut",
    "Color": { "gradient": [[0, "#ff8800", 0], [1, "#ffffff", 1]], "blend": "oklab" },
    "LightEmission": 1,
    "Speed": null
  },
  "modifiers": {
    "Width0": {
      "start": [
        { "kind": "delay", "wait": 0.1 },
        { "kind": "tween", "to": 2, "duration": 0.4, "curve": "easeOut" }
      ],
      "end": [{ "kind": "tween", "to": 0, "duration": 0.2 }]
    },
    "Speed": { "start": [] },
    "Transparency": null
  }
}
```

## Names

Both maps are keyed by the name the plugin's panel shows: the effect's own row (an attribute, or a property row), then a mirrored engine property. Its description says which (`stored`: `attribute` or `property`).

## Writing

- A patch: only the names you give change.
- `values[name] = null` resets an attribute row: it reads its default again. A property has no default and refuses `null`.
- `modifiers[name] = null` drops every stored lane of that name, so its default lanes run. A lane you name replaces that lane; a lane set to `null` is dropped; lanes you leave out stay as they are. `{ "start": [] }` silences the start lane's default.
- Everything is checked against each name's description before anything is written.

## Types

| Type | Format |
| --- | --- |
| number, boolean, string | as is |
| ranged number (its description's `ranged` is true) | a number, or `{ "min": a, "max": b }` drawn between once per emit, `a` at most `b`, each end held to the row's bounds; read answers the range while the row draws one; `null` resets both |
| EnumItem (property) | the item's name: `"Wrap"` |
| Color3 | `"#rrggbb"`, or `[r, g, b]` each from 0 to 1 when hex would lose precision (read answers hex when it is exact to float precision) |
| Vector2, Vector3 | `[x, y]`, `[x, y, z]` |
| UDim, UDim2 | `[scale, offset]`, `[[sx, ox], [sy, oy]]` |
| NumberRange | `[min, max]`; a number `n` is taken as `[n, n]` (also each endpoint of a modifier on one) |
| NumberSequence | `[[time, value, envelope?], ...]`, 2 to 20 keypoints, times from 0 to 1, the first at 0 and the last at 1 |
| ColorSequence | `[[time, color], ...]`, the same rules |
| curve | a preset name (`"linear"`, `"easeIn"`, `"easeOut"`, `"easeInOut"`), or `[point, ...]`: a point is `[x, y]` (a corner) or `{ "at": [x, y], "in": [x, y], "out": [x, y] }`, x from 0 to 1 in order, y up |
| ValueCurve | a curve over a piece's life: `{ "channels": n, "linked": bool, "keys": [{ "time", "value": [one per channel], "envelope", "left": [[dt, dv] per channel], "right": [[dt, dv] per channel] }] }`, 1 key or more, times from 0 to 1 in order, every number within what a float32 holds (about 3.4e38). A number `n` is a flat curve; `[[time, value, envelope?], ...]` is linear keys with flat handles, `value` a number for every channel or one per channel. In the full form `channels` (if given) must match the row, `linked` is inferred as every channel equal when left out, and `envelope` (0 or more), `left` and `right` are optional; a handle may be one `[dt, dv]` for every channel. Read answers the full form. |
| Instance | the instance's path in the place as text, `"Workspace.Fx.End"`, in an effect file's `values` too, where it may name a node the same save makes |
| Path | a list of 2 to 64 anchors `{ "position", "left", "right" }` (mesh.md, Motion) |
| StateList | a list of up to 32 states (mesh.md, Motion; the full shape is in the row's description) |
| authored NumberSequence | `{ "curve": curve, "from": n, "to": n, "envelope"?: [n, ...], "smoothness"?: n }` |
| authored ColorSequence | `{ "gradient": [[time, color, alpha?], ...], "blend"?: "linear" or "oklab" }` |

An authored sequence is what the panel's curve and gradient editors make. Setting one on a property stores the editor's own record and bakes the property as the editor would, so the panel opens it as authored; a raw keypoint list writes the property and drops that record. Read answers the authored form where one is stored. A gradient stop carries `alpha` only when the description's `alpha` is true (the color has a paired transparency, which the alphas bake into); every stop has one or none does. With no alphas the transparency keeps its look. An `envelope` gives one number per curve point. An attribute row takes keypoints, never an authored form.

## Lanes and entries

A name's modifiers are lanes. `start` plays from the emit; `end` plays so it finishes at the effect's end; an effect may have lanes of its own (a description's `lanes` lists them, `defaultLanes` shows what plays with nothing stored). Entries in a lane play one after another; lanes play together.

- `tween`: `to`, optional `from`, optional `duration` (without one it runs for the effect time left, which the `end` lane does not allow), optional `curve`, optional `fps` (a number; `{ "from": n, "to": n, "curve"?: curve }` for a rate that changes from one to the other over the run; or `{ "min": n, "max": n }` for a rate drawn between the two once per emitted instance, which a game on an older runtime plays at `min`). Without `from` the tween starts wherever the value is when its lane plays, which is how a tween leading an event lane picks up from whatever ran before; with `from` it starts there.
- `delay`: `wait` before the next entry.
- `randomizer`: `from`, `to`, optional `weight` (a curve), optional `duration`, optional `perAxis` (a boolean, allowed only when both ends are Vector3: `true` draws each axis on its own, `false` one value for every axis), optional `id`. An entry with no `perAxis` draws as `false`, as one stored before the flag does. Read answers `perAxis` and `id` where they are stored, so a lane read and written back keeps how it draws.

A ValueCurve's `from` and `to` are whole curves in the same form. On a NumberRange row (a ParticleEmitter's `Lifetime`, `Speed`, `Rotation` and `RotSpeed`) each endpoint is a range: a tween moves both ends together, and a randomizer draws one point for both ends, so it lands on a range between its two.

A `duration` or a `wait` is seconds, or a percentage of the effect's duration as a string: `"25%"` runs for a quarter of it, however long the effect is set to run. A `duration` may also be `{ "min": a, "max": b }`, seconds (`b` above `a`) drawn between once per emit. Read answers whichever is stored.

A number drawn once per emitted instance, wherever a field takes one, is `{ "min": n, "max": n }`; `{ "from": n, "to": n }` always means a change from one to the other over the run.

A tween's `from` or `to` may be `{ "randomizer": id }` instead of a value: it reads what the randomizer with that `id` in the same lane drew, once per emit, so two endpoints naming one randomizer read the same draw. A randomizer an endpoint names sets nothing itself and takes no time (its `duration` is dropped); it only feeds. An `id` is 1 to 32 characters and unique in its lane.

```json
"Size": {
  "start": [
    { "kind": "randomizer", "id": "peak", "from": 1, "to": 3 },
    { "kind": "tween", "from": 0, "to": { "randomizer": "peak" }, "duration": "30%", "curve": "easeOut" },
    { "kind": "tween", "to": 0, "duration": "70%" }
  ]
}
```

Endpoints are values of the name's own type, held to the same bounds as a value: its `min`, `max`, `options` and `integer` (an `fps` endpoint is a frame rate, not the name's value). An entry the format cannot say reads as `{ "kind": "unsupported", "text": "..." }`; so does a randomizer chained to the value before it, which an older panel made. A lane holding one can only be replaced whole or left alone.

Entries that outlast the effect (each copy stays up until they finish), an old Tween Property child the conversion kept or a row the user set to Outlast in the panel, read as one `{ "kind": "child", "group": n, "text": "..." }` per group. Write it back as read to keep those entries as they are, or leave it out to drop them; it cannot be made or changed here. A write to a name that still has old Tween Property children is refused with a problem starting `old_children:`: update the place's emit module, or have the user remove the child, as it says.

Drawn values, durations and rates, and Outlast entries, play in a game only under the place's emit module v3.1.0 or later; an older one plays the low end of each range and cuts Outlast entries at the effect's end. The user updates it with Settings > Emit Code > Module > Emit Module > Insert.

## Descriptions

`effect_read` with `targets` or `selection: true` answers descriptions in one top-level `descriptions` map, and each instance's `describe` is its key there: the effect id, then `<id>#2`, `<id>#3` for further distinct descriptions of the same id. Each entry maps every name to its description:

```ts
type Description = {
  type: string;                    // a type from the table above
  stored: "attribute" | "property";
  label: string; hint?: string; unit?: string;
  default?: Value; min?: Value; max?: Value; options?: string[]; integer?: boolean;
  hidden: boolean;                 // the panel hides it now (it may still be set)
  readonly: boolean;               // cannot be set here
  modifiable: boolean;             // takes modifiers (never an EnumItem here, though the panel animates one)
  lanes?: string[];                // when modifiable: its lanes
  defaultLanes?: Lanes;            // when modifiable: what plays with nothing stored
  alpha?: boolean;                 // ColorSequence: whether gradient stops carry alpha
  channels?: number;               // ValueCurve: 1 or 3
  ranged?: boolean;                // number: also takes { min, max }, drawn once per emit
};
```

A name whose type the panel cannot edit has no description.
