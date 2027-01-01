return {
  "dmtrKovalenko/fff",
  build = function()
    require("fff.download").download_or_build_binary()
  end,
  lazy = false,
  opts = {},
  keys = {
    {
      "<leader><space>",
      function()
        require("fff").find_files()
      end,
      desc = "Find Files",
    },
    {
      "<leader>sf",
      function()
        require("fff").find_files()
      end,
      desc = "Search: [F]iles",
    },
    {
      "<leader>sg",
      function()
        require("fff").live_grep()
      end,
      desc = "Search: [G]rep",
    },
    {
      "<leader>sw",
      function()
        require("fff").live_grep_under_cursor()
      end,
      mode = { "n", "x" },
      desc = "Search: Grep [W]ord/Selection",
    },
  },
}
