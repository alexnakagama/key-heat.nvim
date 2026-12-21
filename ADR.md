# ADR 0001: Flash-mode architecture for the key-heat overlay

Status: Accepted
Date: 2026-12-21

## Context

key-heat shows a small keyboard in the top-right corner of Neovim. Keys light up
briefly as you type them. This record decides how key capture, state and
rendering fit together for that "flash" mode. Heatmap mode and alternative
layouts are deferred (see Follow-ups).

Constraints and facts:

- **Terminal input only.** Neovim gets characters from the terminal, not
  physical key events. It never sees a key being released or a modifier pressed
  on its own. "Pressed" therefore means "flashed for N ms after it was typed".
  Shift and Ctrl are inferred from the character (`A` → Shift + a,
  `<C-w>` → Ctrl + w).
- **Target: Neovim ≥ 0.10.** That is the first version where
  `vim.on_key(fn(key, typed))` passes `typed`, the raw keys before mappings
  expand. Local dev runs 0.12.7.
- **No textlock violations.** The `on_key` callback must not change buffers or
  windows directly, so all UI work is deferred with `vim.schedule`.
- **Invisible cost.** It runs on every keystroke, including fast typing in
  Insert mode and key repeat on `j`. It must never cause input lag, and it must
  use no CPU when idle.
- **Solo hobby plugin.** Pure Lua with no dependencies. Simplicity counts for
  more than flexibility.
- **Assumptions to challenge:** QWERTY (ANSI) only in v1. One global overlay, not
  one per window. On by default, with a toggle command.

## Options considered

All three options share the same capture step (`vim.on_key`, using `typed`, which
ignores macro and mapping replay) and the same view: an unfocusable `minimal`
float with `anchor = 'NE'`, holding a static buffer that contains the keyboard
drawing. Keys are lit by adding and clearing extmark highlights over each key's
column range. The buffer text never changes. The options differ in how lit
state is tracked and cleared.

### A. One timer per key
Each keypress starts (or restarts) a `vim.uv` timer for that key. When the timer
fires, it clears that key's highlight.
- Pros: easy to reason about, and each key fades on its own schedule.
- Cons: timers pile up when typing fast (about 50 keys, each with a handle to
  close). Every timer callback redraws separately. A multi-step fade
  (bright → dim → off) needs a chain of timers per key. Leaked handles are easy
  to create.

### B. State table plus one ticker that runs only while something is lit
`lit[key_id] = timestamp`. Each keypress updates the table and schedules one
redraw. If the ticker is stopped, it starts. The ticker runs every ~40 ms: it
works out each key's fade level from its age, redraws all highlights in one go,
and stops itself when nothing is lit.
- Pros: one timer handle in total. Redraw cost doesn't grow with typing speed.
  Multi-step fade falls out naturally (age → highlight group). Zero CPU when idle.
  The rendering is a pure function of state, which makes it easy to test.
- Cons: slightly more code than A. Fade steps are quantized to the tick interval
  (invisible at 40 ms).

### C. Light only the last keypress, cleared by one debounced timer
Each keypress replaces the lit set with the keys from that one keypress and
restarts a single clear timer.
- Pros: least code.
- Cons: no trail and no fade. In fast typing only the last key ever shows, so
  the overlay flickers and is hard to read. Moving to a fade later means
  rewriting it into B.

## Comparison

The criteria that matter most are input-lag safety and simplicity.

| Criterion                  | A. Timer per key | B. State + ticker | C. Last key only |
|----------------------------|------------------|-------------------|------------------|
| No input lag on fast typing| ⚠ N redraws      | ✅ batched         | ✅                |
| Idle CPU                   | ✅                | ✅ ticker stops    | ✅                |
| Code size                  | medium           | medium            | small            |
| Fade / trail readability   | ✅ (timer chains) | ✅ built in        | ❌                |
| Reuse for heatmap mode     | low              | high (same renderer, different state→color) | low |
| Resource-leak risk         | higher           | low               | low              |

## Decision

**Option B: state table plus a self-stopping ticker.**

```
vim.on_key(key, typed)
   │  ignore empty `typed` and mouse events
   ▼
normalize(typed) ──► { "shift", "a" } / { "ctrl", "w" } / { "space" }
   │
   ▼
lit[id] = now ; ensure_ticker()          (no UI work in the callback)
                    │
          ticker (40 ms, vim.schedule_wrap)
                    │  level = f(now - lit[id]); drop expired ids
                    ▼
   clear namespace → add extmarks with KeyHeatHot / KeyHeatWarm
                    │
              nothing lit? → stop ticker
```

B batches redraws however fast you type, uses no CPU when idle, gives a readable
fade trail, and keeps rendering separate from state. That separation lets a
later heatmap mode reuse the same window and renderer by changing only how
state maps to color. A costs more for no gain. C is simpler but reads badly and
would have to be rewritten into B as soon as a fade is wanted.

Module layout:

```
lua/key-heat/
  init.lua      setup(opts), :KeyHeat {toggle,show,hide}
  capture.lua   on_key registration and normalization into key IDs
  layout.lua    QWERTY rows; key ID → (row, col_start, col_end)
  render.lua    float lifecycle, highlight groups, extmark redraw
  state.lua     lit table, ticker, fade levels
plugin/key-heat.lua
```

## Consequences

- Gains: predictable cost per keystroke, no idle work, testable state→render
  path, and a ready base for heatmap mode.
- Costs / risks accepted:
  - Modifier display is inferred, so a lone Shift or Ctrl never lights, and
    Alt/Meta depends on how the terminal reports it (`<M-x>` vs `<Esc>x`).
  - The float has to be repositioned on `VimResized` and hidden when the editor
    is narrower than the overlay.
  - `on_key` also fires for keys typed at the command line and in prompts. That
    is wanted, but it is also visible during password `inputsecret()` prompts.
    The overlay should be suppressed in those prompts if that can be detected.
- Revisit if: a terminal-level protocol (such as the kitty keyboard protocol)
  becomes visible to Lua and exposes key-up events. A true "held" state would
  then be possible and the ticker model might change.

## Amendment: keycaps, stagger and smooth fade

- Keys are drawn as padded caps (` x `, one column between keys) with an explicit
  per-row `indent` for the stagger. Every cell gets an extmark, so idle keys use
  `KeyHeatKey`. The overlay is 50 columns wide.
- `State:levels` now returns a number `t` in (0, 1] per key: 1 while age < `hot_ms`,
  then linear to 0 at `warm_ms`. Option names are unchanged.
- Render maps `t` to one of 8 generated groups `KeyHeat1..8`, blended
  Hot → Warm → Key (`lua/key-heat/color.lua`, pure and tested). They are rebuilt on
  `ColorScheme`. Without `termguicolors` or an RGB bg, it falls back to
  `KeyHeatHot` / `KeyHeatWarm`.
- The ticker, state table and capture design above are unchanged. The fade is
  still a pure function of state and age.

## Follow-ups

- Heatmap mode (frequency counts, saving them) as a separate ADR.
- Configurable layouts (Dvorak, Colemak, ISO) and a larger "full" size.
- Hiding the overlay in secret prompts. Needs a quick test of what `on_key`
  sees during `inputsecret()`.
- Next step: `plan-feature` for the v1 implementation.
