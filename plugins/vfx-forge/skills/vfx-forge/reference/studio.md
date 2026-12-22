# The studio_ tools

## What each permission covers

| Permission | Covers |
|---|---|
| `screenshots` | pictures of the 3D view, library and theme previews |
| `run_code` | Luau in a sandbox |
| `place` | reading and changing the place from code, Studio's interface included, and putting in what the code made; swapping a MeshPart's mesh; plain nodes of an effect file |
| `edit_scripts` | changing a script. Without it a script your code changed is put back and the call refused |
| `generate` | EditableImage and EditableMesh in code |
| `network` | HTTP requests in code |
| `upload` | putting assets on Roblox |
| `effects` | adding, setting and previewing effects, applying library rows |
| `effect_code` | writing custom effect code |
| `library` | scanning, importing and editing library rows |
| `lab` | editing and exporting in Studio's own Asset Lab |
| `themes` | changing themes |
| `local_sync` | `effect_sync`, whose files still need `effects`, `place` or `effect_code` |

A grant lasts until the plugin unloads or the user blocks it.

## Which Studio answers

With several open, `studio_target` picks one, and every session of your client shares the choice. When it closes, a Studio takes its place only with the same place open, as after a reload. Any other answers `studio_gone`: look at `studio_list` before you pick, since your edits land in whatever that one has open.

## studio_execute_luau

For what no other tool does. It runs in a sandbox with no `plugin` or `script` global, is stopped after 14 seconds, and nothing it started outlives the call. Without `place` the place looks empty.

- **Setting a `Parent` inside the place fails.** `place(child, parent)` puts a tree of new instances in, `place(existing, newParent)` moves one. They land when the code returns without raising, as one undo step. Neither takes a script, and the parent has to be in the place.
- Move an instance with `place` alone. One whose `Parent` you set to nil first is lost to undo.
- Never call `ChangeHistoryService:Undo` from code: it takes back many steps, the user's among them, and brings back nothing that was destroyed.
- **Answers:** the returned values as text, up to about 150,000 characters in all (`returns_cut` names the ones cut), the logs, how many instances were placed, and `unplaced` with why. Return short tables of what you need, not whole trees.

## Screenshots

`studio_screenshot` pictures the 3D view only, never Studio's windows or the plugin's. A `camera` moves the view for that picture and is put back. `studio_screenshot_crop` reads the same frame again, closer, from its full size pixels. For an effect in motion use `effect_preview`.

## Notifying the user on Windows

A toast from Windows PowerShell 5.1, just before `studio_request_permission` (from bash: `powershell.exe -NoProfile -Command '<script>'`):

```powershell
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] > $null; $x = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02); $t = $x.GetElementsByTagName("text"); $t.Item(0).AppendChild($x.CreateTextNode("VFX Forge")) > $null; $t.Item(1).AppendChild($x.CreateTextNode("Studio is asking for a permission")) > $null; [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe").Show([Windows.UI.Notifications.ToastNotification]::new($x))
```
