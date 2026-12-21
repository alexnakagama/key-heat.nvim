# Tasks: keycaps, stagger fix, smooth fade
Status: not started

- [ ] 1. Lay out keycaps and the row stagger
  - edit: `lua/key-heat/layout.lua`, `tests/layout_spec.lua` | read: `lua/key-heat/layout.lua:17-46`
  - contract: `cells[id] = {row, col_s, col_e}` covers the whole padded cap in byte cols, and every key has a cell. Each row has a display-col `indent`. `1`@6, `q`@8, `a`@9, `z`@11.
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/layout_spec.lua` (labels inside trimmed cells, col targets, width 44–52)
- [ ] 2. Return numeric intensity from state
  - edit: `lua/key-heat/state.lua`, `tests/state_spec.lua` | read: `lua/key-heat/state.lua:19-32`
  - contract: `State:levels(now_ms) → table<string, number>`. Value 1 if age < hot_ms, linear to 0 at warm_ms, expired entries dropped.
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/state_spec.lua`
- [ ] 3. Add colour helpers
  - edit: `lua/key-heat/color.lua` (new), `tests/color_spec.lua` (new)
  - contract: `M.blend(a: int, b: int, t: number) → int`. `M.resolve(name) → {fg?: int, bg?: int}`, swapping fg/bg if `reverse` is set.
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/color_spec.lua` (`blend(0xff0000, 0x0000ff, .5) == 0x800080`)
- [ ] 4. Render gradient groups and keycap extmarks (after: 1, 2, 3)
  - edit: `lua/key-heat/render.lua`, `tests/render_spec.lua` | read: `lua/key-heat/render.lua:10-13,58-74`
  - contract: `set_hl()` defines Hot/Warm/Key (`default = true`) and builds `KeyHeat1..8` (Hot→Warm→Key), or falls back when `termguicolors` is off or a bg is missing. `draw(levels: table<string, number>)` sets one extmark per cell: `KeyHeat<ceil(t*8)>` if lit, else `KeyHeatKey`.
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/render_spec.lua` (with `termguicolors` both on and off)
- [ ] 5. Rebuild groups on `ColorScheme`
  - edit: `lua/key-heat/init.lua` | read: `lua/key-heat/init.lua:51-63`
  - contract: a `ColorScheme` autocmd in group `KeyHeat` calls an exported `render.refresh_hl()` and then redraws.
  - done: `for t in tests/*_spec.lua; do nvim --headless -u NONE --cmd 'set rtp+=.' -l $t; done`

## Fresh session
- [ ] 6. Update `README.md` (width, `KeyHeatKey`, the gradient and its fallback) and `ADR.md` from `git diff` + `PLAN.md`
  - done: the docs describe the shipped behaviour and check out by eye in a real `nvim`
