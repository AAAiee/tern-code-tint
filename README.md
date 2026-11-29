# Code Block Tint

A small Tern plugin that recolors **Markdown fenced code blocks and tool panels** (Bash,
eval, and the rest), and nothing else.

Tern hardcodes their background as `--code-bg: light-dark(#f8f8f6, #0c0c0d)` and exposes
no setting for it; tool run bodies read `var(--run-bg, var(--code-bg))`. This plugin
overrides `--code-bg` on `.sf-md .md .code` and `.sf-tool`, and names the same color as
`--run-bg` on the run bodies, so the terminal and inline code keep their own backgrounds.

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

## Settings

Run **Code Tint: Settings** from the palette. It opens a Code Tint page with:

- A hue wheel of 24 dots, 15 degrees apart. Click a dot to set the hue.
- A hue stepper in 15 degree steps, plus saturation, lightness, and opacity controls in 5% steps.
- **Apply** writes the tint and recolors every fenced code block and tool panel in every
  open window immediately.
- **Reset** removes the saved tint and returns to the plugin's theme-accent default.

The tint is stored in the plugin's kv store under `tint` as `{ h, s, l, a }` and persists
across restarts. Values are clamped to h 0..359 and s/l/a 0..100. Each window runs its own
window half, so one Apply reaches all of them.

## Manual default

Edit `code-tint.css`, then reload:

```sh
tern plugin reload code-tint
```

The default is a translucent tint of the active theme's accent. Any CSS color works:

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

## Limits

`--code-bg` and the `.sf-*` classes are Tern internals. A Tern update that renames them
breaks the tint until the selectors are updated.
