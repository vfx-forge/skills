# One part in several effects

A node `{ "import": "parts/ring.fx.json" }` builds another file's tree in its place, the root included. The path is from the project folder.

```jsonc
// parts/ring.fx.json: no parent, so it is built only where a file imports it
{
  "vfxforge": 1,
  "name": "Ring",
  "class": "Attachment",
  "children": [{ "name": "Glow", "effect": "particle", "values": { "Enabled": true, "Rate": 20 } }]
}

// fx/fire.fx.json
{
  "vfxforge": 1,
  "parent": "Workspace",
  "name": "Fire",
  "class": "Part",
  "props": { "Anchored": true, "Transparency": 1 },
  "children": [
    { "import": "parts/ring.fx.json" },
    { "import": "parts/ring.fx.json", "name": "Ring2", "at": { "position": [6, 0, 0] } }
  ]
}
```

- An import takes only `name` (needed when a part is imported twice under one parent), `at` (a CFrame, for a root that has one: a Part or an Attachment), `waive` and `note`. A variant of a part is a file of its own.
- Change the part and every effect importing it rebuilds, each as its own sync with its own line.
- A reference inside a part is spelled from the part's own root (`"Ring.Glow"`). The importing file may name nodes inside what it imports (`"Fire.Ring2.Glow"`).
- A part's root is never kept and never an import itself. A cycle is refused, and the caps of 2000 nodes and 32 levels count the whole tree. A problem inside a part ends with `(in parts/ring.fx.json)`.
- A part with a `parent` is built there too, so give its root another name than its copies have beside it.
- A hand edit in Studio inside one copy is written to the part's file and the other copies rebuild. Of two copies changed within two seconds, the later one wins.
- An imported part inherits its importer's reference frames. One whose own root pins frames is compared against its own when it is a preview's first target or `solo` part.
