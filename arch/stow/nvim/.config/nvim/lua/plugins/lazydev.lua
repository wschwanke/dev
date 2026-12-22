return {
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        -- Load snacks.nvim types when the `Snacks` global is found
        { path = 'snacks.nvim', words = { 'Snacks' } },
        -- Load lazy.nvim types when the `LazySpec` annotation is found
        { path = 'lazy.nvim', words = { 'LazySpec' } },
      },
    },
  },
  {
    -- Completes module names in `require("...")` from every installed plugin,
    -- not only the ones already loaded. Lua buffers only.
    'saghen/blink.cmp',
    optional = true,
    opts = {
      sources = {
        per_filetype = {
          lua = { inherit_defaults = true, 'lazydev' },
        },
        providers = {
          lazydev = {
            name = 'LazyDev',
            module = 'lazydev.integrations.blink',
            score_offset = 100,
          },
        },
      },
    },
  },
}
