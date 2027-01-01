return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    cond = function()
      return vim.startswith(TeamoXtremo.theme, "catppuccin")
    end,
    opts = {
      flavour = "mocha",
      integrations = {
        blink_cmp = true,
        treesitter = true,
        which_key = true,
        gitsigns = true,
        fidget = true,
      },
    },
  },
  {
    "scottmckendry/cyberdream.nvim",
    lazy = false,
    priority = 1000,
    cond = function()
      return TeamoXtremo.theme == "cyberdream"
    end,
  },
  {
    "oldjobobo/retro-82.nvim",
    lazy = false,
    priority = 1000,
    cond = function()
      return TeamoXtremo.theme == "retro82"
    end,
    main = "retro82",
    opts = {
      transparent = false,
      terminal_colors = true,
    },
  },
  {
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000,
    cond = function()
      return TeamoXtremo.theme == "gruvbox-material"
    end,
    init = function()
      vim.g.gruvbox_material_background = "hard"
      vim.g.gruvbox_material_foreground = "material"
    end,
  },
  {
    "nyoom-engineering/oxocarbon.nvim",
    lazy = false,
    priority = 1000,
    cond = function()
      return TeamoXtremo.theme == "oxocarbon"
    end,
  },
  {
    "neanias/everforest-nvim",
    lazy = false,
    priority = 1000,
    cond = function()
      return TeamoXtremo.theme == "everforest"
    end,
    config = function()
      require("everforest").setup({
        background = "medium",
        transparent_background_level = 0,
        italics = true,
        disable_italic_comments = false,
        sign_column_background = "grey",
        ui_contrast = "low",
        dim_inactive_windows = false,
        diagnostic_text_highlight = true,
        diagnostic_virtual_text = "coloured",
        diagnostic_line_highlight = true,
        spell_foreground = false,
        show_eob = true,
        float_style = "bright",
        on_highlights = function(hl, palette)
          hl.CurrentWord = { bg = palette.bg3 }
        end,
      })
    end,
  },
}
