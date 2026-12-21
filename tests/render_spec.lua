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
render.draw({ a = "hot", shift = "warm", zzz = "hot" })
assert(count() == 2, "count " .. count())
render.draw({})
assert(count() == 0)
render.draw({ a = "hot" })
assert(vim.api.nvim_get_hl(0, { name = "KeyHeatHot" }).link, "hl missing")
vim.o.columns = layout.width() + 1
render.reposition()
assert(not render.is_open(), "should hide when narrow")
vim.o.columns = 80
render.reposition()
assert(render.is_open(), "should reopen")
assert(count() == 1)
render.close()
assert(not render.is_open())
print("render_spec ok")
