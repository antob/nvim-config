---@type vim.lsp.Config
return {
  init_options = {
    format = {
      case = {
        instruction = "lower",
        directive = "upper",
        control = "upper",
        sectionType = "upper",
        register = "lower",
        hex = "lower",
      },
      finalNewLine = true,
    },
  },
}
