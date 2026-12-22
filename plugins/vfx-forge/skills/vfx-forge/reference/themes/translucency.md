# Translucency

A translucent theme lets whatever is behind a window show through it: the 3D viewport, Studio, another window. Every transparency is 0 (opaque) to 1 (invisible); a value outside that refuses the edit.

## The keys

| Key | What it makes see-through |
|---|---|
| `color_transparencies.base` | The window body's fill (`colors.base`). The main dial of a translucent theme. |
| `color_transparencies.surface` | Cards, panels, right-click menus and dropdown lists (`colors.surface`). |
| `color_transparencies.overlay` | Buttons, inputs and other controls (`colors.overlay`). |
| `color_transparencies.highlight` | Hovered and selected rows (`colors.highlight`). |
| `color_transparencies.primary`, `color_transparencies.secondary`, `color_transparencies.tertiary` | Accent fills. |
| `color_transparencies.toggle_button` | The window buttons on the viewport toolbar. |
| `stroke_transparencies.primary`, `stroke_transparencies.overlay`, `stroke_transparencies.highlight` | Outlines in those colors. |
| `text_transparencies.text`, `text_transparencies.muted`, `text_transparencies.subtle`, `text_transparencies.contrast`, `text_transparencies.foreground` | Text in those colors. |
| `tooltip_transparencies.background`, `tooltip_transparencies.text` | Tooltips. |
| `windows.<layer>.transparency` | A layer's picture, which draws over the body's fill (read reference/themes/format.md). |

A fill picks its transparency by its color key, so a fill in `colors.surface` takes `color_transparencies.surface`. What shows through is sharp unless the layer's `blur` is set (reference/themes/format.md, Layer fields).

## The text shadow

`text_shadow` draws a soft shadow behind every glyph in `colors.shadow`. It is invisible over a dark backdrop and is what carries light text over a bright one, so a translucent theme or one with a bright picture wants it on.

- `text_shadow.transparency`: 1 is off (the default), 0 is full strength. 0.3 to 0.6 is a good start.
- `text_shadow.blur`: how far it spreads past the glyph, in screen pixels (4 by default). Keep it small: a wide blur over body text reads as a smudge.
- `text_shadow.offset`: straight down, in screen pixels (1 by default).

## What goes wrong

- **Light text over a bright backdrop.** White text on a window at `color_transparencies.base` 0.5 over a bright sky is gone. Keep the body's transparency moderate (about 0.4 at most for light text), turn the text shadow on, and check the `bright` backdrop.
- **Busy backdrops.** Detail behind a translucent window fights small text. Check the `busy` backdrop; raise `color_transparencies.base` toward opaque, or darken the fill, until the smallest text reads.
- **Stacked fills.** A card in a window shows the backdrop through both. If the steps are all equally see-through, the card's edge disappears: keep the ladder (`colors.base`, `colors.surface`, `colors.overlay`) apart, and make each step up less transparent than the one under it.
- **Popups over windows.** Menus, dropdown lists and tooltips open over other windows, so a translucent `colors.surface` or tooltip background shows the busy window under them, behind a menu's picture as well. Keep `color_transparencies.surface` and `tooltip_transparencies.background` low.
- **Shared hexes.** A fill finds its transparency through its color key, and when two keys hold the same hex it can take the other key's transparency. In a translucent theme give `colors.base`, `colors.surface`, `colors.overlay`, `colors.highlight` and the text colors each a hex of its own, even if they differ by one step.
- **See-through text.** Text transparency above about 0.2 reads as disabled. Leave `text_transparencies` near 0 unless the user asks.
