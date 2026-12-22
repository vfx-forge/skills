# The plan of an effect file

The `plan` on a file's root says once what the effect is made of, one entry for each thing a viewer would name. With it a save can tell a missing step from finished work, and `next` can name the step that is due. Write it before the layers: `nodes` may name nodes that are not there yet, or be left out.

```jsonc
"plan": {
  "elements": [
    { "id": "core", "identity": true, "shape": "body", "with": "particle", "nodes": ["Portal.Core"] },
    { "id": "core_b", "version_of": "core", "shape": "body", "with": "mesh", "nodes": ["Portal.CoreB"] },
    { "id": "sparks", "shape": "band", "with": "trail" }
  ]
}
```

| Field | Is |
|---|---|
| `id` | 1 to 32 lowercase letters, digits and `_` |
| `identity` | true on the one to three elements the effect is known by |
| `shape` | the form a viewer sees: `card`, `band`, `body`, `bolt`, `ground` or `property` |
| `with` | what mainly draws it: `particle`, `beam`, `trail`, `mesh`, `part`, `glass`, `lightning`, `light` or `camera`. Every pairing with a `shape` is fine |
| `nodes` | paths from the root's name; a node and everything under it is the element |
| `version_of` | the element this is another try at, never a version itself |
| `waive` | checks this element passes, below |

**One list a file.** With a pinned reference that has `elements`, those entries are the plan: write `identity`, `shape`, `with`, `version_of` and `waive` on them and leave `plan` out. Both filled is refused. At most 64 elements. Studio holds no plan; a pull and a change made in Studio keep the file's.

## What a save says

- **`next: ...`** in the save's line, and `next` in a preview's answer: the step that is due, with its exact call. Nothing is due when it is missing.
- **`would_refuse: <check>: <why>`:** everything was built, and this step was skipped. Do what `next` says, or give the reason.
- **`refused <file>: <check>`:** nothing of this save was built, and Studio is as it was. Do what `next` says, or save with the reason. A preview that `needs_view` asked for builds the waiting save by itself; for the others, save the file with the step in it.
- **Keep the file while a save is refused.** It is the only copy: a pull writes over it, and is refused the first time to say so.

| Check | Asks for |
|---|---|
| `needs_plan` | an element for the new layers, when one save adds more than 15 that no element names |
| `needs_decision` | each proposal of the reference in an element's `proposed` or in `dropped`, before a save adds more than one layer |
| `needs_view` | a preview of the last identity element you changed, before the layers of another: every node of it drawn, at a moment inside its span, from a `pitch` under 25 |
| `needs_versions` | a second version of an identity element whose values alone were tuned in three saves: another texture or another `with`, previewed beside the first |

One check at a time, each asked once; `needs_plan` asks again when a later save adds more than 15 further layers that no element names. A layer that was moved, renamed, copied or already in the place is not new, and a change of color or transparency is no tuning.

## Passing without the step

A reason of 8 to 200 bytes, when the user said so or the step does not fit:

```jsonc
{ "id": "core", "identity": true, "shape": "body", "with": "mesh", "nodes": ["Portal.Core"],
  "waive": { "needs_versions": "the user picked this look, only its size is left" } }
```

`needs_view` and `needs_versions` go on the element's entry, or on the file's root for every element. `needs_plan` and `needs_decision` go on the file's root only. `effect_lint` lists the reasons in `waived`. The checks of `effect_lint` itself go on the node they were found on (lint.md), never on an element.
