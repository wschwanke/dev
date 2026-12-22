--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lazy.nvim")

if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
end ---@diagnostic disable-next-line: undefined-field

vim.opt.rtp:prepend(lazypath)

require("config.teamoxtremo")
require("config.autocmds")
require("config.keymaps")
require("config.options")

require("lazy").setup({
  { import = "config/themes" },
  { import = "plugins" },
  { import = "languages" },
  { import = "formatting" },
}, {
  checker = {
    enabled = true, -- check for plugin updates periodically
    notify = false, -- don't notify on update
  }, -- automatically check for plugin updates
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        "netrwPlugin", -- replaced by the builtin directory browser (:help dir)
        "tarPlugin",
        "tutor",
        "zip",
      },
    },
  },
  change_detection = {
    notify = false,
  },
})

vim.cmd.colorscheme(TeamoXtremo.theme)
