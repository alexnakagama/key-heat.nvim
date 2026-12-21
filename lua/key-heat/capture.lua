local M = {}

local SHIFTED = {
  ["!"] = "1", ["@"] = "2", ["#"] = "3", ["$"] = "4", ["%"] = "5",
  ["^"] = "6", ["&"] = "7", ["*"] = "8", ["("] = "9", [")"] = "0",
  [":"] = ";", ["<"] = ",", [">"] = ".", ["?"] = "/",
}

local NAMED = {
  space = "space", esc = "esc", cr = "enter", enter = "enter",
  bs = "bs", ["return"] = "enter",
}

local VALID = "^[a-z0-9;,./]$"

local function base(key)
  if NAMED[key] then return { NAMED[key] } end
  if key:match("^%u$") then return { "shift", key:lower() } end
  if SHIFTED[key] then return { "shift", SHIFTED[key] } end
  if key:match(VALID) then return { key } end
  return nil
end

---@param typed string
---@return string[]
function M.normalize(typed)
  if type(typed) ~= "string" or typed == "" then return {} end
  local ok, kt = pcall(vim.fn.keytrans, typed)
  if not ok or kt == "" then return {} end

  local inner = kt:match("^<(.+)>$")
  if inner and #kt > 1 then
    local mod, key = inner:match("^([CMA])%-(.+)$")
    if mod then
      local b = base(key:lower())
      if not b or #b ~= 1 then return {} end
      return { mod == "C" and "ctrl" or "alt", b[1] }
    end
    return base(inner:lower()) or {}
  end

  -- Single printable character (multi-key strings are ignored).
  if vim.fn.strchars(kt) ~= 1 then return {} end
  return base(kt) or {}
end

return M
