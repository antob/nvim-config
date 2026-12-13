local ok, catppuccin = pcall(require, "catppuccin")
-- Missing only on the very first start, before vim.pack has installed it.
if not ok then
  return
end

catppuccin.setup({
  transparent_background = true,
  float = { transparent = true, solid = false },
  color_overrides = {
    all = {
      dark_purple = "#c7a0dc",
      sun = "#ffe9b6",
      vibrant_green = "#b6f4be",
    },
  },
  highlight_overrides = require("config.hl_overrides"),
  integrations = {
    blink_cmp = true,
    gitsigns = true,
    mini = { enabled = true },
    render_markdown = true,
    snacks = { enabled = true },
  },
})

vim.cmd.colorscheme("catppuccin")
