return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          -- clangd ships with the Arch `clang` package, not Mason. System clangd
          -- matches the system compiler's resource dir and headers.
          mason = false,
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
          },
          init_options = {
            usePlaceholders = true,
            completeUnimported = true,
            clangdFileStatus = true,
          },
        },
      },
      setup = {
        clangd = function()
          -- Buffer-local keymap for the source/header toggle that lspconfig's
          -- own on_attach registers. Done via LspAttach rather than on_attach so
          -- we don't clobber lspconfig's on_attach (functions don't deep-merge).
          vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup("clangd-attach", { clear = true }),
            callback = function(event)
              local client = vim.lsp.get_client_by_id(event.data.client_id)
              if not client or client.name ~= "clangd" then
                return
              end
              vim.keymap.set(
                "n",
                "<leader>lh",
                "<cmd>LspClangdSwitchSourceHeader<cr>",
                { buffer = event.buf, desc = "LSP: Switch Source/[H]eader" }
              )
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
        c = { "clang-format" },
        cpp = { "clang-format" },
        cuda = { "clang-format" },
      },
    },
  },
}
