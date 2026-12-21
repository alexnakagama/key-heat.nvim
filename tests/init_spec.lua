local kh = require("key-heat")
kh.setup({ hot_ms = 50, warm_ms = 120, tick_ms = 20 })
local render = require("key-heat.render")
assert(render.is_open())
local function marks()
  local nsid = vim.api.nvim_get_namespaces()["key-heat"]
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_config(w).relative ~= "" then
      return #vim.api.nvim_buf_get_extmarks(vim.api.nvim_win_get_buf(w), nsid, 0, -1, {})
    end
  end
  return -1
end
vim.api.nvim_feedkeys("A", "xt", false)
vim.wait(30, function() return marks() >= 2 end, 5)
assert(marks() >= 2, "keys did not light: " .. marks())
vim.wait(1000, function() return marks() == 0 end, 10)
assert(marks() == 0, "keys did not clear: " .. marks())
kh.toggle()
assert(not render.is_open())
kh.toggle()
assert(render.is_open())
kh.hide()
assert(not render.is_open())
print("init_spec ok")
