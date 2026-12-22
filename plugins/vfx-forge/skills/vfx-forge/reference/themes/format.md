# The theme format

## Themes and styles

A theme is `{ name, builtin, active, current_style, styles }`. `styles` maps a style's name to `{ index, config }`: `index` orders the styles, and `config` is everything below. `current_style` names the style the plugin shows while the theme is active, and at most one theme is active. A theme keeps 1 to 32 styles; a theme's name and a style's name are at most 64 characters each. `theme_read` answers every style's `config` as it is stored.

## The style keys

| Key | What it styles | Value |
|---|---|---|
| `font` | Every label's font. | A font family's asset, `rbxassetid://<id>`, or a family path such as `rbxasset://fonts/families/GothamSSm.json`. One that does not load falls back to the default. |
| `mono` | Text that lines up in columns: counts, the values in the curve and gradient inputs, link fields, the Asset Lab's numbers. | Same as `font`. |
| `hover_scale` | How a hovered fill's color changes: its lightness (Oklab L) is multiplied by this, so a hovered button, tile or row turns lighter above 1 and darker below 1. | A number, 1.08 by default (8% lighter); 1 means no change. |
| `hover_scale_light`, `overlay_line_light` | For a style whose colors follow Studio, under Studio's light themes: the hover scale there, and how see-through the overlay's lines are. | 0 and -1 mean unset; leave them. |
| `text_sizes.nano`, `text_sizes.mini`, `text_sizes.base`, `text_sizes.title_bar`, `text_sizes.title`, `text_sizes.special` | Text sizes, smallest to largest. `text_sizes.mini` is the most used body size and `text_sizes.nano` the small print; `text_sizes.title_bar` sizes window and card title bars, `text_sizes.title` headings, and `text_sizes.special` oversized glyphs and large headings. | Pixels at interface scale 1. |
| `rounding.base`, `rounding.mini`, `rounding.nano` | Corner radii, largest to smallest: `rounding.base` for cards, tooltips, prompts, menus and dropdown lists; `rounding.mini` for controls (buttons, text fields, toggles, dropdowns, segmented controls); `rounding.nano` for the smallest parts (a toggle's knob, menu rows, marks inside tiles). | Pixels. |
| `rounding.window` | The window shell alone: "round the windows" without turning every panel into a pill. | Pixels. |
| `padding.resize`, `padding.base`, `padding.prop`, `padding.side` | `padding.resize` places the window's resize handles; `padding.side` is the larger spacing (left and right padding of panels and controls, the gap between stacked items) and `padding.base` the smaller (top and bottom padding, the title bar's height around its text); `padding.prop` is the room a list row holds its content off its edges. | Pixels. |
| `colors` | The palette (below). | Colors. |
| `swatches.red`, `swatches.amber`, `swatches.coral`, `swatches.blue`, `swatches.cyan`, `swatches.violet` | The categorical palette for things the user labels or picks and for marks that tell kinds apart: asset tags and folder colors, modifier kinds, and category marks in the adder and the Asset Lab. The names are stable ids, never shown; a swatch may hold any color. | Colors. |
| `color_transparencies`, `stroke_transparencies`, `text_transparencies`, `tooltip_transparencies` | How see-through fills, outlines and text are (read reference/themes/translucency.md). | 0 opaque to 1 invisible. |
| `text_shadow.transparency`, `text_shadow.blur`, `text_shadow.offset` | A shadow behind every glyph, in `colors.shadow` (read reference/themes/translucency.md). | Off at transparency 1. |
| `windows` | Background layers (below). | Layers by key. |
| `sparse_windows` | A migration stamp the plugin keeps itself. | Never write it: a `set` of it is refused. |

### The palette

