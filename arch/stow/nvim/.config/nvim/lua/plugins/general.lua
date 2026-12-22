return {
  {
    'nvim-mini/mini.icons',
    version = '*',
    lazy = true,
    -- Loaded on first use; anything that asks for nvim-web-devicons gets the mini.icons mock.
    init = function()
      package.preload['nvim-web-devicons'] = function()
        require('mini.icons').mock_nvim_web_devicons()
        return package.loaded['nvim-web-devicons']
      end
    end,
    config = function()
      require('mini.icons').setup()
    end,
  },
  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
      -- delay between pressing a key and opening which-key (milliseconds)
      -- this setting is independent of vim.opt.timeoutlen
      delay = 100,
      -- Document existing key chains
      spec = {
        { '<leader>l',  group = '[L]SP',              mode = { 'n', 'x' } },
        { '<leader>s',  group = '[S]earch' },
        { '<leader>so', group = 'Search [O]rg' },
        { '<leader>o',  group = '[O]rg' },
        { '<leader>od', group = 'Org [D]ate' },
        { '<leader>h',  group = '[H]arpoon',          mode = { 'n', 'v' } },
        { '<leader>g',  group = '[G]it / [G]enerate' },
        { '<leader>u',  group = '[U]ndotree / [U]I' },
        { '<leader>C',  group = '[C]loak' },
        { '<leader>x',  group = 'Quickfi[x] / Lists' },
      },
    },
  },
}
