Status: done 2026-12-21
# Keycaps, stagger fix, smooth fade
**Goal:** draw each key as a tinted keycap, put the rows in a real keyboard stagger, and fade lit keys smoothly instead of switching hot → warm → off.
## Decisions
- Keycap: the label is padded to ` x ` with 1 empty column between keys, and every key cell gets an extmark (`KeyHeatKey` when idle). The overlay grows to about 50 columns (from 25).
- Stagger: each row gets an explicit `indent` (display columns) in place of the blank `{ label = " " }` key. Targets: `1` at col 6, `q` at 8, `a` at 9, `z` at 11, space bar under roughly c to m.
- Fade: `State:levels` returns `id → t ∈ (0,1]`. t = 1 while age < hot_ms, then falls linearly to 0 at warm_ms. The option names stay the same, so existing configs keep working.
- Colours: 8 generated groups `KeyHeat1..8`, whose bg blends Hot → Warm → Key (two segments, so overrides of both `KeyHeatHot` and `KeyHeatWarm` still apply). They are rebuilt on `ColorScheme`.
- Fallback: if `termguicolors` is off or a group has no RGB bg, use only `KeyHeatHot` (t ≥ .5) and `KeyHeatWarm`.
- New pure module `lua/key-heat/color.lua`, so the colour maths can be tested without a UI.
## Assumptions
- ⚠ `KeyHeatKey` defaults to a link to `CursorLine`. Some colorschemes leave it unset, which would make idle keys invisible.
- ⚠ About 50 columns is acceptable. A compact mode (no padding) is out of scope.
- `IncSearch` often uses `reverse`, so `resolve` swaps fg/bg in that case.
## Touches
- `lua/key-heat/layout.lua`, `state.lua`, `render.lua`, `init.lua` (modify); `lua/key-heat/color.lua` (new)
- `tests/layout_spec.lua`, `state_spec.lua`, `render_spec.lua` (modify); `tests/color_spec.lua` (new)
- `README.md`, `ADR.md`
## Risks
- Byte columns and display columns differ for multibyte labels (`⌫ ⏎ ⇧ ⌃ ⌥ ▁`). Cells must use byte cols, and indent and width must use display cols.
- Generated groups go stale when the colorscheme changes, which is why they are rebuilt on `ColorScheme`.
