local root = require("util.root")

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc })
end

local function pick(source, opts)
  return function()
    Snacks.picker[source](vim.tbl_extend("force", { cwd = root.get() }, opts or {}))
  end
end

-- stylua: ignore start

-- Pickers (LazyVim layout)
map("n", "<leader><space>", function() Snacks.picker.smart({ filter = { cwd = true } }) end, "Smart (cwd)")
map("n", "<leader>,", function() Snacks.picker.buffers() end, "Buffers")
map("n", "<leader>/", pick("grep"), "Grep (Root Dir)")
map("n", "<leader>:", function() Snacks.picker.command_history() end, "Command History")
map("n", "<leader>fb", function() Snacks.picker.buffers() end, "Buffers")
map("n", "<leader>fB", function() Snacks.picker.buffers({ hidden = true, nofile = true }) end, "Buffers (all)")
map("n", "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, "Find Config File")
map("n", "<leader>ff", pick("files"), "Find Files (Root Dir)")
map("n", "<leader>fF", function() Snacks.picker.files() end, "Find Files (cwd)")
map("n", "<leader>fg", function() Snacks.picker.git_files() end, "Find Files (git-files)")
map("n", "<leader>fr", function() Snacks.picker.recent() end, "Recent")
map("n", "<leader>fR", function() Snacks.picker.recent({ filter = { cwd = true } }) end, "Recent (cwd)")
map("n", "<leader>fp", function() Snacks.picker.projects() end, "Projects")
map("n", "<leader>gd", function() Snacks.picker.git_diff() end, "Git Diff (hunks)")
map("n", "<leader>gD", function() Snacks.picker.git_diff({ base = "origin", group = true }) end, "Git Diff (origin)")
map("n", "<leader>gs", function() Snacks.picker.git_status() end, "Git Status")
map("n", "<leader>gS", function() Snacks.picker.git_stash() end, "Git Stash")
map("n", "<leader>sb", function() Snacks.picker.lines() end, "Buffer Lines")
map("n", "<leader>sB", function() Snacks.picker.grep_buffers() end, "Grep Open Buffers")
map("n", "<leader>sg", pick("grep"), "Grep (Root Dir)")
map("n", "<leader>sG", function() Snacks.picker.grep() end, "Grep (cwd)")
map({ "n", "x" }, "<leader>sw", pick("grep_word"), "Visual selection or word (Root Dir)")
map({ "n", "x" }, "<leader>sW", function() Snacks.picker.grep_word() end, "Visual selection or word (cwd)")
map("n", '<leader>s"', function() Snacks.picker.registers() end, "Registers")
map("n", "<leader>s/", function() Snacks.picker.search_history() end, "Search History")
map("n", "<leader>sa", function() Snacks.picker.autocmds() end, "Autocmds")
map("n", "<leader>sc", function() Snacks.picker.command_history() end, "Command History")
map("n", "<leader>sC", function() Snacks.picker.commands() end, "Commands")
map("n", "<leader>sd", function() Snacks.picker.diagnostics() end, "Diagnostics")
map("n", "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, "Buffer Diagnostics")
map("n", "<leader>sh", function() Snacks.picker.help() end, "Help Pages")
map("n", "<leader>sH", function() Snacks.picker.highlights() end, "Highlights")
map("n", "<leader>si", function() Snacks.picker.icons() end, "Icons")
map("n", "<leader>sj", function() Snacks.picker.jumps() end, "Jumps")
map("n", "<leader>sk", function() Snacks.picker.keymaps() end, "Keymaps")
map("n", "<leader>sl", function() Snacks.picker.loclist() end, "Location List")
map("n", "<leader>sM", function() Snacks.picker.man() end, "Man Pages")
map("n", "<leader>sm", function() Snacks.picker.marks() end, "Marks")
map("n", "<leader>sR", function() Snacks.picker.resume() end, "Resume")
map("n", "<leader>sq", function() Snacks.picker.qflist() end, "Quickfix List")
map("n", "<leader>st", pick("grep", { search = [[\b(TODO|FIX|FIXME|HACK|WARN|PERF|NOTE|TEST)\b]] }), "Todo")
map("n", "<leader>sT", pick("grep", { search = [[\b(TODO|FIX|FIXME)\b]] }), "Todo/Fix/Fixme")
map("n", "<leader>su", function() vim.cmd.packadd("nvim.undotree"); vim.cmd("Undotree") end, "Undotree")
map("n", "<leader>uC", function() Snacks.picker.colorschemes() end, "Colorschemes")

-- LSP pickers (native gr* keys, snacks UI)
map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Goto Definition")
map("n", "grr", function() Snacks.picker.lsp_references() end, "References")
map("n", "gri", function() Snacks.picker.lsp_implementations() end, "Goto Implementation")
map("n", "grt", function() Snacks.picker.lsp_type_definitions() end, "Goto Type Definition")
map("n", "gai", function() Snacks.picker.lsp_incoming_calls() end, "Calls Incoming")
map("n", "gao", function() Snacks.picker.lsp_outgoing_calls() end, "Calls Outgoing")
map("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, "LSP Symbols")
map("n", "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, "LSP Workspace Symbols")
map("n", "<leader>cl", function() Snacks.picker.lsp_config() end, "Lsp Info")
map("n", "<leader>cR", function() Snacks.rename.rename_file() end, "Rename File")

-- Explorer
map("n", "<leader>fe", function() Snacks.explorer({ cwd = root.get() }) end, "Explorer (Root Dir)")
map("n", "<leader>fE", function() Snacks.explorer() end, "Explorer (cwd)")
vim.keymap.set("n", "<leader>e", "<leader>fe", { desc = "Explorer (Root Dir)", remap = true })
vim.keymap.set("n", "<leader>E", "<leader>fE", { desc = "Explorer (cwd)", remap = true })

-- Git
map("n", "<leader>gg", function() Snacks.lazygit({ cwd = root.git() }) end, "Lazygit (Root Dir)")
map("n", "<leader>gG", function() Snacks.lazygit() end, "Lazygit (cwd)")
map("n", "<leader>gL", function() Snacks.picker.git_log() end, "Git Log (cwd)")
map("n", "<leader>gb", function() Snacks.picker.git_log_line() end, "Git Blame Line")
map("n", "<leader>gf", function() Snacks.picker.git_log_file() end, "Git Current File History")
map("n", "<leader>gl", function() Snacks.picker.git_log({ cwd = root.git() }) end, "Git Log")
map({ "n", "x" }, "<leader>gB", function() Snacks.gitbrowse() end, "Git Browse (open)")
map({ "n", "x" }, "<leader>gY", function()
  Snacks.gitbrowse({ open = function(url) vim.fn.setreg("+", url) end, notify = false })
end, "Git Browse (copy)")

-- Terminal
map("n", "<leader>fT", function() Snacks.terminal() end, "Terminal (cwd)")
map("n", "<leader>ft", function() Snacks.terminal(nil, { cwd = root.get() }) end, "Terminal (Root Dir)")
map({ "n", "t" }, "<c-/>", function() Snacks.terminal.focus(nil, { cwd = root.get() }) end, "Terminal (Root Dir)")
map({ "n", "t" }, "<c-_>", function() Snacks.terminal.focus(nil, { cwd = root.get() }) end, "Terminal (Root Dir)")

-- Buffers
map("n", "<leader>bd", function() Snacks.bufdelete() end, "Delete Buffer")
map("n", "<leader>bo", function() Snacks.bufdelete.other() end, "Delete Other Buffers")
map("n", "<leader>bi", function() Snacks.bufdelete.invisible() end, "Delete Invisible Buffers")

-- Toggles
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle.option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = "Conceal Level" }):map("<leader>uc")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ub")
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.zoom():map("<leader>wm"):map("<leader>uZ")
Snacks.toggle({
  name = "Copilot",
  get = function() return vim.lsp.inline_completion.is_enabled() end,
  set = function(state)
    vim.lsp.inline_completion.enable(state)
    vim.cmd.redrawstatus()
  end,
}):map("<leader>ua")

-- stylua: ignore end

-- Open the smart (cwd) picker when nvim starts with no file and no stdin.
vim.api.nvim_create_autocmd("StdinReadPre", {
  once = true,
  callback = function()
    vim.g.read_from_stdin = true
  end,
})

-- Open the smart picker if the start buffer is still empty.
vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("user_snacks_start", { clear = true }),
  nested = true,
  callback = function()
    if vim.fn.argc() > 0 or vim.g.read_from_stdin then
      return
    end
    local buf = vim.api.nvim_get_current_buf()
    if
      vim.api.nvim_buf_get_name(buf) ~= ""
      or vim.api.nvim_buf_line_count(buf) > 1
      or #vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] > 0
    then
      return
    end
    Snacks.picker.smart({ filter = { cwd = true } })
  end,
})
