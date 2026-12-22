# Custom effect code

Read sdk.md before writing a module. With a sync running, code is easier as files under `effects/` (files.md, Code files).

- `effect_code_read` answers a module's source, its `hash`, `state` (`ok`, `failed` with `problems` at their lines, `pending`: read again) and `helpers`.
- `effect_code_edit` replaces exact text, in order, all or nothing. Each `old` occurs once, or takes `all: true`.
- `effect_code_write` without `module` makes a new effect in `ReplicatedStorage.VFXForge.Effects`, from the template or your `source`. With `module` it replaces the whole source and needs `replaces`, the hash you last read. `SDK` is reserved. At most 150,000 bytes.

Every write answers the new hash and the effect's load state. `stale` on a whole write can also mean the user's script tab holds changes: use `effect_code_edit`, which applies to the editor's text.

A new effect: write it, fix `problems` until `state` is `ok`, `effect_add` an instance, preview it.

**Helpers** are ModuleScripts inside the module: `effect_code_write` with `under` (the effect or another helper) and `name`. The effect requires one as `require(script.Easing)`. Read and edit them by path; every verdict is the effect's load after the write. A require that climbs out of the effect does not resolve.
