vim.filetype.add({
  extension = {
    ldtk = "json",
    ldtkl = "json",
  },
})

return {
  {
    "b0o/SchemaStore.nvim",
    lazy = true,
    version = false,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        jsonls = {
          before_init = function(_, new_config)
            new_config.settings.json.schemas = new_config.settings.json.schemas or {}
            vim.list_extend(new_config.settings.json.schemas, require("schemastore").json.schemas())
            table.insert(new_config.settings.json.schemas, {
              fileMatch = { "*.ldtk" },
              url = "https://ldtk.io/files/JSON_SCHEMA.json",
            })
          end,
          settings = {
            json = {
              format = {
                enable = true,
              },
              validate = { enable = true },
            },
          },
        },
      },
    },
  },
}
