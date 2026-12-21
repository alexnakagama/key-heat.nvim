if vim.g.loaded_key_heat then return end
vim.g.loaded_key_heat = 1

vim.api.nvim_create_user_command("KeyHeat", function(c)
  local kh = require("key-heat")
  local sub = c.fargs[1] or "toggle"
  if not vim.tbl_contains(kh.complete(), sub) then
    vim.notify("KeyHeat: unknown subcommand " .. sub, vim.log.levels.ERROR)
    return
  end
  kh[sub]()
end, {
  nargs = "?",
  complete = function() return require("key-heat").complete() end,
})