| Key | Role |
|---|---|
| `colors.base` | The window body: the lowest fill everything sits on. |
| `colors.surface` | Cards and panels inside a window, right-click menus and dropdown lists. |
| `colors.overlay` | Controls on a surface: buttons, text fields, a toggle that is off, slider tracks, dropdowns. |
| `colors.highlight` | Hovered and selected rows and items. |
| `colors.text` | Body text. |
| `colors.subtle` | Secondary text: hints, captions under headings. |
| `colors.muted` | The quietest text: placeholders, disabled labels. |
| `colors.contrast` | Strong marks that must stand out on anything: color picker and gradient handles. |
| `colors.foreground` | Text and icons on a `colors.primary` fill. |
| `colors.shadow` | Drop shadows and the text shadow. |
| `colors.tooltip_background`, `colors.tooltip_text` | Tooltips. |
| `colors.primary` | The accent: primary buttons, toggles that are on, selection. |
| `colors.secondary` | Errors, failures and destructive actions. |
| `colors.tertiary` | Warnings. |
| `colors.code_string`, `colors.code_builtin`, `colors.code_keyword`, `colors.code_operator`, `colors.code_key`, `colors.code_method`, `colors.code_type`, `colors.code_number`, `colors.code_comment` | Syntax colors in the code views. The Properties list also marks property types with them, `colors.code_builtin` is a usage meter's middle tier, and the curve editor's presets each take one of `code_string`, `code_key`, `code_method`, `code_operator` and `code_builtin` (picked from the preset's name) as their accent, so these read as accents on a surface too. |

### Colors as stored

A color is a hex string: `#rrggbb` or `#rgb`, with or without the `#` (the theme editor writes it without). Write hexes. A built-in style also holds Studio-bound values (`studio:` and `studio-mode:` strings) that follow Studio's own theme; a copy made with `create` and `from` has them turned into hexes. A value that is not a color refuses the edit.

## Background layers

`windows` maps a layer's key to a layer. From the most general down:

1. `all` (Everything): the base every surface starts from, except the toolbar;
2. one of the seven kinds: `docked` (docked panels), `floating` (floating windows), `flyout`, `prompt`, `callout`, `menu` (Menus) and `toolbar`;
3. one window, by its id: `emit`, `attributes` (Properties), `retime`, `resize`, `asset_lab`, `asset_library`, `color_picker`, `emit_code`, `settings`, `update_log`.

The most specific layer that sets a field wins, field by field. A window moves between `docked` and `floating` as the user docks it. A window id is letters, digits and `_`, at most 64 characters, and a style holds at most 64 window layers.

- **Sparse layers.** `windows.all` holds every field. Every other layer holds only the fields it sets, and a field that is there is set, whatever its value: `img` set to `""` on `windows.emit` shows no picture on Emit even when Everything has one. Reset a field with `null` and the layer follows its parent again.
- **Flyouts** are the color picker, the curve and gradient flyouts and the asset library's own flyouts. **Callouts** is the upload callout. **Prompts** are every prompt. **Menus** are every right-click menu and the open list of every dropdown (never the closed control): the picture lies over the menu's fill and under its rows, clipped to its rounded corners. `menu` follows `all` like the other kinds, so an Everything picture shows in menus too; set `img` to `""` on `windows.menu` for plain menus. **Toolbar** is the window buttons over the viewport: the layer's picture is laid over the whole row of buttons and each button shows its slice of it, so the bar reads as one picture (with `static`, the viewport's picture, as a window shows it). The picture lies over the button's fill (`color_transparencies.toggle_button`, whatever it is) and under its glyph, so a busy picture needs its `transparency` raised for the glyph to read. The `toolbar` layer does not inherit from `all`: it shows only its own picture, and a theme without a `toolbar` picture leaves the buttons plain, whatever Everything shows. Tooltips and notifications wear no picture. A menu's rows are small, dense text, so a busy picture there needs its `transparency` raised (or `img = ""` on `menu`) for the rows to read.

### Layer fields

