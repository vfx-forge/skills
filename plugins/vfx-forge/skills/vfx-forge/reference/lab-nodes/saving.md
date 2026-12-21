# Saving

On a web target the document is the web Lab's working copy, kept in the user's browser; a project your target holds off screen is kept by the web Lab and written to its row when you release it. On a Studio target it lives in VFX Forge's own storage on the user's machine. Either way, every edit (`lab_node_edit`, `lab_graph_edit`) is one step in the lab's own undo history (in Studio, the lab's undo and redo buttons; Studio's Ctrl+Z does not reach the lab), so an edit never destroys anything. What could lose work is replacing the document (Open, New) or piling edits over work the user never saved. So the user's unsaved work is saved first, by the tools themselves, and there is no way to skip that.

## The rule

Before `lab_node_edit`, `lab_graph_edit`, `lab_node_project` open or new, and a Studio export that changes the document's type:

- If the document is as its project last saved it, or as your own last edit left it, nothing is saved. Your own edits are never saved on the user's behalf.
- Otherwise the user changed it since. If it is linked to a project, it is saved over that project. If not, and it holds anything, it is saved as a new project named "Untitled project" and the document is linked to it.

The answer carries `saved` (`{ id, name }`) whenever this happened. Tell the user, so they know where their work went.

The save waits for nothing the user has to answer. It is refused (`busy`) while the user is in the middle of a drag or has an editor open, since saving then would capture half an edit, and (`loading`) while the asset library is still loading. A save that fails refuses the whole call as `not_saved`, and nothing is changed. On a web target it can also be refused as `conflict`, when the project was saved somewhere else since it was opened: "<name> was saved somewhere else since you opened it. Call lab_target with it again to edit the newer one, or use lab_node_project save_as to keep yours as a copy." A web Lab whose user was signed out refuses as `not_saved` and says to ask them to reload lab.zili.dev and sign in; their work in the Lab is kept.

## Projects

A project is a row in the asset library's projects place: a layer project's row has `type: "project"`, a graph project's `type: "graph"` (reference/lab-nodes/graph.md). `lab_node_project` takes:

- `save`: over the linked project. With no linked project, or one whose row the library no longer holds, it makes a new one, named `name` (default "Untitled project").
- `save_as`: always a new project, named `name` (default the current name plus " copy").
- `open` with `id`: replaces the document with that project's. Find project ids with `library_list` and `place: "projects"`.
- `new`: an empty document, linked to nothing. `type` makes it a `layer` project (the default) or a `graph` project.

`type` means the new project's kind, with `new` only. With `open` the row's kind decides, and a `type` that disagrees is refused as `bad_request` ("this project is a graph project", or layer). With `save` or `save_as`, a `type` that is not the target's kind is refused ("this target holds a graph project", or layer).

On a web target, `open` and `new` work only on the document on screen with no target of yours: while you hold a target they are refused ("use lab_target to work on another project"). Call `lab_target` with the project's row id, or with `project: "new"` (and `type`), instead. On a Studio target, graph projects are refused: `new` with `type: "graph"`, and `open` of a graph project's id.

It answers `{ "project": { "id", "name" } }`, the project the document is linked to afterwards, or `"project": null` when it is linked to none (after `new`; your Studio target is then on no project too, and the project it held is free; on a web target `new` is refused while you hold a target), and `saved` when the user's work was saved first.

Your own unsaved edits are not saved by open or new: they stay one undo away in the lab's own history. Save them with `save` first if they should be kept.

## Exports

An export lands rows in the asset library, not in the lab's history: the lab's undo never takes one back. On a Studio target, to change an export still queued, change the document and export again with `replaces` (reference/lab-nodes/mesh.md, Exporting again) instead of landing a second row beside it: the old row goes in the same step of the library's own undo history, so the user's library undo brings it back. `library_edit`'s `delete` takes away an export of yours you no longer want, also as one library undo step. Neither reaches a row you did not export in this plugin session. On a web target `replaces` is refused as `unavailable`: "replaces works on a Studio target for now: export without it, then delete the rows you no longer want".
