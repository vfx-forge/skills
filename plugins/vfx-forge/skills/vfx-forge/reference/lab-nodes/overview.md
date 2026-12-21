# The Asset Lab

The Asset Lab builds textures for game VFX (a sprite sheet or a sequence of frames) from nodes: a generator such as a circle or rays, then effects such as a tint or a twirl. It exports a texture as a frame flipbook or sprite, a mesh tab's Material card as a Material, or a mesh as a shape alone, or both. Its mesh half builds a 3D mesh the same way (read reference/lab-nodes/mesh.md).

It holds two kinds of project:

- A **layer project**: each tab a stack of cards, the first drawn first, plus a mesh half. Its document is in reference/lab-nodes/document.md.
- A **graph project**: nodes wired on a canvas, in tabs, with a texture half and a mesh half. Read reference/lab-nodes/graph.md.

The Asset Lab runs in two places, and the lab_ tools reach either through a target (see lab_target below):

- **The web Lab** (lab.zili.dev), in a browser signed in to the same account. This is the default target. It opens both kinds of project, and graph projects open nowhere else.
- **Studio's Asset Lab**, a window of the VFX Forge plugin. It opens layer projects only. It is the short path for a quick edit of a layer project the user has open in Studio.

The web Lab is also where WGSL node files are written, with the lab_shader_ tools; the Asset Lab uses those nodes but does not edit their code. When the user says "the lab", ask which they mean if it is not clear.

Textures always render in the web Lab, whichever target you use: a browser tab signed in to the same account has to be open on lab.zili.dev. Keep that tab in front while rendering: a background tab renders slowly or not at all. A Studio target's mesh half builds without it, all but the texture tabs a Material node wears.

## The tools

