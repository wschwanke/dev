return {
  {
    'supermaven-inc/supermaven-nvim',
    lazy = true,
    init = function()
      vim.api.nvim_create_user_command('SupermavenStart', function()
        require('lazy').load { plugins = { 'supermaven-nvim' } }
      end, { desc = 'Load and start Supermaven' })
    end,
    config = function()
      require('supermaven-nvim').setup {}
    end,
  },
}
