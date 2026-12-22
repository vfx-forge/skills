# The Asset Lab

Builds textures and meshes for effects out of nodes, and exports them into the asset library. How to make one look good: crafting-forge-textures.

| Looking for | Page |
|---|---|
| A layer project's ops, prop values, tabs, animating | document.md |
| Seeing it, footprints, comparing with a target | rendering.md |
| Exporting, replacing an export, export sizes | exporting.md |
| A graph project | graph.md |
| Mesh tabs, their nodes and materials | mesh.md |
| A mesh generator of your own in Luau | generators.md |
| What is saved when, Open and New | saving.md |

- A **layer project** is tabs, each a stack of cards, with a texture half and a mesh half. A **graph project** is nodes wired on a canvas.
- **The web Lab** (lab.zili.dev, a browser tab signed in to the same account) opens both and is the default target. It renders every texture, whichever target you use, so it has to be open and in front.
- **Studio's Asset Lab,** a window of the plugin, opens layer projects only. Target it only to work on what the user has open there, when they ask for it: `lab_texture`, `compare`, `reference` and `replaces` exist only there, and none is worth taking over their document.
- On a Studio target, edits need the `lab` permission, and a mesh render or a compare `screenshots`. A web target asks for none.

## lab_target

```json
{ "project": "new", "name": "Fire burst" }
```

makes a project of your own, saved as a row at once, beside whatever the user has open, saved or not. Add `"type": "graph"` for a graph project. A project row's id opens a saved one; `"open"` takes the document on the user's screen, which is only right when they asked you to edit it; `"editor": "plugin"` with `studio` is a Studio's Asset Lab.

- It answers a handle. With one target every lab_ call uses it; with several, pass `target`. With none, a call acts on what is on the user's screen.
- One agent a project. `take_over: true` takes one from an agent idle 10 minutes.
- A web target lapses after 60 minutes without a call. `release` it when done.
- Without fields it lists your targets, what can be targeted and who holds what.

## Refusals

| Code | Do |
|---|---|
| `no_web_lab`, `no_engine` | ask the user to open lab.zili.dev, signed in to this account |
| `lab_asleep`, `engine_asleep` | ask them to bring the tab to the front |
| `lab_waiting` | every open tab waits behind Use here: ask them to press it in the one they want |
| `pick_lab` | the Lab is open in two browsers: ask them to close one |
| `lab_old` | ask them to reload the tab |
| `lab_gone`, `no_socket`, `not_ready`, `loading` | try again in a moment |
| `lab_full` | it already serves 3 agents: ask the user to stop one, or wait |
| `lab_stopped` | the user pressed Stop: ask before going on; refused for 10 minutes |
| `name_target` | pass `target` |
| `target_gone` | call `lab_target` again |
| `project_busy` | the message names the holder: pass that target when it is yours, else take another project |
| `no_studio` | a Studio target needs the plugin's MCP bridge on, a web export a Studio with VFX Forge open |
| `no_library` | the Lab has not sent its node list: it is closed or still loading |
| `unavailable` | the web target does not do that (`compare`, `replaces`), or the plugin's Lab window did not open; the message says which |
| `busy` | the user is in the middle of an edit, or a save or export is running |
| `not_saved`, `conflict` | saving.md |
| `bad_request` | each problem is named by op number, and nothing was written; or this is the other kind of project |
| `not_applicable` | an empty tab |
| `failed` | the message names the card or the reason |
| `timeout` | a Studio export may still be rendering: read `lab_node_read`'s `export` before trying again |
| `plugin_old` | the user has to update the plugin |
