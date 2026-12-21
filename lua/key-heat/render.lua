local layout = require("key-heat.layout")

local M = {}

local ns = vim.api.nvim_create_namespace("key-heat")
local buf, win
local wanted = false
local last_levels = {}

local function set_hl()
  vim.api.nvim_set_hl(0, "KeyHeatHot", { default = true, link = "IncSearch" })
  vim.api.nvim_set_hl(0, "KeyHeatWarm", { default = true, link = "Search" })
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

function M.draw(levels)
  levels = levels or {}
  last_levels = levels
  set_hl()
  ensure_buf()
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local cells = layout.cells()
  for id, level in pairs(levels) do
    local c = cells[id]
    if c then
      vim.api.nvim_buf_set_extmark(buf, ns, c.row, c.col_s, {
        end_col = c.col_e,
        hl_group = level == "hot" and "KeyHeatHot" or "KeyHeatWarm",
      })
    end
  end
end

function M.open()
  wanted = true
  set_hl()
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
