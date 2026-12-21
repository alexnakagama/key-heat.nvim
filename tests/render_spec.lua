local render = require("key-heat.render")
local layout = require("key-heat.layout")
local ns = vim.api.nvim_get_namespaces()["key-heat"]
assert(not render.is_open())
render.open()
assert(render.is_open())
local win = vim.api.nvim_get_current_win()
local wins = vim.api.nvim_list_wins()
local float
for _, w in ipairs(wins) do
  if vim.api.nvim_win_get_config(w).relative ~= "" then float = w end
end
assert(float and float ~= win, "float missing")
local cfg = vim.api.nvim_win_get_config(float)
assert(cfg.relative == "editor" and cfg.anchor == "NE" and cfg.focusable == false and cfg.zindex == 250)
assert(cfg.width == layout.width() and cfg.height == 5)
local buf = vim.api.nvim_win_get_buf(float)
ns = vim.api.nvim_get_namespaces()["key-heat"]
local function count() return #vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, {}) end
local ncells = 0
for _ in pairs(layout.cells()) do ncells = ncells + 1 end
local function group_of(id)
  local c = layout.cells()[id]
  local m = vim.api.nvim_buf_get_extmarks(buf, ns, { c.row, c.col_s }, { c.row, c.col_s }, { details = true })
  return m[1][4].hl_group
end
for _, tgc in ipairs({ true, false }) do
  vim.o.termguicolors = tgc
  render.refresh_hl()
  render.draw({ a = 1, shift = 0.5, zzz = 1 })
  assert(count() == ncells, "count " .. count())
  assert(group_of("a") == "KeyHeat8" and group_of("shift") == "KeyHeat4" and group_of("b") == "KeyHeatKey")
  render.draw({ a = 0.01 })
  assert(group_of("a") == "KeyHeat1")
  local g8, g1 = vim.api.nvim_get_hl(0, { name = "KeyHeat8" }), vim.api.nvim_get_hl(0, { name = "KeyHeat1" })
  if tgc and g8.bg then
    assert(g8.bg ~= g1.bg, "gradient should differ")
  else
    assert(g8.link == "KeyHeatHot" and g1.link == "KeyHeatWarm", "fallback links")
  end
end
render.draw({})
assert(count() == ncells)
render.draw({ a = 1 })
assert(vim.api.nvim_get_hl(0, { name = "KeyHeatHot" }).link, "hl missing")
vim.o.columns = layout.width() + 1
render.reposition()
assert(not render.is_open(), "should hide when narrow")
vim.o.columns = 80
render.reposition()
assert(render.is_open(), "should reopen")
assert(count() == ncells)
render.close()
assert(not render.is_open())
print("render_spec ok")
