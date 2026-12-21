# key-heat

A mini QWERTY keyboard in the top-right corner of Neovim. Each key flashes and fades as you type it. Handy for screencasts and for watching your own typing.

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
  hot_ms = 150,   -- a key stays "hot" for 0–hot_ms
  warm_ms = 400,  -- then "warm" until warm_ms, then it turns off
  tick_ms = 40,   -- redraw interval while keys are fading
})
```

Highlights: `KeyHeatHot` (links to `IncSearch`) and `KeyHeatWarm` (links to `Search`). Override them in your colorscheme.

## Commands

`:KeyHeat [toggle|show|hide]` (default `toggle`).

## How it works

Keys are captured with `vim.on_key` using the typed keys only, so keys replayed by mappings and macros are ignored. A timer redraws the overlay only while keys are fading, so there is no idle CPU use. See `ADR.md`.

## Limitations

- QWERTY (ANSI) layout only.
- Neovim only receives characters from the terminal, so "pressed" means "flashed for a moment after typing". Shift and Ctrl are inferred from the character (`A` → Shift + a, `<C-w>` → Ctrl + w).
- Alt lights only for `<M-x>`. If your terminal sends `<Esc>x`, it shows as Esc followed by x.
- Keys typed into `inputsecret()` password prompts will flash on screen.
- The overlay is hidden when the editor is narrower than the overlay plus 2 columns.

## Tests

```sh
for t in tests/*_spec.lua; do nvim --headless -u NONE --cmd 'set rtp+=.' -l $t; done
```
