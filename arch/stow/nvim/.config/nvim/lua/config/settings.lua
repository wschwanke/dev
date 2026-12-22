local M = {}

-- Read active theme from ~/.config/theme/current.json (managed by `xtm-theme-apply`),
-- falling back to "everforest". Must match a plugin spec in lua/config/themes.lua.
local function load_shared_theme()
  local path = vim.fn.expand("~/.config/theme/current.json")
  if vim.fn.filereadable(path) ~= 1 then
    return "everforest"
  end
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok or not lines then
    return "everforest"
  end
  local decoded_ok, data = pcall(vim.json.decode, table.concat(lines, "\n"))
  if not decoded_ok or type(data) ~= "table" then
    return "everforest"
  end
  if data.mode == "light" or data.mode == "dark" then
    vim.o.background = data.mode
  end
  return data.nvimTheme or "everforest"
end

M.theme = load_shared_theme()

M.treesitter = {
  "astro",
  "bash",
  "c",
  "c_sharp",
  "cpp",
  "css",
  "diff",
  "dockerfile",
  "eex",
  "elixir",
  "git_rebase",
  "gitcommit",
  "gitignore",
  "gleam",
  "glsl",
  "go",
  "gomod",
  "gosum",
  "gowork",
  "heex",
  "hlsl",
  "html",
  "ini",
  "javascript",
  "jsdoc",
  "json",
  "lua",
  "luadoc",
  "luap",
  "make",
  "markdown",
  "markdown_inline",
  "odin",
  "printf",
  "prisma",
  "python",
  "qmldir",
  "qmljs",
  "query",
  "razor",
  "regex",
  "scss",
  "svelte",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "xml",
  "yaml",
  "zig",
}

M.icons = {
  diagnostics = {
    Error = "󰅚 ",
    Warn = "󰀪 ",
    Info = "󰋽 ",
    Hint = "󰌶 ",
  },
  git = {
    added = " ",
    modified = " ",
    removed = " ",
  },
}

return M
