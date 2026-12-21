local M = {}

local function k(id, label) return { id = id, label = label or id } end

local function chars(s)
  local out = {}
  for c in s:gmatch(".") do out[#out + 1] = k(c) end
  return out
end

local function concat(...)
  local out = {}
  for _, t in ipairs({ ... }) do vim.list_extend(out, t) end
  return out
end

-- Each row: indent (display cols) + keys. Keys are drawn as padded caps (" x ")
-- separated by one blank column.
local ROWS = {
  { indent = 0, concat({ k("esc") }, chars("1234567890"), { k("bs", "⌫") }) },
  { indent = 8, chars("qwertyuiop") },
  { indent = 9, concat(chars("asdfghjkl;"), { k("enter", "⏎") }) },
  { indent = 7, concat({ k("shift", "⇧") }, chars("zxcvbnm,./")) },
  { indent = 11, { k("ctrl", "⌃"), k("alt", "⌥"), k("space", ("▁"):rep(17)) } },
}

local lines, cells, width

local function build()
  lines, cells, width = {}, {}, 0
  for r, row in ipairs(ROWS) do
    local parts = { (" "):rep(row.indent) }
    local col = row.indent -- byte col (indent is ASCII)
    for i, key in ipairs(row[1]) do
      if i > 1 then
        parts[#parts + 1] = " "
        col = col + 1
      end
      local cap = " " .. key.label .. " "
      cells[key.id] = { row = r - 1, col_s = col, col_e = col + #cap }
      parts[#parts + 1] = cap
      col = col + #cap
    end
    local line = table.concat(parts)
    lines[r] = line
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
end

function M.lines()
  if not lines then build() end
  return vim.deepcopy(lines)
end

function M.cells()
  if not cells then build() end
  return vim.deepcopy(cells)
end

function M.width()
  if not width then build() end
  return width
end

return M
