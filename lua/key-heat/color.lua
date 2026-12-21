local M = {}

local function ch(c, shift) return math.floor(c / 2 ^ shift) % 256 end

---Linear blend of two 0xRRGGBB colours; t=0 gives a, t=1 gives b.
---@param a integer
---@param b integer
---@param t number
---@return integer
function M.blend(a, b, t)
  local out = 0
  for _, shift in ipairs({ 16, 8, 0 }) do
    local v = math.floor(ch(a, shift) + (ch(b, shift) - ch(a, shift)) * t + 0.5)
    out = out + v * 2 ^ shift
  end
  return math.floor(out)
end

---Resolve a highlight group's RGB fg/bg (links followed), swapping them if `reverse`.
---@param name string
---@return {fg?: integer, bg?: integer}
function M.resolve(name)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  if not ok or not hl then return {} end
  local fg, bg = hl.fg, hl.bg
  if hl.reverse then fg, bg = bg, fg end
  return { fg = fg, bg = bg }
end

return M
