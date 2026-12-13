---@type vim.lsp.Config
return {
  before_init = function(_, config)
    ---@diagnostic disable-next-line: inject-field
    config.settings.json.schemas = config.settings.json.schemas or {}
    vim.list_extend(config.settings.json.schemas, require("schemastore").json.schemas())
  end,
  settings = {
    json = {
      format = { enable = true },
      validate = { enable = true },
    },
  },
}
