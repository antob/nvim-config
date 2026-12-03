local quicker = require("quicker")

-- Editable quickfix (`:grep` + edit + `:w` replaces grug-far).
quicker.setup({
  keys = {
    {
      ">",
      function()
        quicker.expand({ before = 2, after = 2, add_to_existing = true })
      end,
      desc = "Expand quickfix context",
    },
    {
      "<",
      function()
        quicker.collapse()
      end,
      desc = "Collapse quickfix context",
    },
  },
})

vim.keymap.set("n", "<leader>xq", function()
  quicker.toggle()
end, { desc = "Quickfix List" })
vim.keymap.set("n", "<leader>xl", function()
  quicker.toggle({ loclist = true })
end, { desc = "Location List" })
