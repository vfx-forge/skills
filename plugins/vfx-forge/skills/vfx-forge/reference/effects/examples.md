# Examples

Each is one complete call, as the tool takes it.

## See what is in the place

```json
{ "tool": "effect_read", "arguments": {} }
```

Then what is under one root, which names each instance's path:

```json
{ "tool": "effect_read", "arguments": { "under": "Workspace.Fx" } }
```

Then one instance, with its descriptions:

```json
{ "tool": "effect_read", "arguments": { "targets": ["Workspace.Fx.Beam"] } }
```

## Add a beam and set it up in one undo step

```json
{
  "tool": "effect_add",
  "arguments": {
    "id": "beam",
    "parent": "Workspace.Fx",
    "values": { "Color": { "gradient": [[0, "#66ccff"], [1, "#ffffff"]], "blend": "oklab" } },
    "modifiers": { "Width0": { "start": [{ "kind": "tween", "from": 0, "to": 2, "duration": 0.3, "curve": "easeOut" }] } }
  }
}
```

## Try a value without changing anything, then keep it

```json
{
  "tool": "effect_preview",
  "arguments": {
    "targets": ["Workspace.Fx.Beam"],
    "values": { "LightEmission": 1 },
    "at": [0, 0.25, 0.5, 1],
    "camera": { "target": [0, 5, 0], "distance": 12 }
  }
}
```

```json
{ "tool": "effect_set", "arguments": { "targets": ["Workspace.Fx.Beam"], "values": { "LightEmission": 1, "Speed": null } } }
```

## Make a custom effect, then fix it

```json
{
  "tool": "effect_code_write",
  "arguments": {
    "name": "Grow",
    "source": "local effect = {}\n\neffect.sdk_version = 1\neffect.id = \"grow\"\neffect.display = { name = \"Grow\" }\neffect.classifier = \"BasePart.Grow\"\n\nfunction effect.params(sdk)\n  return { attributes = { Growth = sdk.knob(2):min(0) } }\nend\n\nfunction effect.emit(sdk, ctx, attrs)\n  local part = ctx.ref\n  local size = part.Size\n  local grow = sdk.getWriter(ctx, part, \"Size\")\n\n  sdk.tween(ctx, sdk.curve(ctx.duration, \"easeOut\"), function(alpha)\n    grow:set(size * sdk.lerp(1, attrs.Growth, alpha))\n  end)\nend\n\nreturn effect\n"
  }
}
```

The answer has `state` and `problems`. To change a line:

```json
{
  "tool": "effect_code_edit",
  "arguments": { "module": "grow", "edits": [{ "old": "sdk.knob(2)", "new": "sdk.knob(3)" }] }
}
```

To move a piece of it into a helper, make the helper inside the effect, then require it from the effect:

```json
{ "tool": "effect_code_write", "arguments": { "under": "grow", "name": "Shape", "source": "local shape = {}\n\nfunction shape.scale(size, growth, alpha)\n  return size * (1 + (growth - 1) * alpha)\nend\n\nreturn shape\n" } }
```

```json
{
  "tool": "effect_code_edit",
  "arguments": {
    "module": "grow",
    "edits": [
      { "old": "local effect = {}", "new": "local shape = require(script.Shape)\n\nlocal effect = {}" },
      { "old": "grow:set(size * sdk.lerp(1, attrs.Growth, alpha))", "new": "grow:set(shape.scale(size, attrs.Growth, alpha))" }
    ]
  }
}
```

Then make an instance and look at it:

```json
{ "tool": "effect_add", "arguments": { "id": "grow", "parent": "Workspace" } }
```

```json
{ "tool": "effect_preview", "arguments": { "id": "grow", "at": [0, 0.5, 1] } }
```
