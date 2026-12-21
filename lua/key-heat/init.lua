local capture = require("key-heat.capture")
local render = require("key-heat.render")
local State = require("key-heat.state")

local M = {}

local defaults = { enabled = true, hot_ms = 150, warm_ms = 400, tick_ms = 40 }
local opts = vim.deepcopy(defaults)
local state = State.new(opts)
local timer
local ns = vim.api.nvim_create_namespace("key-heat-capture")
local group
local visible = false

local function now() return vim.uv.now() end

local function stop_ticker()
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end
end

local function ensure_ticker()
  if timer or not visible then return end
  timer = vim.uv.new_timer()
  timer:start(0, opts.tick_ms, vim.schedule_wrap(function()
    if not visible then return stop_ticker() end
    render.draw(state:levels(now()))
    if state:is_idle() then stop_ticker() end
  end))
end

function M.show()
  visible = true
  render.open()
  ensure_ticker()
end

function M.hide()
  visible = false
  stop_ticker()
  render.close()
end

function M.toggle()
  if visible then M.hide() else M.show() end
end

function M.setup(o)
  opts = vim.tbl_extend("force", defaults, o or {})
  stop_ticker()
  state = State.new(opts)
  vim.on_key(function(_, typed)
    if not typed or typed == "" then return end
    state:press(capture.normalize(typed), now())
    ensure_ticker()
  end, ns)
  group = vim.api.nvim_create_augroup("KeyHeat", { clear = true })
  vim.api.nvim_create_autocmd("VimResized", { group = group, callback = render.reposition })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      render.refresh_hl()
      if visible then render.draw(state:levels(now())) end
    end,
  })
  if opts.enabled then M.show() else M.hide() end
end

function M.complete()
  return { "toggle", "show", "hide" }
end

return M
