local s = require("key-heat.state").new({ hot_ms = 150, warm_ms = 400 })
local function near(a, b) return a and math.abs(a - b) < 1e-9 end
assert(s:is_idle())
s:press({ "shift", "a" }, 1000)
assert(not s:is_idle())
local l = s:levels(1100)
assert(l.a == 1 and l.shift == 1)
l = s:levels(1275) -- age 275: halfway between 150 and 400
assert(near(l.a, 0.5), tostring(l.a))
s:press({ "a" }, 1300) -- reset age
l = s:levels(1350)
assert(l.a == 1 and near(l.shift, (400 - 350) / 250))
l = s:levels(1450)
assert(near(l.a, (400 - 150) / 250) and l.shift == nil)
l = s:levels(1800)
assert(next(l) == nil and s:is_idle())
print("state_spec ok")
