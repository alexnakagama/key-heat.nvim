# key-heat

A mini QWERTY keyboard in the top-right corner of Neovim, drawn as tinted keycaps in a real keyboard stagger. Each key lights up and fades smoothly as you type it. Handy for screencasts and for watching your own typing.

Requires Neovim ≥ 0.10 (developed on 0.12.7). Pure Lua, no dependencies.

## Install

With lazy.nvim:

```lua
{ "alexnakagama/key-heat", opts = {} }
```

Or any plugin manager, then call `require("key-heat").setup()`. The plugin never calls `setup()` for you.

## Setup options

```lua
require("key-heat").setup({
  enabled = true, -- show the overlay on setup
  hot_ms = 150,   -- a key stays fully lit for 0–hot_ms
  warm_ms = 400,  -- then fades linearly back to idle, reaching it at warm_ms
  tick_ms = 40,   -- redraw interval while keys are fading
})
```

## Highlights

- `KeyHeatKey` (links to `CursorLine`): an idle keycap. If your colorscheme leaves `CursorLine` without a background, set `KeyHeatKey` yourself or idle keys will be invisible.
- `KeyHeatHot` (links to `IncSearch`): a key at full intensity.
- `KeyHeatWarm` (links to `Search`): the middle of the fade.

Override them in your colorscheme. A lit key's background is blended Hot → Warm → Key across 8 generated groups (`KeyHeat1`..`KeyHeat8`), which are rebuilt on `ColorScheme`. If `termguicolors` is off, or a group has no RGB background, there is no gradient: the key uses `KeyHeatHot` for the first half of the fade and `KeyHeatWarm` for the rest. Reverse-video groups such as `IncSearch` are handled.

## Commands

`:KeyHeat [toggle|show|hide]` (default `toggle`).

## How it works

Keys are captured with `vim.on_key` using the typed keys only, so keys replayed by mappings and macros are ignored. A timer redraws the overlay only while keys are fading, so there is no idle CPU use. See `ADR.md`.

## Limitations

- QWERTY (ANSI) layout only.
- Neovim only receives characters from the terminal, so "pressed" means "flashed for a moment after typing". Shift and Ctrl are inferred from the character (`A` → Shift + a, `<C-w>` → Ctrl + w).
- Alt lights only for `<M-x>`. If your terminal sends `<Esc>x`, it shows as Esc followed by x.
- Keys typed into `inputsecret()` password prompts will flash on screen.
- The overlay is 50 columns wide (each key is padded to ` x ` plus a gap). It is hidden when the editor is narrower than that plus 2 columns. There is no compact mode.

## Tests

```sh
for t in tests/*_spec.lua; do nvim --headless -u NONE --cmd 'set rtp+=.' -l $t; done
```
