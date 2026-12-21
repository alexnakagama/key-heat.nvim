# Tasks: key-heat v1 (flash mode)
Status: not started

- [ ] 1. Define the QWERTY mini layout
  - edit: `lua/key-heat/layout.lua` (new), `tests/layout_spec.lua` (new)
  - contract: `M.lines() -> string[]`; `M.cells() -> table<id, {row, col_s, col_e}>` (0-based row, byte columns, end exclusive); `M.width() -> integer` (display width)
  - ids: `a`–`z`, `1`–`0`, `;` `,` `.` `/`, `shift` `ctrl` `alt` `space` `esc` `enter` `bs`
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/layout_spec.lua`

- [ ] 2. Normalize typed keys into key ids
  - edit: `lua/key-heat/capture.lua` (new), `tests/capture_spec.lua` (new)
  - contract: `M.normalize(typed: string) -> string[]` (pure). `A` → `{shift,a}`, `<C-W>` → `{ctrl,w}`, `!` → `{shift,1}`, `<Space>` → `{space}`, `<M-x>` → `{alt,x}`
  - edge: mouse, `<Cmd>` and unknown input → `{}`. Decode with `vim.fn.keytrans`, then lowercase the key
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/capture_spec.lua`

- [ ] 3. Track lit keys and fade levels
  - edit: `lua/key-heat/state.lua` (new), `tests/state_spec.lua` (new)
  - contract: `M.new(opts{hot_ms, warm_ms}) -> State`; `State:press(ids, now_ms)`; `State:levels(now_ms) -> table<id,"hot"|"warm">` (drops expired ids); `State:is_idle() -> boolean`
  - edge: pressing a lit key again resets its age
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/state_spec.lua`

--- session cut: pure logic -> UI ---

- [ ] 4. Render the float and its highlights
  - edit: `lua/key-heat/render.lua` (new), `tests/render_spec.lua` (new)
  - read: `lua/key-heat/layout.lua` (cells/lines contract)
  - contract: `M.open()`, `M.close()`, `M.is_open()`, `M.reposition()` (hides the overlay when `vim.o.columns < width + 2`), `M.draw(levels)`
  - float: `relative=editor`, `anchor=NE`, `row=0`, `col=vim.o.columns`, `focusable=false`, `style=minimal`, `border=rounded`, `zindex=250`, `noautocmd=true`
  - highlights: `KeyHeatHot` and `KeyHeatWarm`, set with `nvim_set_hl(0, ..., {default=true, link=...})`, in one namespace `key-heat`
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/render_spec.lua` (checks window config and extmark count)

- [ ] 5. Wire up setup, capture, ticker and commands (after: 2, 3, 4)
  - edit: `lua/key-heat/init.lua` (new), `tests/init_spec.lua` (new)
  - contract: `M.setup(opts)` merges `{enabled=true, hot_ms=150, warm_ms=400, tick_ms=40}`; `M.show()`, `M.hide()`, `M.toggle()`
  - on_key: ignores empty `typed`, only calls `state:press(...)` and then `ensure_ticker()`, with no UI work in the callback
  - ticker: one `vim.uv.new_timer()` wrapped with `vim.schedule_wrap`. It calls `render.draw(state:levels(now))` and stops itself when `state:is_idle()`
  - autocmd `VimResized` → `render.reposition()`; `:KeyHeat toggle|show|hide` with completion
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/init_spec.lua` (keys light up and clear after `warm_ms`)

- [ ] 6. Add the plugin entry point
  - edit: `plugin/key-heat.lua` (new)
  - contract: `vim.g.loaded_key_heat` guard; defines `:KeyHeat`, which loads `key-heat` lazily. Does not call `setup` automatically
  - done: `nvim --headless -u NONE --cmd 'set rtp+=.' +'KeyHeat show' +q` (no errors)

- [ ] 7. Manual check
  - run: `nvim --cmd 'set rtp+=.' +'lua require("key-heat").setup()'`
  - done: keys flash and fade in Normal, Insert and command-line mode. Holding `j` causes no lag. Resizing the window moves or hides the overlay

## Fresh session
- [ ] 8. Write `README.md` (install, `setup()` options, limitations) and mark `ADR.md` Accepted
  - done: the README records the shipped behaviour and any differences from `PLAN.md`
