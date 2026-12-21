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

local ROWS = {
  concat({ k("esc") }, chars("1234567890"), { k("bs", "⌫") }),
  concat({ { label = " " } }, chars("qwertyuiop")),
  concat(chars("asdfghjkl;"), { k("enter", "⏎") }),
  concat({ k("shift", "⇧") }, chars("zxcvbnm,./")),
  { k("ctrl", "⌃"), k("alt", "⌥"), k("space", "▁▁▁▁▁▁▁▁") },
}

local lines, cells, width

local function build()
  lines, cells, width = {}, {}, 0
  for r, row in ipairs(ROWS) do
    local parts, col = {}, 0
    for i, key in ipairs(row) do
      if i > 1 then
        parts[#parts + 1] = " "
        col = col + 1
      end
      if key.id then
        cells[key.id] = { row = r - 1, col_s = col, col_e = col + #key.label }
      end
      parts[#parts + 1] = key.label
      col = col + #key.label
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
