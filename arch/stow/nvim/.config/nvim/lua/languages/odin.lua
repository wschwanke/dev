return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- ols, odinfmt and odin are source builds symlinked into ~/.local/bin
        -- (~/Tools/ols, ~/Tools/Odin) so ols always matches the compiler; keep
        -- Mason from installing (and PATH-shadowing) its own copy. ols finds
        -- `builtin/` next to its resolved binary and the core collection via
        -- `odin root`, so no extra env is needed.
        ols = {
          mason = false,
          cmd = { "ols" },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        odin = { "odinfmt" },
      },
      formatters = {
        -- odinfmt -stdin looks for odinfmt.json upward from its cwd; start at
        -- the buffer's directory instead of Neovim's cwd.
        odinfmt = {
          cwd = function(_, ctx)
            return vim.fs.dirname(ctx.filename)
          end,
        },
      },
    },
  },
  {
    "saghen/blink.cmp",
    optional = true,
    opts = {
      sources = {
        providers = {
          lsp = {
            override = {
              -- ols answers an empty implicit selector followed by a comma
              -- (`f(A[.], b)`) with an empty list marked complete, so blink never
              -- asks again while you type `.Gr`. Mark empty odin responses
              -- incomplete to force a refetch on the next keystroke. blink's LSP
              -- source also caches each client's raw response, so flag that too.
              get_completions = function(self, context, callback)
                return self:get_completions(context, function(response)
                  if response and #response.items == 0 and vim.bo[context.bufnr].filetype == "odin" then
                    response.is_incomplete_forward = true
                    for _, entry in pairs(require("blink.cmp.sources.lsp.cache").entries) do
                      if #entry.response.items == 0 then
                        entry.response.is_incomplete_forward = true
                      end
                    end
                  end
                  callback(response)
                end)
              end,
            },
          },
        },
      },
    },
  },
}
