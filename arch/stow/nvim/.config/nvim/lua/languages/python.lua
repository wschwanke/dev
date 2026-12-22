return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              -- Ruff handles import organization.
              disableOrganizeImports = true,
              analysis = {
                -- Default "recommended" is very strict on untyped code.
                typeCheckingMode = "standard",
              },
            },
          },
        },
        -- Provides lint diagnostics/code actions and installs the `ruff` Mason
        -- package used by conform below.
        ruff = {},
      },
      setup = {
        ruff = function()
          -- Let basedpyright own hover; done via LspAttach so we don't clobber
          -- lspconfig's on_attach.
          vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup("ruff-attach", { clear = true }),
            callback = function(event)
              local client = vim.lsp.get_client_by_id(event.data.client_id)
              if client and client.name == "ruff" then
                client.server_capabilities.hoverProvider = false
              end
            end,
          })
        end,
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
      },
    },
  },
}
