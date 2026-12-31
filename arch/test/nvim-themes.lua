local failed = false

for _, path in ipairs(arg) do
  local preset = vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
  local matches = 0
  if preset.nvimTheme then
    _G.TeamoXtremo = { theme = preset.nvimTheme }
    for _, spec in ipairs(dofile("stow/nvim/.config/nvim/lua/config/themes.lua")) do
      if spec.cond() then
        matches = matches + 1
      end
    end
  end
  if matches ~= 1 then
    print(("%s: nvimTheme %s matches %d plugins in themes.lua, expected 1"):format(path, vim.inspect(preset.nvimTheme), matches))
    failed = true
  end
  if type(preset.doomTheme) ~= "string" or preset.doomTheme == "" then
    print(("%s: missing non-empty doomTheme"):format(path))
    failed = true
  end
end

os.exit(failed and 1 or 0)
