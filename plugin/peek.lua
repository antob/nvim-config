-- peek appends the URL as its own argument, but Chromium needs --app=URL.
-- Chromium on Wayland ignores --class and names app windows after the host, so use
-- peek.localhost to get a class of its own: chrome-peek.localhost__-Default.
-- setsid keeps closing the preview from killing a Chromium it started.
local open_app = 'exec setsid -f chromium --app="http://peek.localhost:${0#http://localhost:}" >/dev/null 2>&1'

require("peek").setup({
  app = { "sh", "-c", open_app },
  theme = "light",
})

-- peek has no option for custom CSS. Appended on startup because plugin updates reset the file.
local css = vim.pack.get({ "peek.nvim" }, { info = false })[1].path .. "/public/style.css"
local rule = ".markdown-body { max-width: none; }"
if not vim.list_contains(vim.fn.readfile(css), rule) then
  vim.fn.writefile({ rule }, css, "a")
end

vim.keymap.set("n", "<leader>mo", require("peek").open, { desc = "Markdown preview open" })
