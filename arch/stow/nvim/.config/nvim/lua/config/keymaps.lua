local map = vim.keymap.set

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`
-- Set highlight on search, but clear on pressing <Esc> in normal mode
map('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear Search Highlight' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit Terminal Mode' })

-- map('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move Block Down' })
-- map('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move Block Up' })

-- map('n', 'J', 'mzJ`z', { desc = 'Join Lines (cursor stays)' })
map('n', '<C-d>', '<C-d>zz', { desc = 'Half-Page Down (centered)' })
map('n', '<C-u>', '<C-u>zz', { desc = 'Half-Page Up (centered)' })
-- map('n', 'n', 'nzzzv', { desc = 'Next Search Result (centered)' })
-- map('n', 'N', 'Nzzzv', { desc = 'Prev Search Result (centered)' })



map({ 'n', 'v' }, '<leader>y', [["+y]], { desc = '[Y]ank to System Clipboard' })
map('n', '<leader>Y', [["+Y]], { desc = '[Y]ank Line to System Clipboard' })
map('x', '<leader>p', [["_dP]], { desc = '[P]aste Over (keep register)' })
map({ 'n', 'v' }, '<leader>d', [["_d]], { desc = '[D]elete to Black Hole' })
map({ 'n', 'v' }, '<leader>c', [["_c]], { desc = '[C]hange to Black Hole' })

-- better up/down
map({ "n", "x" }, { "j", "<Down>" }, "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, { "k", "<Up>" }, "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- Resize window using <ctrl> arrow keys
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

-- Move Lines
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

-- buffers
map("n", { "<S-h>", "[b" }, "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", { "<S-l>", "]b" }, "<cmd>bnext<cr>", { desc = "Next Buffer" })

-- file browser: the builtin directory listing (:help dir)
map("n", "<leader>b", "<Plug>(nvim-dir-up)", { desc = "Open File [B]rowser" })
map("n", "<leader>B", "<cmd>edit .<cr>", { desc = "Open File [B]rowser in CWD" })

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- better indenting
map("x", "<", "<gv", { desc = "Indent Left (keep selection)" })
map("x", ">", ">gv", { desc = "Indent Right (keep selection)" })

-- commenting
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

-- location list
map("n", "<leader>xl", function()
  local success, err = pcall(vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Lists: Toggle [L]ocation List" })

-- quickfix list
map("n", "<leader>xq", function()
  local success, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Lists: Toggle [Q]uickfix List" })

map("n", "[q", vim.cmd.cprev, { desc = "Previous Quickfix" })
map("n", "]q", vim.cmd.cnext, { desc = "Next Quickfix" })

-- diagnostic
local diagnostic_goto = function(next, severity)
  return function()
    vim.diagnostic.jump({
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    })
  end
end

-- map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

-- uuid
local function insert_uuid()
  local id = vim.fn.system('uuidgen'):gsub('%s+', '')
  vim.api.nvim_put({ id }, 'c', false, true)
end
map('n', '<leader>Gu', insert_uuid, { desc = 'Generate: [U]UID v4' })
map('i', '<C-g>', insert_uuid, { desc = 'Insert UUID v4' })

-- undotree: built into Neovim 0.12 as an opt-in package
map('n', '<leader>ut', function()
  vim.cmd.packadd('nvim.undotree')
  require('undotree').open()
end, { desc = 'Undotree: [T]oggle' })

-- stylua: ignore start

-- highlights under cursor
map("n", "<leader>ui", vim.show_pos, { desc = "UI: [I]nspect Position" })
map("n", "<leader>uI", function() vim.treesitter.inspect_tree() vim.api.nvim_input("I") end, { desc = "UI: [I]nspect Tree" })

-- cloak
map("n", "<leader>Ce", "<cmd>CloakEnable<cr>", { desc = "Cloak: [E]nable" })
map("n", "<leader>Cd", "<cmd>CloakDisable<cr>", { desc = "Cloak: [D]isable" })
map("n", "<leader>Ct", "<cmd>CloakToggle<cr>", { desc = "Cloak: [T]oggle" })


