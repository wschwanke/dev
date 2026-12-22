return {
  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>f",
        function()
          require("conform").format({ async = false, lsp_format = "fallback", timeout_ms = 10000 })
        end,
        mode = "",
        desc = "[F]ormat buffer",
      },
      {
        "<leader>F",
        function()
          require("conform").format({
            async = false,
            lsp_format = "fallback",
            formatters = { "injected" },
            timeout_ms = 10000,
          })
        end,
        mode = { "n", "x" },
        desc = "[F]ormat Injected Langs",
      },
    },
    opts = {
      notify_on_error = true,
      format_on_save = false,
      default_format_opts = {
        timeout_ms = 3000,
        async = false,
        quiet = false,
        lsp_format = "fallback",
      },
      formatters_by_ft = {
        lua = { "stylua" },
        sh = { "shfmt" },
        cs = { "csharpier" },
        gleam = { "gleam" },
      },
      formatters = {
        injected = { options = { ignore_errors = true } },
      },
    },
  },
  {
    -- Mason packages for the formatters above (see `tools` in lua/plugins/lsp.lua).
    "neovim/nvim-lspconfig",
    opts = { tools = { "stylua", "shfmt", "csharpier" } },
  },
}
