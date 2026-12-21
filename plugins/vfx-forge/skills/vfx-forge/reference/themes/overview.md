# Themes

A VFX Forge theme is the look of the plugin in the user's Studio: a named set of styles, and the active theme's current style colors every window, panel, popup and control the plugin draws. The theme_ tools list, read, write, switch to, delete and import themes, and preview the active one on a board of the plugin's own components. They act through the plugin once its Studio Bridge is on, and need no Lab tab.

## The tools

| Tool | What it does | Permission |
|---|---|---|
| `theme_list` | Every theme (name, builtin, active, current_style, its style names) and the backups (id, name, kind, at). | none |
| `theme_read` | One theme in full: every style's config as stored, or one style with `style`. | none |
| `theme_edit` | Runs ops on one theme, all or nothing: create, rename, add_style, remove_style, rename_style, select, set. | `themes` |
| `theme_apply` | Switches the plugin to a theme, at its current style or a style you name. | `themes` |
| `theme_delete` | Deletes a theme after storing a backup, and answers the backup's code. | `themes` |
| `theme_import` | Adds a theme from an export string or from a backup's id, and answers its link backgrounds' states. | `themes` |
| `theme_preview` | A picture of the active theme on the board, over a backdrop you pick. | `screenshots` |

`themes` is Ask by default. A call that answers `permission_required` names the rows it needs: call `studio_request_permission` with them (`["themes"]`, or `["screenshots"]` for the preview) and wait while the user answers in Studio. `permission_blocked` means the user has turned that row off in VFX Forge's settings: tell them, do not retry.

## Every write switches to its theme

`theme_edit`, `theme_apply` and `theme_import` leave the theme they touched active and applied in the user's Studio, at that theme's current style. The switch stays after you are done, exactly as if the user had picked the theme; nothing puts the previous theme back. That is why `theme_preview` always shows the active theme: it is the one you just wrote. Deleting the active theme puts the plugin on the built-in default look until a theme is applied again.

## Built-in themes

A theme with `builtin: true` (the one named Default) is never edited or deleted. To change one, duplicate it: a `create` op with `from` set to its name makes a copy that is yours, its Studio-bound colors turned into plain hexes, and the rest of the ops in that call edit the copy.

## Two themes of one name

The theme editor in Studio can save two themes with the same name; `theme_list` lists both. A write never guesses between them: `theme_edit`, `theme_apply`, `theme_delete` and a `create` whose `from` names that name are refused (`bad_request`, "2 themes are named ...; rename one first"). To get out, call `theme_edit` with `theme`, `index` (the 1-based place in `theme_list`'s `themes` of the one you mean) and a `rename` op. `index` is used only to pick between themes of the name, and one that does not point at a theme of that name is refused. `theme_read` of a shared name reads the first of them.

## Backups

- The first change this plugin session to an existing theme stores that theme as it was, before the write, marked `edited`. Later changes to it in the same session store nothing more, so a run of tweaks does not push older backups out. A theme the user deleted and made again, or one that came back from a cloud restore, counts as a new theme and is stored again before your first change to it.
- A delete always stores the theme first, marked `deleted`, and its answer carries the backup's `code`. No backup, no delete: a backup that cannot be stored refuses the call (`failed`) and nothing is written. A backup's code is at most 150000 characters; a theme whose code is longer cannot be backed up, so its first edit and its delete are refused that way.
- The last 10 backups are kept, edits and deletes together, newest first. `theme_list` lists them with their `id`, `name`, `kind` and `at` (Unix seconds).
- To restore one, call `theme_import` with `backup` set to its id. It lands as a new theme (as `Name (1)` when the name is taken) and becomes the active theme. To let the user restore one by hand, give them the `code` from `theme_delete`: the theme list's Import takes it.

## The loop

1. `theme_list`, then `theme_read` the theme the user means (one style at a time with `style` when it is large).
2. A built-in theme: `create` a copy of it first.
3. `theme_edit` with the ops (read reference/themes/format.md). It switches to the theme.
4. Read the answer's `links` (read reference/themes/backgrounds.md): `asking` means the user is being asked about a host in Studio, or chose Allow once for it (that link may already be showing).
5. `theme_preview` on each backdrop, `bright`, `dark` and `busy`, and read `missing` and `links` (read reference/themes/checking.md).
6. Change what reads badly and preview again, until every surface reads well on all three.

Read reference/themes/format.md before the first edit, reference/themes/backgrounds.md before writing a link, reference/themes/translucency.md before setting any transparency, and reference/themes/checking.md before judging a preview.

## Refusals

| Code | Meaning |
|---|---|
| `unavailable` | The theme list has not started yet. Try again in a moment. |
| `not_ready` | VFX Forge is still starting in Studio. Try again in a moment. |
| `busy` | A prompt is open in Studio (a permission prompt, or "Load a background?"), or the user has the theme editor open ("Close the theme editor first."). Ask the user, then call again. From `theme_preview`: the theme changed while the board was captured; preview again. |
| `bad_request` | The input is wrong; the message names the op and the path. Nothing was written. |
| `not_found` | A theme, style or backup that does not exist. `theme_list` names them. |
| `failed` | A backup could not be stored (nothing was written), or the board could not be drawn. |
| `too_small` | Studio's viewport cannot hold the board's largest window (about 424 by 390 pixels at interface scale 1). Ask the user to make the viewport larger, then preview again. |
| `too_large` | The answer would be too large to send: read one style at a time. |
