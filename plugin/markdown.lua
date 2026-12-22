local presets = require("markview.presets")

-- Marker colors and signs, but keep the `#` characters (style "simple" instead of "icon").
local headings = vim.deepcopy(presets.headings.marker)
for level = 1, 6 do
  headings["heading_" .. level].style = "simple"
end

require("markview").setup({
  markdown = {
    headings = headings,
    horizontal_rules = presets.horizontal_rules.thin,
  },
})

Snacks.toggle({
  name = "Markview",
  get = function()
    return require("markview.state").enabled()
  end,
  set = function(on)
    -- The Enable/Disable commands do not update this flag, so `get` would otherwise stay true.
    require("markview.state").enable(on)
    vim.cmd(on and "Markview Enable" or "Markview Disable")
  end,
}):map("<leader>um")
