local layout = require("key-heat.layout")
local lines, cells = layout.lines(), layout.cells()

assert(#lines == 5, "expected 5 rows")

local ids = {}
for c in ("abcdefghijklmnopqrstuvwxyz1234567890;,./"):gmatch(".") do ids[#ids + 1] = c end
vim.list_extend(ids, { "shift", "ctrl", "alt", "space", "esc", "enter", "bs" })
for _, id in ipairs(ids) do
  local c = cells[id]
  assert(c, "missing cell " .. id)
  local line = lines[c.row + 1]
  assert(line, "bad row for " .. id)
  assert(c.col_s < c.col_e and c.col_e <= #line, "bad range for " .. id)
  if #id == 1 then
    assert(vim.trim(line:sub(c.col_s + 1, c.col_e)) == id, "label mismatch for " .. id)
  end
end

local function dcol(id)
  local c = cells[id]
  return vim.fn.strdisplaywidth(lines[c.row + 1]:sub(1, c.col_s))
end
for id, col in pairs({ ["1"] = 6, q = 8, a = 9, z = 11 }) do
  assert(dcol(id) == col, id .. " at " .. dcol(id) .. ", want " .. col)
end

local n = 0
for _ in pairs(cells) do n = n + 1 end
assert(n == #ids, "unexpected extra cells: " .. n)

local w = layout.width()
for _, l in ipairs(lines) do assert(vim.fn.strdisplaywidth(l) <= w) end
assert(w >= 44 and w <= 52, "width " .. w)
print("layout_spec ok, width=" .. w)
