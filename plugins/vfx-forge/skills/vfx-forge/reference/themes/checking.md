# Checking a theme

A theme is right only when every kind of surface it styles is right. One window that looks good says nothing about the dropdowns, tooltips, callouts and flyouts. Never judge a theme from one surface.

## The preview board

`theme_preview` builds a board of the plugin's own components, from the same code its windows use, under the active theme, over a backdrop, and answers one picture of it (1264 by 720 at interface scale 1, sent at up to `maxSide`, 1280 by default). It never writes a theme. On the board:

- **Window**: a floating window with its title bar and its background layers (a link background plays on it), a card of text in every role (text, subtle, muted, contrast, the accents), chips in foreground, overlay and highlight, the code colors, and a tooltip's target.
- **Docked panel**: a window in the docked look.
- **Controls**: a button, a text field, toggles on and off, a slider and a segmented control, each in a column per state, normal, hovered and disabled ("none" where a control has no such state).
- **Popups** and **More popups**: the popups surface spans these two windows. The first holds an open dropdown; the second a flyout and the upload callout.
- A prompt, a right-click menu and a tooltip.
- **Toolbar**: a strip of the five windows' toolbar buttons under the prompt, wearing the `toolbar` layer.

The text field's and the slider's disabled cells show the inert control, not a themed look: do not judge a theme by them.

## The answer

- `theme`, `style`: what the board wore, the active theme. Both are left out when no theme is active (after the active theme was deleted the board wears the built-in default look). A theme or style switched while the board was being captured refuses the preview `busy`: preview again.
- `backdrop`: the one drawn.
- `surfaces`: every surface drawn: `window`, `docked`, `controls`, `button`, `text_field`, `toggle`, `slider`, `segmented`, `popups`, `dropdown`, `tooltip`, `menu`, `flyout`, `callout`, `prompt`, `toolbar`.
- `missing`: every surface that could not be drawn, `{ surface, why }`. Read it on every preview: a surface in it was not checked. Say so to the user rather than passing the theme.
- `states`: which states each control has.
- `links`: each link background's state (read reference/themes/backgrounds.md). A `loading` or `asking` link drew nothing yet, so its windows show only the plain fill: preview again before judging the picture.
- `tiles`: how many captures the board took.

The board is captured a window or two at a time to fit Studio's viewport. A preview takes a few seconds: about 1.4 s for one tile, up to about 7 s on a small viewport, and about 6 s on the first call after the plugin reloads. `too_small` means the viewport cannot hold the board's largest window (about 424 by 390 pixels at interface scale 1): ask the user to make it larger.

## The backdrops

`backdrop` is `bright` (a pale gradient), `dark` or `busy` (black and white stripes under blocks of saturated color; the default). A translucent window or a background picture changes with what is behind it, so preview every theme on all three, and never pass a translucent theme on one kind backdrop. Light text that reads on `dark` can vanish on `bright`; small text that reads on both can drown on `busy`.

## The color ladder

Fills stack in a ladder: `colors.base` (the window), then `colors.surface` (cards and panels on it), then `colors.overlay` and `colors.highlight` (controls, hovered rows) on a surface. An overlay or a highlight sits on a surface, never directly on the base: one placed straight on the base skips a step and reads as a hole or a smudge. Judge every fill against its parent, the fill right behind it, never against the window's base or against the board as a whole. A button that reads well on the window but vanishes on its card is wrong.

## What to look at

1. Every text color against the fill it sits on, the smallest size included, on all three backdrops.
2. The ladder: each step visibly apart from its parent; hovered rows and controls visible on their surface.
3. The accents: a primary button's label in `colors.foreground` against `colors.primary`; errors (`colors.secondary`) and warnings (`colors.tertiary`) telling apart from the accent.
4. Every popup: the open dropdown, the menu, the tooltip, the flyout, the callout and the prompt, each against the window under it.
5. The pictures: whether text still reads over the brightest part of each background, and each toolbar glyph over its button.

## Backups and restoring

Before the first change to a theme in a session and before every delete, the plugin stores the theme (read reference/themes/overview.md). When the user dislikes the result, `theme_list` names the backups and `theme_import` with a backup's id brings the old theme back as a new theme, active at once.
