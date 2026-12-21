---
name: vfx-forge
description: "Use when working with VFX Forge in Roblox Studio through its MCP tools: effects, their values and custom effect code (effect_), effect files synced from disk (.fx.json, effect_sync), the Asset Lab's layer and graph projects and mesh generators (lab_node_, lab_graph_, lab_mesh_; the web Lab first, Studio's Asset Lab for a quick edit), the web Lab's WGSL shader nodes (lab_shader_), the asset library (library_), themes (theme_), or the Studio connection and its permissions (studio_)."
license: LicenseRef-VFX-SL-1.0 (see LICENSE.txt)
metadata:
  version: "2026.12.28"
---

# VFX Forge

The VFX Forge MCP's tools act in the user's open Roblox Studio through the VFX Forge plugin, and in the web Lab (lab.zili.dev) through the browser. This skill is their reference: what each call takes, answers and refuses. For the craft, use `crafting-forge-vfx` (effects) and `crafting-forge-textures` (textures). Tool names here leave out the prefix your client adds, the name the server was added under.

## Connecting

- Once per session, call `guide`. It names the oldest skill version the tools are written for: if this file's `metadata.version` is older, tell the user to update the skills.
- Start with `studio_ping`: whether Studio answers, the plugin's version, the place, and each permission as held, ask or blocked. The plugin's MCP bridge has to be on in its settings.
- With several Studios open, `studio_list` names them and `studio_target` picks the one your studio_ tools reach.
- `lab_shader_render`, `lab_image_import`, `lab_sync` and the Asset Lab's tools (lab_node_, lab_graph_) need lab.zili.dev open in front, in a browser signed in to the same account. The Asset Lab tools work in the web Lab by default, where layer and graph projects are made; `lab_target` points them at Studio's Asset Lab for a quick edit of a layer project (reference/lab-nodes/overview.md).

## Permissions

A Studio tool that answers `permission_required` names the permissions it needs. Ask for all the task needs in one `studio_request_permission` call; it waits up to five minutes while the user answers a prompt in Studio. `no_answer`: the prompt is still open, ask the user to answer it and call again. `permission_blocked`: the user turned it off, tell them and do not ask again.

The user may not be looking at Studio, so before that call:

1. Say in your reply that Studio is showing a permission prompt for them.
2. Where you can run commands, send a desktop notification just before the call:
   - Linux: `notify-send "VFX Forge" "Studio is asking for a permission"`
   - macOS: `osascript -e 'display notification "Studio is asking for a permission" with title "VFX Forge"'`
   - Windows, a toast from Windows PowerShell 5.1 (from bash: `powershell.exe -NoProfile -Command '<script>'`):

```powershell
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] > $null; $x = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02); $t = $x.GetElementsByTagName("text"); $t.Item(0).AppendChild($x.CreateTextNode("VFX Forge")) > $null; $t.Item(1).AppendChild($x.CreateTextNode("Studio is asking for a permission")) > $null; [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe").Show([Windows.UI.Notifications.ToastNotification]::new($x))
```

## Effect files

Effects can live in a project folder: a `.fx.json` file per tree of instances, custom effect code as `.luau`. Run a reference forge-sync server there (`https://mcp.zili.dev/sync/server.mjs`, `.py` or `.ps1`), get `local_sync` with `studio_request_permission`, then call `effect_sync` with the port and secret it printed. Studio applies each file as you save it with your own edit tools. Read vfx-forge skill, reference/effects/files.md first.

## Reference

Read an area's `overview.md` before its other files. Paths are relative to this skill's folder.

| File | What it covers |
|---|---|
| reference/effects/overview.md | Start here: the effect_ tools, the loop, paths, permissions, errors. |
| reference/effects/values.md | Values and modifiers: names, types, curves, gradients, lanes, descriptions. |
| reference/effects/mesh.md | The mesh effect (forge_mesh): rows, curves, forces, collision, flipbooks, Motion (Path, States). |
| reference/effects/lightning.md | The lightning (forge_lightning): rows, forks, timing, the Bolt and EmitAlong folders. |
| reference/effects/animator.md | The Property Animator: one property driven by modifiers (light flashes, color tweens). |
| reference/effects/spin.md | The spin model (model_spin): a Model turned and scaled per emit. |
| reference/effects/screen.md | The Screen Effect: a part held over the whole view. |
| reference/effects/shockwave-line.md | The Shockwave Line and the Shockwave Attachment's ray rows. |
| reference/effects/trail.md | The Trail as an effect: its window and flipbook rows. |
| reference/effects/sdk.md | Writing a custom effect module. Read before effect_code_write. |
| reference/effects/sample.luau | A complete custom effect module, the one sdk.md names. |
| reference/effects/files.md | Effect files on disk, synced into Studio by a forge-sync server. |
| reference/effects/examples.md | Complete calls: a beam, its preview, a custom effect made and edited. |
| reference/lab-nodes/overview.md | Start here: the Asset Lab, web and Studio targets, layer and graph projects, the loop, refusals. |
| reference/lab-nodes/document.md | A layer project's document, prop values, every lab_node_edit op, render and export. |
| reference/lab-nodes/graph.md | Graph projects: the document, ports, tabs and the Tab Input, the lab_graph_ tools, caps, exporting. |
| reference/lab-nodes/mesh.md | The mesh half: nodes, tabs, rendering, exporting, game-ready meshes. |
| reference/lab-nodes/generators.md | Custom mesh generators (lab_mesh_ tools), with a complete example. |
| reference/lab-nodes/saving.md | How the user's unsaved work is kept before a tool writes; projects. |
| reference/shaders/overview.md | Start here: the WGSL node format, lab_shader_ tools, scratch, node files on disk (lab_sync), rules. |
| reference/shaders/annotations.md | Every @node, @preview and knob annotation and key. |
| reference/shaders/reference.md | Every prelude helper's signature and doc. Long: look names up. |
| reference/shaders/examples.md | Four complete nodes: beam, trail fade, UV sway, gradient spark. |
| reference/library/overview.md | Start here: what the library holds, the library_ tools, refusals. |
| reference/library/assets.md | Row shapes, places, flipbook halves, kind tags, what applying writes. |
| reference/library/importing.md | Importing the user's assets: selection, ids, scans, flipbooks. |
| reference/library/organizing.md | library_edit's ops: names, folders, tags, settings, merge, split. |
| reference/library/uploads.md | Temporary rows, uploading, converting, the agreement, jobs. |
| reference/themes/overview.md | Start here: what a theme is, the theme_ tools, backups, refusals. |
| reference/themes/format.md | Styles, every style key, background layers, theme_edit values. |
| reference/themes/backgrounds.md | Link backgrounds: GIF, PNG, JPEG, limits, the host prompt, settings. |
| reference/themes/translucency.md | Transparency keys, the text shadow, bright or busy backdrops. |
| reference/themes/checking.md | The preview board, backdrops, the color ladder, judging a theme. |
