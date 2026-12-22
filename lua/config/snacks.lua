-- Picker, explorer, lazygit, terminal, indent guides and on-demand helpers (toggle, bufdelete,
-- gitbrowse, rename). Notifier, input, words, bigfile etc. are replaced natively.
-- Indent guides: 'listchars' cannot draw through blank lines or highlight the scope.
-- Set up from init.lua so the Snacks global exists for every plugin/*.lua file.
vim.g.snacks_animate = false

require("snacks").setup({
  -- Oil keeps handling directory buffers (`nvim .`, `:e dir/`).
  explorer = { replace_netrw = false },
  indent = { enabled = true },
  picker = {
    enabled = true,
    ui_select = true,
    sources = { files = { hidden = true }, smart = { hidden = true } },
    actions = {
      -- Grep inside the selected files, or all files in the filtered list.
      grep_selected = function(picker)
        ---@diagnostic disable-next-line: undefined-field
        local opts = { hidden = picker.opts.hidden, ignored = picker.opts.ignored }
        if #picker:selected() == 0 and picker.input.filter:is_empty() then
          -- No filter: grep the whole cwd instead of passing every file to rg.
          picker:close()
          Snacks.picker.grep(vim.tbl_extend("force", opts, { cwd = picker:cwd() }))
          return
        end
        local items = picker:selected()
        if #items == 0 then
          items = picker:items()
        end
        if #items == 0 then
          return Snacks.notify.warn("No files to grep")
        end
        local files = vim.tbl_map(Snacks.picker.util.path, items)
        picker:close()
        Snacks.picker.grep(vim.tbl_extend("force", opts, {
          dirs = files,
          title = ("Grep (%d files)"):format(#files),
        }))
      end,
    },
    win = {
      input = { keys = { ["<a-g>"] = { "grep_selected", mode = { "n", "i" } } } },
      list = { keys = { ["<a-g>"] = "grep_selected" } },
    },
  },
  lazygit = {},
  terminal = {},
})
