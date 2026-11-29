# Code Block Tint

A small Tern plugin that recolors **Markdown fenced code blocks and tool panels** (Bash,
eval, and the rest), and nothing else. Pick a hue once; every window repaints at once.

<img src="docs/img/tinted.png" alt="A Bash tool panel and a Markdown fenced code block, both tinted" width="740">

## How to use

**1. Open the settings.** Press `Ctrl+Shift+P` (or click the palette button in the tab bar),
type `code tint`, and run **Code Tint: Settings**.

<img src="docs/img/palette.png" alt="The command palette filtered to Code Tint: Settings" width="600">

**2. Pick a colour.** Click one of the 24 dots on the hue wheel (15 degrees apart), or type
exact values: hue, saturation, lightness, and opacity, each in 5% steps.

<img src="docs/img/settings.png" alt="The Code Tint settings page: hue, saturation, lightness, opacity, Apply and Theme default" width="700">

<img src="docs/img/wheel.png" alt="The hue wheel with the selected dot ringed, and the applied tint below" width="700">

**3. Apply.** **Apply to all windows** writes the tint and every open window repaints
immediately. **Theme default** (Reset) drops the saved tint and returns to the plugin's
theme-accent default.

The chosen tint is stored in the plugin's kv store under `tint` (`{ h, s, l, a }`), so it
survives restarts and new windows pick it up on their own. Values are clamped to h 0..359
and s/l/a 0..100.

## What gets tinted

| Tinted | Left alone |
| --- | --- |
| Markdown fenced code blocks | The terminal and its scrollback |
| Bash, eval, and other tool run bodies | Inline code spans |
| Code inputs inside tool cards | The page background and panels |

Under the hood, Tern paints those surfaces from `--code-bg` (default
`light-dark(#f8f8f6, #0c0c0d)`), and tool run bodies read `var(--run-bg, var(--code-bg))`.
The plugin overrides `--code-bg` on `.sf-md .md .code` and `.sf-tool`, and names the same
colour as `--run-bg` on the run bodies.

## Install

Development install (loads this folder in place):

```sh
tern plugin link <this directory>
tern plugin reload code-tint
```

From the private GitHub repo (git credentials required):

```sh
tern plugin install github.com/AAAiee/tern-code-tint
```

## Manual default

Edit `code-tint.css`, then reload:

```sh
tern plugin reload code-tint
```

The default is a translucent tint of the active theme's accent. Any CSS colour works:

```css
--code-bg: #1e2438;                 /* opaque */
--code-bg: rgb(30 36 56 / 55%);     /* translucent */
--code-bg: transparent;             /* show the wallpaper */
```

A saved tint overrides this file's rule until you press Reset.

## Files

| File | Purpose |
| --- | --- |
| `plugin.toml` | Manifest; declares the host and window halves, the settings block, and the style sheet. |
| `host.luau` | The settings page: hue wheel, rows, Apply and Reset, and the kv write. |
| `tint.luau` | Shared `Tint` shape, kv validation, the `hsl()` label and the generated sheet. |
| `window.luau` | The palette command, the 300 ms kv poll, and the per-window sheet install. |
| `code-tint.css` | The default `--code-bg` rule and the settings page styles. |
| `docs/img/` | The screenshots used above, captured from a live Tern window. |

## Limits

`--code-bg`, `--run-bg`, and the `.sf-*` classes are Tern internals. A Tern update that
renames them breaks the tint until the selectors are updated.
