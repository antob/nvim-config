-- Per-cwd sessions, replaces persistence.nvim.
local dir = vim.fn.stdpath("state") .. "/sessions"
local last = dir .. "/last"

local function file(cwd)
  return ("%s/%s.vim"):format(dir, vim.fs.slug(cwd or assert(vim.uv.cwd())))
end

local function load(path)
  if path and vim.uv.fs_stat(path) then
    vim.cmd.source(vim.fn.fnameescape(path))
  else
    vim.notify("No session found", vim.log.levels.WARN)
  end
end

-- Save the current cwd's session on exit, if file buffers are open.
vim.api.nvim_create_autocmd("VimLeavePre", {
  group = vim.api.nvim_create_augroup("user_sessions", { clear = true }),
  callback = function()
    if vim.g.session_disabled then
      return
    end
    local has_files = vim.iter(vim.api.nvim_list_bufs()):any(function(b)
      ---@diagnostic disable-next-line: param-type-mismatch
      return vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= ""
    end)
    if not has_files then
      return
    end
    vim.fn.mkdir(dir, "p")
    local path = file()
    vim.cmd("mksession! " .. vim.fn.fnameescape(path))
    vim.fn.writefile({ path }, last)
  end,
})

vim.keymap.set("n", "<leader>qs", function()
  load(file())
end, { desc = "Restore Session" })
vim.keymap.set("n", "<leader>ql", function()
  load(vim.uv.fs_stat(last) and vim.fn.readfile(last)[1])
end, { desc = "Restore Last Session" })
vim.keymap.set("n", "<leader>qd", function()
  vim.g.session_disabled = true
end, { desc = "Don't Save Current Session" })
vim.keymap.set("n", "<leader>qS", function()
  local files = vim.fn.glob(dir .. "/*.vim", false, true)
  vim.ui.select(files, {
    prompt = "Session",
    format_item = function(path)
      return vim.fn.fnamemodify(path, ":t:r")
    end,
  }, load)
end, { desc = "Select Session" })
