---
name: vfx-forge
description: "Use when working with VFX Forge in Roblox Studio through its MCP tools, or when one of its calls is refused or answers something unclear: effects and effect files (effect_, .fx.json), the asset library (library_), the Asset Lab, its textures, graphs and meshes (lab_), WGSL shader nodes, plugin themes (theme_), and the Studio connection and its permissions (studio_). Making an effect or a texture look good is crafting-forge-vfx and crafting-forge-textures."
license: LicenseRef-VFX-SL-1.0 (see LICENSE.txt)
metadata:
  version: "2026.12.30"
---

# VFX Forge

Where things live and how to connect. To make an effect, start with `crafting-forge-vfx`; to make a texture or a mesh, with `crafting-forge-textures`. The pages here are lookups: open one when you use that thing. Tool names leave out the prefix your client adds.

## Connecting

- Once a session call `guide`: it names the oldest skill version the tools are written for. If `metadata.version` above is older, tell the user to update the skills.
- `studio_ping` says whether Studio answers and holds each permission as held, ask or blocked. No answer: ask the user to open Studio and turn on the MCP bridge in VFX Forge's settings.
- Several Studios open: `studio_list`, then `studio_target`.
- **The Lab** is a browser tab, lab.zili.dev, open in front and signed in to the same account. It renders every texture and reads every pinned reference. `lab_target` with `project: "new"` and a `name` gives you a project of your own; what the user has open is not touched.

## Permissions

`permission_required` names what a tool needs. Ask for all the task needs in one `studio_request_permission` call. It waits up to five minutes on a prompt in Studio, and the user may not be looking there, so first say in your reply that Studio is asking, and send a desktop notification where you can run commands: `notify-send "VFX Forge" "Studio is asking for a permission"` on Linux, `osascript -e 'display notification "Studio is asking for a permission" with title "VFX Forge"'` on macOS, the script in `reference/studio.md` on Windows.

- `no_answer`: the prompt is still open. Ask the user to answer it, then call again.
- `denied`: they said no. Ask again only when they tell you to.
- `permission_blocked`: they turned it off. Tell them, and do what does not need it.

## Refusals every tool shares

A refusal starts with its code and says what to do. Read it before calling again: the same call gets the same answer.

| Code | Do |
|---|---|
| `busy` | A prompt is open, the place is running, or another call is still going: wait, then call once |
| `timeout` | It may have landed: read before repeating a write |
| `not_found` | Take the path or id from a read, never from memory |
| `stale` | Read again and pass the new hash |
| `plugin_old` | The user has to update the plugin; use the older way the message names |
| `studio_gone`, `pick_studio` | `studio_list`, then `studio_target` the one with your place open |
| `no_engine`, `no_web_lab` | Ask the user to open lab.zili.dev in front |
| `lab_stopped` | The user pressed Stop in the Lab: ask before going on. Refused for 10 minutes |
| `project_busy` | The message names the holder: pass that `target` when it is yours, else take another project |

Send picture calls one after another, never several at once: Studio draws one at a time, and waiting counts against each call's own time.

## Pages

| When | Open |
|---|---|
| Running Luau in Studio, a screenshot, what each permission covers | `reference/studio.md` |
| Which effect tool, its refusals, and every effects page | `reference/effects/overview.md` |
| An effect as a file on disk | `reference/effects/files.md` |
| Writing values and modifiers | `reference/effects/values.md` |
| Finding, reading, applying, importing or uploading an asset | `reference/library/overview.md` |
| Making, rendering or exporting a texture or mesh, mesh generators, which Lab | `reference/lab-nodes/overview.md` |
| A WGSL node | `reference/shaders/overview.md` |
| A plugin theme | `reference/themes/overview.md` |
