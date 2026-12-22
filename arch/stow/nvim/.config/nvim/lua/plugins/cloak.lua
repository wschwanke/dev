return {
  'laytan/cloak.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  cmd = { 'CloakEnable', 'CloakDisable', 'CloakToggle', 'CloakPreviewLine' },
  config = function()
    require('cloak').setup {
      enabled = true,
      cloak_character = '*',
      -- The applied highlight group (colors) on the cloaking, see `:h highlight`.
      highlight_group = 'Comment',
      patterns = {
        {
          -- Match any file starting with ".env".
          -- This can be a table to match multiple file patterns.
          file_pattern = {
            '.env*',
            'appsettings.*',
          },
          -- Match an equals sign and any character after it.
          -- This can also be a table of patterns to cloak,
          -- example: cloak_pattern = { ":.+", "-.+" } for yaml files.
          cloak_pattern = { '=.+', ': ".*"' },
        },
      },
    }
  end,
}
