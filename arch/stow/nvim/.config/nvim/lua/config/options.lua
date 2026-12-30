require("config.remote_clipboard").setup()
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.filetype.add({
  extension = {
    cshtml = "razor",
    hlsl = "hlsl",
    hlsli = "hlsl",
    fx = "hlsl",
    fxh = "hlsl",
  },
})

local opt = vim.opt

opt.guicursor = ""
opt.autowrite = true
opt.completeopt = "menu,menuone,noselect"
opt.conceallevel = 2
opt.cursorline = true
opt.expandtab = true
opt.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
}
opt.foldlevel = 99
opt.foldmethod = "indent"
opt.foldtext = ""
opt.formatoptions = "jcroqlnt"
opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --vimgrep"
opt.ignorecase = true
opt.inccommand = "nosplit"
opt.jumpoptions = "view"
opt.laststatus = 3
opt.linebreak = true
opt.list = true
opt.mouse = ""
opt.number = true
opt.pumblend = 10
opt.pumheight = 10
opt.relativenumber = true
opt.ruler = false
opt.scrolloff = 4
opt.scrolloffpad = 1
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
opt.shiftround = true
opt.shiftwidth = 2
opt.shortmess:append({ W = true, I = true, c = true, C = true, u = true })
opt.showmode = false
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.smartcase = true
opt.smartindent = true
opt.smoothscroll = true
opt.spelllang = { "en" }
opt.splitbelow = true
opt.splitkeep = "screen"
opt.splitright = true
opt.tabstop = 2
opt.termguicolors = true
opt.timeoutlen = vim.g.vscode and 800 or 200
opt.undofile = true
opt.undolevels = 10000
local undodir = vim.fn.expand('~/.vim/undodir')
vim.fn.mkdir(undodir, 'p') -- Neovim doesn't auto-create custom undodirs
opt.undodir = undodir
opt.undofile = true
opt.updatetime = 100 -- Save swap file and trigger CursorHold
opt.virtualedit = "block" -- Allow cursor to move where there is no text in visual block mode
opt.wildmode = "longest:full,full" -- Command-line completion mode
opt.winminwidth = 5 -- Minimum window width
opt.wrap = false -- Disable line wrap
opt.colorcolumn = "100" -- Show vertical line at column 100

vim.g.markdown_recommended_style = 0

-- (`nvim --headless` has no UI to mark, and the command errors without one.)
if (vim.env.SSH_CONNECTION or vim.env.SSH_TTY) and #vim.api.nvim_list_uis() > 0 then
  vim.cmd("silent detach!")
end

