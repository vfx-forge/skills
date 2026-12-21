# Link backgrounds

A layer's `img` may be an `https://` link to a GIF, a PNG or a JPEG instead of a Roblox asset. It plays in every surface wearing that layer, looping (a PNG or a JPEG stands still). Write it like any other value: `"windows.all.img": "https://example.com/rain.gif"`.

## What loads

- **Formats.** GIF (animated or still), PNG and JPEG (baseline and progressive, 8-bit), read from the file's first bytes, never its extension. A 12-bit, arithmetic-coded or lossless JPEG is refused, as is anything that is not one of the three.
- **Size.** At most 24 MiB of file. A picture larger than 2048 pixels a side is shrunk to fit 2048; one past 8192 a side, past 4096 by 4096 in area, past 1000 frames, or past 64 MiB of decoding memory is refused. That memory is a PNG's decompressed pixels, and a JPEG's working memory (its coefficient blocks and sample planes): a 4032 by 3024 phone photo at 4:2:0 (52.3 MiB) loads, and so does 3840 by 2160 at 4:2:0; 4096 by 4096 at 4:2:0 (72 MiB) is refused although it is within the area limit, and at 4:4:4 (no chroma subsampling) both 3840 by 2160 and 4096 by 4096 are refused.
- **Links that work:** a direct link to the file, a Tenor page (its picture is read off the page) and a Giphy page. **Refused:** Discord's expiring links (`cdn.discordapp.com`, `media.discordapp.net`), Klipy page links (its direct `static2.klipy.com` files work), Imgur (it refuses Studio), `.gifv`, and anything not `https`.
- **Time.** A typical GIF takes 5 to 10 s to download and a 24 MiB one over half a minute. Nothing is stored: a link is fetched again on every plugin load, and only once a surface wearing it is on screen.
- **Cost.** Every live link together may hold at most 1 GiB of frames; a link past that is refused while the others keep playing. Prefer a small loop: a 512 pixel GIF of a few dozen frames is cheap, a long 2048 pixel one is heavy, and blurring one costs about 0.85 s per 2048 pixel frame each time its settings change.

## The host prompt

Every host is Allowed, Ask or Blocked in the user's Media Hosts settings. A link whose host is undecided raises "Load a background?" in Studio, with Always allow, Allow once and Don't allow. You cannot answer it, and the edit does not wait on it: the theme is saved with the link whatever the host's state, and `theme_edit` answers at once. `theme_import` does the same for an imported theme's links.

`theme_edit`'s `links` has one entry for each link the edit added, and `theme_import`'s one for each link the imported theme wears, `{ url, host, state }`; a `refused` link has no `host` (it could not be read) and carries `why` instead:

| State | Meaning |
|---|---|
| `allowed` | The host is allowed; the link loads once a surface wearing it is on screen. |
| `asking` | The user is being asked about the host in Studio. Tell them, and preview again once they have answered. A host they chose Allow once for also reads `asking`, and that link may already be showing. |
| `blocked` | The user does not allow this host. The link stays in the theme and draws nothing; tell the user (they can change it in VFX Forge's settings, Media Hosts), or use another host. |
| `refused` | The link can never load (`why` says why). Use another link. |

`theme_preview`'s `links` has one entry for each link the board wears, in the same shape (a `refused` link has no `host`, and only `failed` and `refused` carry `why`): `shown` (it drew), `loading` (allowed but nothing drawn within the wait; preview again in a few seconds), `failed` (`why` says why: the download, the format or the limits above), `blocked`, `asking` and `refused`.

## Link settings

A link carries four settings in its fragment, after `#`:

```
https://example.com/rain.gif#speed=0.5&blur=6&edge=0.2&fade=1
```

| Setting | Range | Default | What it does |
|---|---|---|---|
| `speed` | 0.25 to 4 | 1 | Playback speed. Animated links only. |
| `blur` | 0 to 32 | 0 | A gaussian blur, its sigma in pixels of the picture as decoded (after the shrink to 2048). |
| `edge` | 0 to 0.5 | 0 | Blends a band of each side (a share of the side) toward the opposite side, so tiles meet without a seam. Only while the layer's `scale` is `"Tile"`. |
| `fade` | 0 to 60 s | 0 | Crossfades the loop's end into its start, so it loops without a jump. Held to half the clip's length at playback. Animated links only. |

Write the keys in that order and leave out any at its default; values are kept to 3 decimals. A value out of range, or one that is not a number, reads as its default. The fragment is never sent with the download. A layer that inherits the `img` inherits its settings too, since they are one value. Speed and fade cost nothing to change; blur and edge make every frame again.

## A subtle animated background

A background that sits behind the interface rather than competing with it: a slow, soft loop (`speed` 0.5 or less, `blur` 4 to 8, `fade` of about 1 s), a high `transparency` on the layer (0.6 to 0.85), and an `img_color` pulled toward `colors.base` so it dims the picture's brightest parts. Then check that text still reads over its brightest frame (read reference/themes/translucency.md and reference/themes/checking.md).
