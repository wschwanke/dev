return {
  {
    'supermaven-inc/supermaven-nvim',
    -- Off until asked for with `:SupermavenStart`.
    lazy = true,
    init = function()
      -- Loading runs setup, which starts Supermaven and replaces this command
      -- with the plugin's own, alongside Stop, Toggle, Status and the rest.
      vim.api.nvim_create_user_command('SupermavenStart', function()
        require('lazy').load { plugins = { 'supermaven-nvim' } }
      end, { desc = 'Load and start Supermaven' })
    end,
    config = function()
      require('supermaven-nvim').setup {}
    end,
  },
}
