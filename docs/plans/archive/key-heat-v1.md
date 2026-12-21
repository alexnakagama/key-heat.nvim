Status: done 2026-12-21
# key-heat v1 (flash mode)
**Goal:** a mini QWERTY keyboard in the top-right corner of Neovim that flashes and fades each key as you type it.   **ADR:** `ADR.md`

## Decisions
- State table plus a self-stopping `vim.uv` ticker. Redraws are batched and there is no idle CPU (see ADR).
- Capture with `vim.on_key(fn(key, typed))` and use `typed` only, which ignores keys replayed by mappings and macros.
- The float's buffer text never changes. Lighting a key means clearing one namespace and adding extmarks again.
- Plain headless test scripts with `assert`, no plenary. Run them as
  `nvim --headless -u NONE --cmd 'set rtp+=.' -l tests/<name>_spec.lua`.
- `vim.fn.keytrans` gives uppercase modifier names (`<C-W>`, `<Space>`), so `normalize` must lowercase the key it extracts.

## Assumptions
- QWERTY (ANSI) mini layout of about 26×5: letter rows, plus Shift, Ctrl, Alt, Space, Esc, Enter and Backspace.
- Fade: hot for 0–150 ms, warm for 150–400 ms, then off. Ticker every 40 ms. All of these can be changed in `setup()`.
- ⚠ Alt lights only for `<M-x>`. When the terminal sends `<Esc>x`, it shows as Esc followed by x.
- On by default. Hidden when the editor is narrower than the overlay plus 2 columns.
- Neovim ≥ 0.10. Developed on 0.12.7.

## Touches
- `lua/key-heat/{layout,capture,state,render,init}.lua` (new)
- `plugin/key-heat.lua` (new)
- `tests/*_spec.lua` (new)
- `README.md` (new), `ADR.md` (status)

## Risks
- ⚠ Keys typed into `inputsecret()` password prompts will flash on screen. Not handled in v1.
- `nvim_input` in headless mode may not fill in `typed` the way real typing does. If it doesn't, the integration test drives `normalize`, `press` and `draw` directly.
- Multibyte labels (⇧ ⌃ ⌥ ⏎ ⌫) make byte offsets differ from display columns. Extmark columns must use byte offsets.
