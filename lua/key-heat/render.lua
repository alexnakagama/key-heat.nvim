local layout = require("key-heat.layout")
local color = require("key-heat.color")

local M = {}

local ns = vim.api.nvim_create_namespace("key-heat")
local buf, win
local wanted = false
local last_levels = {}

local STEPS = 8
local hl_ready = false

local function set_hl()
  vim.api.nvim_set_hl(0, "KeyHeatHot", { default = true, link = "IncSearch" })
  vim.api.nvim_set_hl(0, "KeyHeatWarm", { default = true, link = "Search" })
  vim.api.nvim_set_hl(0, "KeyHeatKey", { default = true, link = "CursorLine" })
  local hot, warm, key = color.resolve("KeyHeatHot"), color.resolve("KeyHeatWarm"), color.resolve("KeyHeatKey")
  local rgb = vim.o.termguicolors and hot.bg and warm.bg and key.bg
  for i = 1, STEPS do
    local name = "KeyHeat" .. i
    if rgb then
      local f = i / STEPS
      local bg, fg
      if f >= 0.5 then
        bg, fg = color.blend(warm.bg, hot.bg, (f - 0.5) * 2), hot.fg
      else
        bg, fg = color.blend(key.bg, warm.bg, f * 2), warm.fg
      end
      vim.api.nvim_set_hl(0, name, { bg = bg, fg = fg })
    else
      vim.api.nvim_set_hl(0, name, { link = i * 2 > STEPS and "KeyHeatHot" or "KeyHeatWarm" })
    end
  end
  hl_ready = true
end

local function fits()
  return vim.o.columns >= layout.width() + 2
end

local function config()
  return {
    relative = "editor",
    anchor = "NE",
    row = 0,
    col = vim.o.columns,
    width = layout.width(),
    height = #layout.lines(),
    focusable = false,
    style = "minimal",
    border = "rounded",
    zindex = 250,
    noautocmd = true,
  }
end

local function ensure_buf()
  if buf and vim.api.nvim_buf_is_valid(buf) then return end
  buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "hide"
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, layout.lines())
  vim.bo[buf].modifiable = false
end

function M.is_open()
  return win ~= nil and vim.api.nvim_win_is_valid(win)
end

local function show_win()
  if M.is_open() or not fits() then return end
  ensure_buf()
  win = vim.api.nvim_open_win(buf, false, config())
end

local function hide_win()
  if M.is_open() then vim.api.nvim_win_close(win, true) end
  win = nil
end

---Rebuild the highlight groups (call after a colorscheme change).
function M.refresh_hl() set_hl() end

function M.draw(levels)
  levels = levels or {}
  last_levels = levels
  if not hl_ready then set_hl() end
  ensure_buf()
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for id, c in pairs(layout.cells()) do
    local t = levels[id]
    local group = "KeyHeatKey"
    if t and t > 0 then group = "KeyHeat" .. math.min(STEPS, math.max(1, math.ceil(t * STEPS))) end
    vim.api.nvim_buf_set_extmark(buf, ns, c.row, c.col_s, { end_col = c.col_e, hl_group = group })
  end
end

function M.open()
  wanted = true
  if not hl_ready then set_hl() end
  ensure_buf()
  show_win()
  M.draw(last_levels)
end

function M.close()
  wanted = false
  hide_win()
  if buf and vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_delete(buf, { force = true })
  end
  buf = nil
  last_levels = {}
end

function M.reposition()
  if not wanted then return end
  if not fits() then
    hide_win()
  elseif M.is_open() then
    vim.api.nvim_win_set_config(win, config())
  else
    show_win()
  end
end

return M