| Field | What it does | Value |
|---|---|---|
| `img` | The picture. | `""` for none, `rbxassetid://<id>`, or an `https://` link (read reference/themes/backgrounds.md). |
| `img_color` | A tint multiplied into the picture; white leaves it as it is. | A color. |
| `transparency` | The picture's transparency. The window's own fill is `colors.base` at `color_transparencies.base`; the picture draws over it. | 0 to 1, 0.5 by default. |
| `blur` | Blurs what shows through the window. It draws only while UIBlur is on in Studio's File > Beta Features. `toolbar` does not take it from `all`. | `"None"` (default), `"Light"`, `"Medium"` or `"Heavy"`. |
| `scale` | How the picture fills the surface. | `"Crop"` (default), `"Fit"`, `"Stretch"`, `"Tile"` or `"Slice"`. |
| `pattern_size_vec2` | One tile's size, while `scale` is `"Tile"`. | `[width, height]` in pixels, `[50, 50]` by default. |
| `slice_center`, `slice_scale` | The nine-slice center and its scale, while `scale` is `"Slice"`. | `[left, top, right, bottom]` in whole pixels; a scale above 0. |
| `static` | true makes the picture the viewport's size and keeps it still on the screen while the window moves, so every window looks cut from one picture. | true or false. |
| `ignore_inset` | true keeps the picture off the title bar: it fills the body below it. | true or false. |
| `layout` | A window's own placement of the window itself, on a window id only and never inherited: `windows.<id>.layout.apply`, `windows.<id>.layout.anchor_vec2`, `windows.<id>.layout.position_vec2`, `windows.<id>.layout.size_vec2`. | Leave it alone unless the user asks to place a window. |

## Writing with theme_edit

`theme_edit { theme, ops }` runs its ops in order on one theme, all or nothing. Leave `theme` out only when op 1 is a `create`; the theme it makes is then the target. The theme the ops end on is switched to, at its `current_style`.

| Op | Fields | What it does |
|---|---|---|
| `create` | `name`, `from`? | A new theme from the defaults, or a copy of `from` (any theme, a built-in included). A taken name gets ` (1)`; the answer's `theme` names what it made. |
| `rename` | `name` | Renames the theme. |
| `add_style` | `style`, `from`? | A new style from the defaults, or a copy of the theme's style `from`. |
| `remove_style` | `style` | Removes a style; a theme keeps at least one. |
| `rename_style` | `style`, `name` | Renames a style. |
| `select` | `style` | Makes it the `current_style`. |
| `set` | `style`?, `values` | Writes values into one style (default: the current style). |

`values` maps a dotted path to its value:

```json
{ "op": "set", "values": {
  "colors.base": "#1e1b2e",
  "color_transparencies.base": 0.25,
  "windows.floating.img": "https://example.com/stars.gif#speed=0.5",
  "windows.all.pattern_size_vec2": [64, 64],
  "text_shadow": { "transparency": 0.5 }
} }
```

- A path that names a group (`text_shadow`, `colors`, `windows.docked`) with an object writes the keys it names and leaves the rest. An array (`slice_center`, a `_vec2` field) is written whole.
- The type must be the default's: a number for a number, a string for a color, font or picture, true or false, an array of numbers.
- `null` resets, at any depth: a style key or a field of `windows.all` goes back to its default; a field of any other layer is removed, so it follows its parent again.
- After the ops, the whole theme is checked the way the plugin checks every theme it reads. A value it would change or drop (a color that is not a hex, a transparency outside 0 to 1, an unknown `scale`, a window id with a dash, an unknown path) refuses the whole edit, naming the op and the path.
- `rename_style` or `add_style` from a style that already holds a stored wrong value is refused naming that path. Set the value valid first: a `set` on that style earlier in the same ops is enough.

A name over 64 characters is cut, and the answer's `kept_names` says to what.

The answer: `theme`, `style`, `created`, `backup` (`{ id }` when this edit stored one) and `links`, one entry for each link background the edit added (read reference/themes/backgrounds.md).
