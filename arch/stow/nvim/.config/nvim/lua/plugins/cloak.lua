return {
  'laytan/cloak.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  cmd = { 'CloakEnable', 'CloakDisable', 'CloakToggle', 'CloakPreviewLine' },
  config = function()
    require('cloak').setup {
      enabled = true,
      cloak_character = '*',
      highlight_group = 'Comment',
      patterns = {
        {
          file_pattern = {
            '.env*',
            'appsettings.*',
          },
          cloak_pattern = { '=.+', ': ".*"' },
        },
      },
    }
  end,
}
