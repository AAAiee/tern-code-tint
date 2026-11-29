# Code Block Tint

A small Tern plugin that recolors **Markdown fenced code blocks** — and nothing else.

Tern hardcodes their background as `--code-bg: light-dark(#f8f8f6, #0c0c0d)` and exposes
no setting for it. This plugin overrides the variable on `.sf-md .md .code`, so the
terminal, inline code, and shell/tool output keep their own backgrounds.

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

## Color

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

## Files

| File | Purpose |
| --- | --- |
| `plugin.toml` | Manifest; `styles` installs the sheet, `window.luau` satisfies the entry requirement. |
| `code-tint.css` | The only styling rule: `--code-bg` scoped to `.sf-md .md .code`. |
| `window.luau` | Empty window half; no runtime code needed. |

## Limits

`--code-bg` and the `.sf-*` classes are Tern internals. A Tern update that renames them
breaks the tint until the selectors are updated.
