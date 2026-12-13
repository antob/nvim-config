-- Parsers and queries come from Nix (nvim-treesitter.withPlugins), nothing is installed at runtime.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
  callback = function(ev)
    if vim.b[ev.buf].bigfile then
      return
    end
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or not pcall(vim.treesitter.start, ev.buf, lang) then
      return
    end
    -- LspAttach switches to LSP folds when the server supports them.
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    if vim.treesitter.query.get(lang, "indents") then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("nvim-treesitter-textobjects").setup({
  select = { lookahead = true },
  move = { set_jumps = true },
})

local select = require("nvim-treesitter-textobjects.select")
local move = require("nvim-treesitter-textobjects.move")

-- Letters follow LazyVim's mini.ai setup.
local objects = {
  f = { "@function.outer", "@function.inner", "function" },
  c = { "@class.outer", "@class.inner", "class" },
  o = {
    { "@block.outer", "@conditional.outer", "@loop.outer" },
    { "@block.inner", "@conditional.inner", "@loop.inner" },
    "block",
  },
  u = { "@call.outer", "@call.inner", "call" },
  a = { "@parameter.outer", "@parameter.inner", "parameter" },
}
for key, obj in pairs(objects) do
  vim.keymap.set({ "x", "o" }, "a" .. key, function()
    ---@diagnostic disable-next-line: param-type-mismatch
    select.select_textobject(obj[1], "textobjects")
  end, { desc = "Around " .. obj[3] })
  vim.keymap.set({ "x", "o" }, "i" .. key, function()
    ---@diagnostic disable-next-line: param-type-mismatch
    select.select_textobject(obj[2], "textobjects")
  end, { desc = "Inside " .. obj[3] })
end
-- Whole buffer, LazyVim's `g`, mapped to native `al`.
vim.keymap.set({ "x", "o" }, "ag", "al", { desc = "Whole buffer" })
vim.keymap.set({ "x", "o" }, "ig", "al", { desc = "Whole buffer" })

-- ]a/[a stay native (arglist), so no parameter moves.
local moves = {
  f = { "@function.outer", "function" },
  c = { "@class.outer", "class" },
}
for key, obj in pairs(moves) do
  local function set(lhs, fn, desc)
    vim.keymap.set({ "n", "x", "o" }, lhs, function()
      -- Keep native ]c/[c (next/previous change) in diff mode.
      if vim.wo.diff and (lhs == "]c" or lhs == "[c") then
        return vim.cmd.normal({ lhs, bang = true })
      end
      fn(obj[1], "textobjects")
    end, { desc = desc .. " " .. obj[2] })
  end
  set("]" .. key, move.goto_next_start, "Next")
  set("[" .. key, move.goto_previous_start, "Previous")
  set("]" .. key:upper(), move.goto_next_end, "End of next")
  set("[" .. key:upper(), move.goto_previous_end, "End of previous")
end
