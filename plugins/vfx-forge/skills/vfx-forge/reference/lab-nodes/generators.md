# Custom mesh generators

A custom generator is a Luau file that builds a shape for the mesh half from numbers. It is a `.luau` node file in the user's account, stored beside the web Lab's `.wgsl` files (`Meshes/slash_arc.luau`), and the Studio plugin loads each one as a stage like the built-in generators: `lab_node_catalog` with `half: "mesh"` lists it with `custom: true`, `lab_node_edit` adds it with a mesh tab (`tab: "mesh"` for the active one) and its `id` as `stage`, and its schema rows are its card's props.

Write one only when no built-in generator, with modifiers after it, makes the shape (read mesh.md first). A ring, a sweep or a sphere plus a bend, twist or taper covers most VFX meshes.

## The tools

| Tool | What it does | Permission |
|---|---|---|
| `lab_mesh_read` | A `.luau` file's `source`, `hash`, `line_count`, `state` and `problems`; with `lines` or `search`, only part of the source. | none |
| `lab_mesh_write` | A new file, or a whole file's source replaced. | none |
| `lab_mesh_edit` | Exact text replacements in a file. | none |
| `lab_mesh_render` | The file built and drawn from four sides: by the web Lab on a web target, by the target's Studio on a Studio target. | `lab` and `screenshots`, on a Studio target only |
| `lab_mesh_delete` | The file to Recently deleted, unless a saved project or a recipe still uses it. | none |

The account's files are listed by `lab_shader_list`, which shows every file, `.wgsl` and `.luau`, with its `state`. Only `lab_shader_write` and `lab_shader_edit` refuse a `.luau` path (`use lab_mesh_write for a .luau file`); `lab_shader_move` and `lab_shader_make_folder` work on both kinds, but a file keeps its kind: a `.luau` file does not move to a `.wgsl` path. The first three need no web Lab tab for a real file (a scratch file needs one open). On a web target `lab_mesh_render` needs only the web Lab open, and builds the file once, at its defaults or your `props`. Its empty `problems` does not cover mirrored or collapsed UVs, or a range that breaks at its ends: look at the checker, render at each `min` and `max`, and once a Studio is connected read `state` with `lab_mesh_read`.

