return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              disableOrganizeImports = true,
              analysis = {
                typeCheckingMode = "standard",
              },
            },
          },
        },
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
