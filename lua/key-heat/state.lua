local State = {}
State.__index = State

local M = {}

---@param opts {hot_ms: integer, warm_ms: integer}
function M.new(opts)
  return setmetatable({
    hot_ms = opts.hot_ms,
    warm_ms = opts.warm_ms,
    pressed = {},
  }, State)
end

function State:press(ids, now_ms)
  for _, id in ipairs(ids) do self.pressed[id] = now_ms end
end

function State:levels(now_ms)
  local out = {}
  for id, t in pairs(self.pressed) do
    local age = now_ms - t
    if age < self.hot_ms then
      out[id] = 1
    elseif age < self.warm_ms then
      out[id] = (self.warm_ms - age) / (self.warm_ms - self.hot_ms)
    else
      self.pressed[id] = nil
    end
  end
  return out
end

function State:is_idle()
  return next(self.pressed) == nil
end

return M
