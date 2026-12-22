return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      "moyiz/blink-emoji.nvim",
      "nvim-mini/mini.icons",
    },

    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        preset = "default",
        ["<Tab>"] = {},
        ["<S-Tab>"] = {},
        ["<A-1>"] = {
          function(cmp)
            cmp.accept({ index = 1 })
          end,
        },
        ["<A-2>"] = {
          function(cmp)
            cmp.accept({ index = 2 })
          end,
        },
        ["<A-3>"] = {
          function(cmp)
            cmp.accept({ index = 3 })
          end,
        },
        ["<A-4>"] = {
          function(cmp)
            cmp.accept({ index = 4 })
          end,
        },
        ["<A-5>"] = {
          function(cmp)
            cmp.accept({ index = 5 })
          end,
        },
        ["<A-6>"] = {
          function(cmp)
            cmp.accept({ index = 6 })
          end,
        },
        ["<A-7>"] = {
          function(cmp)
            cmp.accept({ index = 7 })
          end,
        },
        ["<A-8>"] = {
          function(cmp)
            cmp.accept({ index = 8 })
          end,
        },
        ["<A-9>"] = {
          function(cmp)
            cmp.accept({ index = 9 })
          end,
        },
        ["<A-0>"] = {
          function(cmp)
            cmp.accept({ index = 10 })
          end,
        },
        ["<C-l>"] = { "snippet_forward", "fallback" },
        ["<C-h>"] = { "snippet_backward", "fallback" },
      },

      fuzzy = {
        sorts = {
          "exact",
          "score",
          "sort_text",
        },
      },

      appearance = {
        -- set to 'mono' for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- adjusts spacing to ensure icons are aligned
        nerd_font_variant = "mono",
      },

      completion = {
        trigger = {
          show_on_backspace = true,
        },
        accept = {
          auto_brackets = {
            enabled = true,
          },
        },
        menu = {
          min_width = 15,
          max_height = 10,
          draw = {
            treesitter = { "lsp" },
            columns = { { "label", "label_description", gap = 1 }, { "kind_icon", "kind" }, { "item_idx" } },
            components = {
              item_idx = {
                text = function(ctx)
                  return ctx.idx == 10 and "0" or ctx.idx >= 10 and " " or tostring(ctx.idx)
                end,
                highlight = "BlinkCmpItemIdx", -- optional, only if you want to change its color
              },
              kind_icon = {
                text = function(ctx)
                  local icon = ctx.kind_icon
                  if vim.tbl_contains({ "Path" }, ctx.source_name) then
                    local dev_icon, _ = require("nvim-web-devicons").get_icon(ctx.label)
                    if dev_icon then
                      icon = dev_icon
                    end
                  elseif not ctx.item.kind_icon then
                    -- A source that sets its own icon keeps it, e.g. the colour
                    -- swatch on Tailwind and CSS colour items.
                    icon = MiniIcons.get("lsp", ctx.kind)
                  end

                  return icon .. ctx.icon_gap
                end,

                -- Optionally, use the highlight groups from nvim-web-devicons
                -- You can also add the same function for `kind.highlight` if you want to
                -- keep the highlight groups in sync with the icons.
                highlight = function(ctx)
                  local hl = ctx.kind_hl
                  if vim.tbl_contains({ "Path" }, ctx.source_name) then
                    local dev_icon, dev_hl = require("nvim-web-devicons").get_icon(ctx.label)
                    if dev_icon then
                      hl = dev_hl
                    end
                  end
                  -- Priority above the cursor line so the selected row keeps its icon colour.
                  return { { group = hl, priority = 20000 } }
                end,
              },
            },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
        -- Preview of the selected item, inline after the cursor.
        ghost_text = { enabled = true },
      },

      sources = {
        per_filetype = {
          org = { "orgmode" },
        },
        providers = {
          orgmode = {
            name = "Orgmode",
            module = "orgmode.org.autocompletion.blink",
            fallbacks = { "buffer" },
          },
          snippets = {
            opts = {
              -- Only the snippets in <config>/snippets; no friendly-snippets.
              friendly_snippets = false,
              extended_filetypes = {
                javascriptreact = { "javascript" },
                typescript = { "javascript" },
                typescriptreact = { "javascript" },
              },
            },
          },
          emoji = {
            module = "blink-emoji",
            name = "Emoji",
            score_offset = 15,
            opts = { insert = true },
            -- `:` is everywhere in code, so only offer emoji in prose.
            should_show_items = function()
              return vim.tbl_contains({ "gitcommit", "markdown", "text" }, vim.bo.filetype)
            end,
          },
        },
        default = { "lsp", "path", "snippets", "buffer", "emoji" },
      },

      term = {
        enabled = true,
        -- blink has no shell source, so offer words from visible buffers and
        -- paths. Only in a plain :terminal, not inside TUIs that set a filetype.
        sources = function()
          return vim.bo.filetype == "" and { "buffer", "path" } or {}
        end,
        -- Up and Down stay with the shell for history.
        keymap = { preset = "inherit", ["<Up>"] = {}, ["<Down>"] = {} },
      },

      cmdline = {
        enabled = true,
        keymap = {
          preset = "cmdline",
          ["<Right>"] = {},
          ["<Left>"] = {},
        },
        completion = {
          list = { selection = { preselect = false } },
          menu = {
            auto_show = function()
              return vim.fn.getcmdtype() == ":"
            end,
          },
          ghost_text = { enabled = true },
        },
      },
    },
  },
}