| Tool | What it does | Permission on a Studio target |
|---|---|---|
| `lab_node_catalog` | Every stage the renderer offers; with `ids`, those stages' props: each one's type, default, start and bounds. On a graph project also each stage's ports and the Tab Input (reference/lab-nodes/graph.md). | none |
| `lab_node_read` | A layer project's document: settings, texture and mesh tabs, entries, the linked project, and whether the user has unsaved work; with `tabs`, `keys` or `props: false`, only part of it. | none |
| `lab_node_render` | Up to 16 frames of a layer project's texture tab as one picture with each frame's footprint, optionally paired with a target texture and scored against it; or a mesh tab from four sides at one frame. | none (`screenshots` for a mesh tab or a compare) |
| `lab_node_edit` | Adds, removes, moves, sets and animates a layer project's entries, edits tabs, and sets the type and each half's fps and duration (and a texture tab's own), as one step in the lab's own undo history. | `lab` |
| `lab_graph_read`, `lab_graph_edit`, `lab_graph_render` | The same for a graph project, on a web target alone (reference/lab-nodes/graph.md). | (web only) |
| `lab_node_export` | Renders the final frames, builds the mesh or mesh sequence, or both: the shape and then a Material of its Material card. On a graph project, one output. Lands temporary rows of the asset library, queued for upload. | `lab` |
| `lab_node_project` | Save, Save as, Open and New. | `lab` |
| `lab_node_fold` | Folds a layer project's cards shut or opens them, by entry key. | `lab` |
| `lab_mesh_read` | A custom mesh generator's source, hash, line count and verdict; with `lines` or `search`, only part of the source. | none |
| `lab_mesh_write` | A new custom mesh generator, or a file's whole source. | none |
| `lab_mesh_edit` | Text replacements in a generator's file. | none |
| `lab_mesh_render` | A generator's file built and drawn from four sides: in the target's Studio, or in the web Lab for a web target. | `lab` |
| `lab_mesh_delete` | A generator's file to Recently deleted, unless a saved project or a recipe still uses it. | none |

Permissions are Studio's: a web target asks for none.

The lab_mesh_ tools write the custom generators the mesh half can use, `.luau` files in the account beside the web Lab's `.wgsl` ones: read reference/lab-nodes/generators.md before writing one.

On a Studio target, every lab_node_ tool but `lab_node_read` opens the Asset Lab window if it is shut and waits for it, and `lab_node_read` never opens it. A Studio export also opens the asset library on its uploads, where the user can watch it render, and closes an Export dialog the user had open.

## The loop

1. `lab_target` for a web target: `{ "project": "new", "name": "Fire burst" }` for a new layer project (add `"type": "graph"` for a graph project), a project's row id for a saved one, or `"open"` for what is on screen.
2. `lab_node_catalog` once to learn the stages, then with `ids` for the props of the ones you will use.
3. `lab_node_read` to see what the document holds (`lab_graph_read` on a graph project). On a long document, read the tab or the cards you are working on (`tabs`, `keys`), and `props: false` for its shape alone.
4. `lab_node_edit` to build or change the stack: one tab per part of the look, put together on a last tab (reference/lab-nodes/document.md, Building with tabs). On a graph project, `lab_graph_edit`.
5. `lab_node_render` a few frames and look at the picture (`lab_graph_render` on a graph project).
   To remake a texture, pass `compare` (its library row id or asset id): each frame lands beside the target's, with match and overlap scores. Match each frame's footprint (how much of the cell it covers, its box) before its shape: an emitter's Size and Brightness are tuned to it. `compare` and `reference` are read in Studio, so they need a Studio target (see lab_target).
6. Change and render again until it looks right.
7. `lab_node_export` when it is done, then `library_upload` each row it answers in `rows` to upload it to Roblox (or leave them queued for the user's Upload all). On a Studio target, to fix an export still queued, change the document and export again with `replaces` (its row ids) rather than landing a second row beside it; `library_edit`'s `delete` takes away one you no longer want. Read vfx-forge skill, reference/library/overview.md for the asset library.

Read reference/lab-nodes/document.md for the shapes `lab_node_read` answers and `lab_node_edit` takes, reference/lab-nodes/graph.md for graph projects, reference/lab-nodes/mesh.md for the mesh half, reference/lab-nodes/generators.md before writing a custom mesh generator, and reference/lab-nodes/saving.md before anything that saves or opens.

## The web Lab and Studio

A layer project behaves the same on both targets, with these differences on a web target:

- `compare` is refused as `unavailable` ("compare needs a connected Studio to read the asset's pixels."), and `reference` as `bad_request`: both are read in Studio.
- `lab_node_export` saves through Studio, as the web Lab's own Save in Studio does: VFX Forge must be open in a Studio signed in to the same account (`no_studio` otherwise). Its rows land in Studio's asset library and answer `project: null`. `replaces` is refused as `unavailable`. An export does not change the document's type, and `lab_node_read` has no `export`: a save still going after about 4.5 minutes answers `rendering: true`, and its rows land in the library when done.
- `lab_node_project` `open` and `new` are refused while you hold a target ("use lab_target to work on another project"): call `lab_target` with the project's id, or with `project: "new"`.
- A mesh tab's render with `preview: "material"` is drawn flat, and `note` says so.

## Refusals

| Code | Meaning |
|---|---|
| `no_web_lab` | No web Lab tab is open for this account. Ask the user to open lab.zili.dev signed in to it. For a quick edit of a layer project, Studio's Asset Lab is the other way (see lab_target). |
| `lab_waiting` | The web Lab is open, but every tab is waiting behind Use here. Ask the user to press Use here in the tab they want to work in. |
| `lab_asleep` | The web Lab tab is asleep. Ask the user to bring it to the front, then try again. |
| `pick_lab` | The web Lab is editing in two browsers. Ask the user to close the Lab in one of them. |
| `lab_old` | The web Lab tab is out of date. Ask the user to reload it. |
| `lab_gone` | The web Lab tab closed during the call. Try again. |
| `lab_full` | The web Lab already serves 3 agents' projects. Ask the user to press Stop on one in the web Lab's list of editing agents, or wait. |
| `name_target` | You hold several Lab targets: pass `target` on every lab_ call. |
| `unavailable` | The lab has not started, its build failed (the message gives the reason), or its window did not open: VFX Forge's interface may be turned off, and the message says so when it is. On a web target, also what the web Lab does not do yet (`compare`, `replaces`); the message says which. |
| `not_ready` | VFX Forge is still starting in Studio. Try again in a moment. |
| `no_library` | The renderer has not sent its node library: the web Lab is not open, or has not loaded it yet. |
| `no_engine` | Nothing is rendering: the web Lab is not open in a browser signed in to this account. Ask the user to open it. |
| `engine_asleep` | The web Lab is open, but its tab is asleep in the background. Ask the user to bring it to the front. |
| `no_socket` | Studio's Asset Lab has no connection to the renderer yet. Try again in a moment; if it keeps happening, ask the user to check that VFX Forge is signed in. |
| `no_studio` | No Studio is connected: a Studio target needs the plugin's MCP bridge on, and a web export needs VFX Forge open in Studio to save into. |
| `busy` | A permission prompt is open, the user is in the middle of an edit (a drag, an open editor), or an export or a save is already running. Try again in a moment. |
| `loading` | The asset library is still loading, or a project's document has not arrived yet, so the user's work cannot be saved first. |
| `not_saved` | The user's unsaved work could not be saved first, so nothing was changed. |
| `conflict` | The project was saved somewhere else since it was opened (reference/lab-nodes/saving.md). |
| `not_found` | A project id the library does not hold, or a tab, an output or a node the document does not hold. |
| `not_applicable` | An export of an empty tab or an empty mesh tab. |
| `bad_request` | The input is wrong; the message names each problem, by op number for an edit. Nothing was written. Also a tool of the other kind of project ("this target holds a graph project: use lab_graph_read, lab_graph_edit and lab_graph_render"). |
| `not_agent_export` | A `replaces` row that is not an export `lab_node_export` answered you in this plugin session, still queued: the user's own rows, imports and uploaded rows are never replaced. Nothing was rendered. |
| `plugin_old` | The user's VFX Forge plugin is from before what the call asks (`lab_node_export`'s `replaces`, or a graph project's export: "Update the plugin to save graph project results."). Ask them to update it from the launcher; nothing was sent to it. |
| `failed` | An export that did not finish, or a render that got no frame back; the message says why (a tab that does not compile names its cards' errors, and only a render that got no answer in time suggests bringing the web Lab's tab to the front). |
| `too_large` | An answer too large to send. |
| `timeout` | No answer came in time. A Studio export may still be rendering: check `lab_node_read`'s `export` before trying again. |
| `project_busy` | Another agent's Lab target holds the project, or one of your own does (the message names it: pass that target). Pick another project, ask the user to press Stop on a web one, or wait; once the holder has sat idle 10 minutes, `lab_target` with `take_over: true` takes it, keeping the work in it. |
| `target_gone` | The target ended: released, taken over by another agent, a web target idle 60 minutes, or the document moved off screen. A Studio target lasts while its Studio stays connected. Call `lab_target` again. |

## lab_target

`lab_target` chooses what the lab_ tools edit, and answers a handle to pass as `target` on every lab_ call, `lab_node_export` included (what it lands is its `lands`; its old `lab_target` for the handle, and `target` for what lands, are still taken for now). Without `target`, a call uses your only target; while you hold none, it acts on the document on the web Lab's screen and takes no lock.

- Without fields it answers your targets, what can be targeted (the web Lab's state, each Studio with its place, `placeId` and what its Asset Lab holds) and who holds what. A Studio's `lab` counts `tabs` and `cards` across both halves, and each half apart in `texture` and `mesh` (`{ tabs, cards }`); an older plugin says only the totals.
- The web Lab is the default: leave `editor` out. `project` is `open` (the default, the document on screen), `new` (a new empty project, named `name`) or a project row's id. `type` (`layer`, the default, or `graph`) is the new project's kind, with `new` only; with `open` or an id the project's own kind decides, and a `type` that disagrees is refused as `bad_request`, "this project is a graph project" (or layer). Take a project of your own when other agents work in the Lab too.
- For a quick edit of a layer project the user has open in Studio, call `lab_target` with editor plugin (`studio` picks one of several Studios). Graph projects are refused there.
- One agent per project: a project another agent holds is refused `project_busy`, which says what you can do. `take_over: true` takes a project, or a place in a full web Lab, from an agent idle 10 minutes or more, or from a target of yours, keeping the work in the document; the other agent's next call is told.
- A Studio target lasts while its Studio stays connected; a web target lapses after 60 minutes without a call. `release` drops a handle and its lock; a web project not on screen is saved to its row first.