- `path` is names joined by `/`, ending in `.luau`. A path starting `~/` is a scratch file: a probe, never shown in the Lab, never a stage in Studio, wiped when the Lab tab closes (a reload of the same tab within 30 s keeps it; reference/shaders/overview.md, Probe in scratch, says what a wipe answers). Probe there, then `lab_shader_move` the file to a real path to keep it and use it.
- `lab_mesh_read` answers `path`, `hash`, `source`, `line_count`, `state` and `problems`. `state` is `clean` (a Studio loaded this version and found nothing wrong), `problems` (with each one's `line`, `col` and `message`) or `unchecked` (no Studio has loaded this version yet). The server never runs your code: only a Studio checks it. On a long file, read only what you need: `lines` (`{ "from": 40, "to": 80 }`, counted from 1, both ends in) answers those lines as `source` with `from` and `to`, and `search` (a text, case-sensitive) answers `matches`, each line holding it with its `line` number, and no `source`; both together search within the range. Read the lines a problem names, not the whole file again.
- `lab_mesh_write` with a new `path` creates the file. Over an existing file it needs `replaces`, the `hash` you last read or wrote; if the file changed since, nothing is written and the current hash comes back (`stale`). `replaces_required` means you left it out.
- `lab_mesh_edit` takes `edits`, each `{ "old", "new", "all"? }`, applied in order to the latest version, all or nothing; each `old` must occur exactly once (`no_match`, `many_matches`), or set `all`. `replaces` is the `hash` the edits were made against. The source is not echoed back.
- `lab_mesh_delete` takes `path`, and `replaces` (refused as `stale` if the file changed since) and `force` when wanted. The file goes to the web Lab's Recently deleted with its history, where the user can restore it for 30 days; a scratch file simply goes. A generator a saved project has a card of, or another recipe imports, is refused as `in_use`, naming them in `projects` and `recipes`: take it out of them first, or pass `force: true`. A recipe counts when its latest imports the file, or when the version Studio last loaded does while its latest has not loaded yet or does not load; a `lab_mesh_render` of that recipe with no `props` loads its latest, and once it renders without problems only the latest counts. Every saved project is read, and one that could not be read refuses the delete too (`unchecked_projects` counts them; try again, or pass `force`). A document open in a Lab but not saved is not read, so check `lab_node_read` first when the user is working on one.
- A write or an edit waits up to 5 s for a connected Studio to load the new version, then answers `path`, the new `hash`, `state` and `problems`. When none is connected, or none reported in time, `state` is `unchecked` and `note` says so. Read the file again later, or run `lab_mesh_render`, which checks it. A file that stays `unchecked` while a Studio is connected has not reached that Studio: `lab_node_catalog` with `half: "mesh"` says why (When a file is not a stage, below).
- `lab_mesh_render` takes `path` and `props` (values by row key, for this render only; the file is not changed). It builds the file as it stands in the account, at its defaults when `props` is absent, and answers one picture from four sides with the triangle count. A file with problems comes back with them, and they become the file's `problems` when the version is still the latest.
- A file is at most 262144 bytes (`NODE_FILE_BYTES`).

## When a file is not a stage

`lab_node_catalog` with `half: "mesh"` names every account file that is not a stage under `unloaded`, each with its `path`, its declared `id`, `why`, and, when Studio loaded it and refused it, `problems` as `lab_mesh_read` gives them. With `ids`, only the files that declare one of them. `why` is one of:

- `it did not load, so it is not a stage; problems says why`: fix what `problems` names.
- `it is still loading`: ask again in a moment.
- `its text has not arrived from your account yet`: the plugin has the file's name but not its text; ask again in a moment.
- `its text never arrived from your account after 4 asks`: tell the user to close the Asset Lab window and turn the MCP bridge off and on in VFX Forge's settings, which asks again.
- `its path names no module`: a folder or the file name before `.luau` is empty; move the file.

A file missing from both `stages` and `unloaded` has not reached that Studio: a scratch file, a path that is not the one you wrote, a Studio on another account, or a plugin older than `unloaded` (its answer never carries the field). An older plugin can miss a file written while it runs: with the Asset Lab window closed, turning the MCP bridge off and on in VFX Forge's settings makes it fetch every file it lacks. `lab_mesh_render` builds the text it is sent, so a file can render and still not be a stage: the catalog is what says whether the Asset Lab can use it. Restarting Studio, reopening the place or reloading the Lab changes none of this; read `unloaded` first.

## The calls, in order

1. `lab_mesh_write` with a new `path` and your `source`. Read `state` and `problems`.
2. `lab_mesh_render` the same `path` and look. The picture wears a checker, which shows which way the UVs run. Fix what the picture or `problems` show with `lab_mesh_edit`, and render again.
3. When the file looks right, `lab_node_edit` with `{ "op": "add", "tab": "mesh", "stage": "<your id>" }` to use it on the Asset Lab's mesh tab, then `lab_node_render` with `tab: "mesh"`. The plugin loads a new version of the file by itself, and every card using the generator rebuilds.
4. A load that fails keeps the last good version in the stack, so the bench keeps working while you fix the file.

## The file

One file per generator, and a file requires nothing: no `require`, not even of another file. Put everything in the one file.

The id is declared on one line, `generator.id = "custom.slash_arc"`: the first line of the file that looks like `<name>.id = "<text>"` (a name, `.id`, `=` and a double quoted string on one line, indented or not; the blanks are spaces, tabs and the like, so a line led by a byte order mark or a no-break space declares nothing). The account reads that line without running the file, to give the file its id and to match a stage to it. Declare it as a plain string, once, above anything else that could look like it, and never build it from other values. An id is 1 to 64 characters of lower case letters, digits, `_`, `.` and `-`, starts with a letter, digit or `_`, and may not start with `mesh.`, `preset.` or `recipe.`. Start yours with `custom.`. A saved document names the stage by the id, so never change it once a card uses it. Two files declaring one id are both refused: the plugin loads neither until one of them changes its id. A file with no valid declared line has no id and is not a stage.

## The module

The whole file is this table, returned.

```luau
local generator = {}

generator.sdk_version = 1
generator.id = "custom.slash_arc"
generator.name = "Slash Arc"
generator.schema = { ... }
generator.angular = false
generator.preview = { icon = "rbxassetid://1234567890" }

function generator.build(params, ctx)
  ...
  return draft
end

return generator
```

- `sdk_version`: the contract the file is written against. Write `generator.sdk_version = 1`, which is what vfx-forge skill, generators.md describes. A file without one is refused, and so is one asking for a newer version than the plugin knows.
- `id`: unique across every generator, built-in and custom, declared on the line described above.
- `name`: what the user picks the shape by.
- `schema`: the card's rows (below). Leave it out for a shape with no settings.
- `angular` (optional, default false): true when `u` is an angle around an axis (a fraction of a turn), as on a ring or a cylinder. It changes one check: under an angular unwrap a face spanning more than half the texture in `u` is a seam that was never split.
- `preview` (optional): `{ icon = "rbxassetid://..." }`, the picture the library tile shows. Only an icon: `render` is refused here.
- `build(params, ctx)`: builds the draft and returns it. It must not yield, and it must answer the same draft for the same params (use `ctx.seed` for randomness: `Random.new(ctx.seed)`). `params` is a copy of the card's values by row key; a row the card has not set holds its default, and so does a row added to `schema` after the card was saved.

## The draft

`build` answers a table of arrays, index for index:

- `positions`: one Vector3 per vertex, in studs.
- `uvs`: one Vector2 per vertex.
- `triangles`: three 1-based vertex indices per face.
- `colors` (optional): one Color3 per vertex, multiplied into the part's color.
- `alphas` (optional): one opacity per vertex, 0 to 1. Any alpha makes the part transparent (read mesh.md, Making meshes that work in a game, before using it).

One UV per vertex: where a seam needs two UVs at one position (a cylinder's `u = 1` column against its `u = 0` column), make two vertices there. Build with `ctx.draft` rather than by hand.

## ctx

- `ctx.draft`: `new()` an empty draft; `vertex(out, position, uv, color?, alpha?)` adds a vertex and answers its index; `face(out, a, b, c)`; `quad(out, a, b, c, d)`, two faces with the same winding as `a b c d`; `duplicate(out, i)` copies a vertex (faces are not rewritten); `merge(out, other)` appends a draft; `clone(out)`; `flip(out)` turns a surface inside out and mirrors `u`, so its texture still reads correctly from the side now facing out; `split(out)` gives every face its own corners, for flat shading; `faceCount(out)`; `faceNormal(out, i)`, unnormalized; `vertexNormals(out)`; `centroid(out)`; `areaCentroid(out)`; `bounds(out)`, the low and high corners; `outwardFaces(out, from, slack?)`, how many faces point away from and toward a point, for checking a closed shape; `LIMITS`.
- `ctx.shapes`: the built-in generators, to build on: `ring`, `cylinder`, `sphere`, `torus`, `box`, `plane`, `polygon`, `sweep`, `spike_burst`, `shard`. Each takes a table of props keyed as its card's rows (`lab_node_catalog` with `half: "mesh"` and `ids: ["mesh.ring"]` lists them), a missing prop taking the card's default, and answers a new draft: `ctx.shapes.box({ width = 2, height = 2, depth = 2 })` is a 2 stud cube. Change it or `merge` several.
- `ctx.curve`, for a curve row's value: `at(c, t)` the value at `t` from 0 to 1; `bake(c, count)` that many samples (nil for no curve); `read(baked, t)` interpolates a baked array; `range(c, steps?)` the lowest and highest value.
- `ctx.uv`: `project(out, kind, options)` rewrites every UV, `kind` one of `KINDS` (`Default`, which keeps your UVs and applies only the options, `Planar`, `Cylindrical`, `Spherical`, `Radial`), options `axis` (`X`, `Y`, `Z`), `scale` and `offset` (Vector2), `rotate` (turns), `flip_u`, `flip_v`, `swap`; `repairSeams(out, blank?)` splits the vertices an angular projection left straddling its seam. Your own unwrap is usually better than a projection: you know where the seam is.
- `ctx.limits`: `{ vertices = 60000, triangles = 20000 }`, what one mesh holds. Clamp your resolution to it.
- `ctx.seed`: the card's `seed` value when the schema has a whole number row keyed `seed`, else 0.

## Schema rows

Each row is `{ key, name, type, default, min?, max?, int?, options?, visible_when?, animate? }`:

- `key`: the key in `params` the row writes. `name`: what the user sees.
- `type`: `number`, `boolean`, `string`, `dropdown`, `Color3` or `curve`.
- `default`: the value before anyone edits it. A dropdown's is one of its `options` (strings). A curve's is `""`, no curve: read a curve row as `if params.profile ~= "" then ... ctx.curve.at(params.profile, t) ... end`.
- `min`, `max`: a number row's range. `int = true`: whole numbers only.
- A `Color3` row reaches `params` as its `default` until someone picks a color, then as three numbers, `{ r, g, b }`, so a `Color3.new(...)` default hands the row over in two shapes. Write the default as numbers (`default = { 1, 0.5, 0 }`) and read the row as `Color3.new(table.unpack(params.tint))`.
- `visible_when`: `{ key, equals?, any_of?, negate? }` shows the row only while another row's value matches.
- `animate = false` keeps a number or `Color3` row from taking modifiers, so it holds still while the clip plays. Every other number and `Color3` row animates like a built-in one (mesh.md, Animating), and the generator is built again at each frame with that frame's values, so build from `params` alone: nothing kept between builds.

Every key appears once. Name the keys the way the built-in cards do (`radius`, `inner_radius`, `sides`, `steps`), so an agent or a user reading the card knows them.

## Every load is checked

The plugin loads a generator in a sandbox, then runs it before trusting it: at its defaults, and once at each end (`min` and `max`) of every number row, the others at their defaults. A build that raises, or a draft that fails any of these, is refused, and `problems` gives the reason:

- the module is not a table, lacks `sdk_version`, `id`, `name` or `build`, or names a schema key twice;
- the draft is not three arrays of Vector3s, Vector2s and whole indices with one UV per position, or an index is not a vertex (`index_range`);
- `empty`: no geometry; `degenerate`: every face has no area; `not_finite`: a NaN or an infinity;
- `uv_mirrored`: faces whose texture reads mirrored (below);
- `uv_collapsed`: faces with area but no UV area, so each samples one texel.

Some findings are warnings, never refused: a seam left unsplit on an angular unwrap (`uv_wrap`), UVs outside the unit square (`uv_outside`, which tiles), vertices in no face.

A refusal at an end of a range names it, and a line the build raised on is the problem's `line`: `building it (at sides = 3, its min) raised: line 15: too few sides`.

So write `build` to be right at the ends of its ranges: a shape that divides by `sides - 3` is fine at its default and broken at its minimum, which is where the user drags first. Make `min` and `max` the range you really support.

The triangle budget is not part of the load: a draft over 20,000 triangles or 60,000 vertices loads, but the stack holding it cannot become a mesh. `lab_node_read`'s `mesh.problem` says so and an export is refused. Clamp against `ctx.limits` instead (`sides = math.min(sides, ctx.limits.triangles // 2)` for a one-band strip).

## Winding and UVs

- A face winds counter-clockwise seen from outside: `(b - a):Cross(c - a)` points out. A face seen from behind is not drawn, so a face wound the wrong way makes that part of the mesh invisible from outside. An open shape seen from both sides wants the surface node set to two sided after it, not faces doubled by hand.
- Texture space counts down: `v = 0` is the top of the image. Seen from outside, `u` should run to the right across a face and `v` down it, as the image reads. Then every face's signed UV area, `((b - a).X * (c - a).Y - (c - a).X * (b - a).Y) / 2` over its three UVs, is negative. A positive one wears the texture mirrored, and the load refuses it (`uv_mirrored`).
- For a quad `a b c d` going counter-clockwise from outside starting at the bottom left, the UVs are `a (0, 1)`, `b (1, 1)`, `c (1, 0)`, `d (0, 0)`, and `ctx.draft.quad(out, a, b, c, d)` winds both halves the same way.
- Reversing a face's winding also turns its UV area over, so a generator wound inward with UVs laid for outward fails `uv_mirrored`: the check catches an inward winding too. To turn a surface inside out on purpose (a dome seen from under it), build it outward and call `ctx.draft.flip`, which mirrors `u` to match.
- A seam is two vertices at one position. Set `angular = true` when `u` goes around an axis, and close the turn with a duplicated column at `u = 1`, never by wrapping back to `u = 0`.

## The sandbox

A generator runs in Roblox's script sandbox with the smallest set of capabilities there is. It builds geometry from numbers alone:

- no `Instance.new`, no network, no assets loaded by id, no CoreGui, no `plugin`;
- no `require`: the file stands alone;
- do no work when the file loads: no connections, loops or threads at the top level, and no state but constants.

## A complete generator

A flat slash arc in the XZ plane, facing up, tapered at both ends. `u` runs along the arc and `v` from the rim (0) to the inner edge (1), so a gradient texture fades from the rim inward. `width` is held under 90% of the radius so no quad folds over the middle, and each quad goes inner edge, inner edge, rim, rim: counter-clockwise seen from above, so every face points up (+Y).

```luau
local generator = {}

generator.sdk_version = 1
generator.id = "custom.slash_arc"
generator.name = "Slash Arc"

generator.schema = {
  { key = "radius", name = "Radius", type = "number", default = 6, min = 0.5, max = 40 },
  { key = "width", name = "Width", type = "number", default = 2, min = 0.1, max = 20 },
  { key = "sweep", name = "Sweep", type = "number", default = 160, min = 10, max = 360 },
  { key = "sides", name = "Sides", type = "number", default = 32, min = 3, max = 128, int = true },
  { key = "taper", name = "Taper ends", type = "boolean", default = true },
}

function generator.build(params, ctx)
  local d = ctx.draft
  local out = d.new()

  local sides = math.clamp(math.floor(params.sides), 3, 128)
  local sweep = math.rad(params.sweep)
  local outer = params.radius
  local width = math.min(params.width, outer * 0.9)

  local inner = {}
  local rim = {}

  for s = 0, sides do
    local t = s / sides
    local angle = t * sweep
    local direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
    local band = if params.taper then width * math.sin(math.pi * t) else width

    rim[s] = d.vertex(out, direction * outer, Vector2.new(t, 0))
    inner[s] = d.vertex(out, direction * (outer - band), Vector2.new(t, 1))
  end

  for s = 0, sides - 1 do
    d.quad(out, inner[s], inner[s + 1], rim[s + 1], rim[s])
  end

  return out
end

return generator
```

It passes the load at every end of its ranges. It is seen from above only: put a surface node set to two sided after it in the stack, or the slash vanishes from below.

Write it, look at it, then use it:

```json
{ "tool": "lab_mesh_write", "arguments": { "path": "Meshes/slash_arc.luau", "source": "<the file above>" } }
```

```json
{ "tool": "lab_mesh_render", "arguments": { "path": "Meshes/slash_arc.luau", "props": { "sweep": 200 } } }
```

```json
{ "tool": "lab_node_edit", "arguments": { "ops": [{ "op": "add", "tab": "mesh", "stage": "custom.slash_arc", "props": { "sweep": 200 } }] } }
```

Then change a value:

```json
{ "tool": "lab_mesh_edit", "arguments": { "path": "Meshes/slash_arc.luau", "replaces": "<its hash>", "edits": [{ "old": "default = 160", "new": "default = 180" }] } }
```

## Recipes

A recipe is a file that builds no geometry itself: it lists cards, built-in nodes or your own files, and its card folds as that short stack. Write a recipe when an effect is a stack you would build again and again (a cylinder, a twist and a fade), and a generator when no stack of built-in nodes makes the shape. A recipe's card shows its own knobs, not the cards inside it, so give it the few knobs a person turns and set everything else in the file.

The file is a generator file with three differences:

- `recipe.sdk_version = 2`. A generator stays on 1.
- `recipe.cards(knobs, ctx)` in place of `build`. A file with both is refused.
- `recipe.imports`, every card the recipe may use, written on one line as a plain list of quoted names.

The id is declared the same way (`recipe.id = "custom.ember_cone"`). The built-in recipes are `recipe.<name>`, and the prefix is reserved.

### The imports line

```luau
recipe.imports = { "mesh.cylinder", "mesh.twist", "custom:spark_ring" }
```

A built-in node is its id (`mesh.ring`, `recipe.vortex_orb`); one of your files is `custom:` and the id its file declares. Write every name as a quoted literal, here and in each `ctx.card`: a shared recipe's names are rewritten to the ids its imports land under, and a name built while the file runs (`"custom:" .. id`) is not. The account reads this line without running the file, so it can carry the files a recipe uses with it when a project is shared. It must be a plain list on one line, with no variables, no concatenation and no second list built later:

- a line that is not a plain list is refused: `line 7: the imports have to be a plain list of quoted names, such as { "mesh.ring", "custom:swirl" }, so the server can read them without running the file`;
- a line that does not match the table the file returns is refused: `line 7: the imports line and recipe.imports disagree; write the list on that line only`;
- at most 32 names, each once.

Each name is checked when the file loads:

- `line 7: "mesh.rnig" is no built-in node of this VFX Forge (did you mean "mesh.ring"?); check the spelling, or update the plugin if the recipe came from a newer one`;
- `line 7: "custom:swirl" is not in your files: none of them declares the id "swirl"`, or `... does not load: <its problem>` when the file exists and is refused;
- a Material or Texture node is refused (it dresses a tab, and a recipe only builds a shape; the tab's own card dresses it), and so are Input and Mask, which can read another tab;
- a recipe may import another recipe, but never itself, directly or around a loop (`... leads back to this recipe (a > b > a); a recipe cannot reach itself`), and at most 4 deep.

A file a recipe imports loads first. Fix the imported file, or write the one an edit newly imports, and the recipe loads again by itself; until then the version before the edit keeps folding.

### cards

`cards(knobs, ctx)` answers a list of `ctx.card(name, props)`:

- `name` is one of `imports`, as the imports line declared them when the file loaded: adding to `recipe.imports` while the file runs changes nothing. A name not on the line raises `line 9: ctx.card("mesh.wave") is not in recipe.imports; add "mesh.wave" to the imports line`, at the line that asked.
- `props` are that card's row values by key, as `lab_node_catalog` with `ids` lists them; a row left out takes the card's default. A key the card has no row for is refused, naming its rows. Values are plain data: numbers, strings, booleans, tables of them, a curve knob passed through.
- A list may hold `nil` where a card is left out (`if knobs.fade > 0 then ctx.card(...) else nil`); the rest keep their places. At least one card, and no card past place 32, holes counted.
- `knobs` is a copy of the recipe's own values by key, defaults filled in. `ctx.curve`, `ctx.seed` and `ctx.limits` are a generator's; there is no `ctx.draft` or `ctx.shapes`.
- Like `build`, `cards` must answer the same list for the same knobs. It must not wait on anything: one that yields is stopped and the card fails. It runs again whenever a knob moves, at every frame of an animated knob. `ctx.curve` and `ctx.limits` are read-only.

### Knobs

The schema rows are the generator's (`Schema rows` above), plus `header` (the group the row sits under, such as `Shape`, `Resolution`, `Color`) and `unit` (shown after the number, as `%`). A degree sign is written `"\194\176"`, so the file stays ASCII. A curve knob's `default` may be a list of points, `{ { t, value, ... }, ... }`, as the built-ins write it.

- 5 to 15 knobs reads best. Past 20 the load warns: `24 knobs is past 20; a recipe reads best with 5 to 15`.
- A knob's `name` is one capitalized word, or two run together (`Twist`, `TopFade`), never spaced; anything else is warned about.
- Make each range the one the cards behind it support, and clamp what the knobs feed: a resolution knob that multiplies into another card's row must stay within that row's own `max`.

### The load

A recipe is checked like a generator: folded at its defaults and at both ends of every number knob. A raise, an empty draft, a mirrored UV or anything a generator is refused for refuses it, named at the end it broke (`(at twist = 720, its max)`). A recipe over 20,000 triangles or 60,000 vertices at its defaults is refused (`at its defaults it makes 24,576 triangles, over Roblox's 20,000`); over the limit only at an end of a range, it loads with a warning.

A recipe that loads with warnings (a knob name, too many knobs, an end over the limit) is `clean`, and its warnings come back as `warnings`, each with its `line` and `message`, beside `problems`: from `lab_mesh_render`, and from `lab_mesh_read` once a Studio has loaded the version. A fresh `lab_mesh_write` or `lab_mesh_edit` answers only what a Studio reported in the seconds it waits, so read the file again, or render it, to see them. Fix what they say before the recipe is used much: nothing else shows them.

A recipe builds and renders only in Studio, on a Studio target; the web Lab refuses it and says so. There `lab_node_catalog` lists it with `kind: "recipe"` and its `imports`. A shared project carries every file a recipe imports, pinned to the version it used.

### A complete recipe

The built-in Leaf Blade: a plane tapered by a curve and bent, with a fade when asked for.

```luau
local recipe = {}

recipe.sdk_version = 2
recipe.id = "recipe.leaf_blade"
recipe.name = "Leaf Blade"
recipe.keywords = { "leaf", "blade", "petal", "feather", "cards" }
recipe.imports = { "mesh.plane", "mesh.taper", "mesh.bend", "mesh.color" }

recipe.schema = {
  { key = "width", name = "Width", type = "number", default = 4, min = 0.1, max = 100, header = "Shape" },
  { key = "length", name = "Length", type = "number", default = 12, min = 0.1, max = 100, header = "Shape" },
  { key = "taper", name = "Taper", type = "number", default = -100, min = -100, max = 300, unit = "%", header = "Shape" },
  { key = "shape", name = "Shape", type = "curve", default = { { 0, 0 }, { 0.5, 1, -0.25, 0, 0.25, 0 }, { 1, 0 } }, header = "Shape" },
  { key = "bend", name = "Bend", type = "number", default = 20, min = -360, max = 360, unit = "\194\176", period = 360, header = "Shape" },
  { key = "rows", name = "Rows", type = "number", default = 12, min = 1, max = 64, int = true, header = "Resolution" },
  { key = "columns", name = "Columns", type = "number", default = 1, min = 1, max = 64, int = true, header = "Resolution" },
  { key = "fade", name = "Fade", type = "number", default = 0, min = 0, max = 50, unit = "%", header = "Color" },
}

function recipe.cards(knobs, ctx)
  return {
    ctx.card("mesh.plane", {
      width = knobs.width,
      height = knobs.length,
      columns = knobs.columns,
      rows = knobs.rows,
    }),
    ctx.card("mesh.taper", { amount = knobs.taper, falloff = knobs.shape }),
    ctx.card("mesh.bend", { angle = knobs.bend, direction = "Z" }),
    if knobs.fade > 0
      then ctx.card("mesh.color", { gradient_by = "V", fade_start = knobs.fade, fade_end = knobs.fade })
      else nil,
  }
end

return recipe
```

Yours is the same file under your own id (`custom.leaf_blade_wide`), written with `lab_mesh_write`, looked at with `lab_mesh_render`, and added with `lab_node_edit` as its `stage`, as above.

## Refusals

| Code | Meaning |
|---|---|
| `not_found` | A path that names no file. |
| `bad_request` | The input is wrong, as a path that does not end in `.luau`, or a file over the size limit. |
| `replaces_required` | A whole write to a file that exists, without `replaces`; the current hash comes back. |
| `stale` | The file changed since `replaces`; read it again. |
| `no_match`, `many_matches` | An edit's `old` occurs nowhere, or more than once without `all`. |
| `taken`, `full` | A move onto a taken path, or the account holds as many files as it may. |
| `busy` | More changes in a second than the account may make. Try again in a moment. |
| `no_studio` | The render's target is a Studio, and it is not connected. |
