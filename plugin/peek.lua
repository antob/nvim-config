-- peek appends the URL as its own argument, but Chromium needs --app=URL.
-- Chromium on Wayland ignores --class and names app windows after the host, so use
-- peek.localhost to get a class of its own: chrome-peek.localhost__-Default.
-- setsid keeps closing the preview from killing a Chromium it started.
local open_app = 'exec setsid -f chromium --app="http://peek.localhost:${0#http://localhost:}" >/dev/null 2>&1'

local opts = {
  app = { "sh", "-c", open_app },
  theme = "light",
  -- Each preview stays on its own buffer.
  auto_load = false,
}

-- peek has no option for custom CSS. Appended on startup because plugin updates reset the file.
local css = vim.pack.get({ "peek.nvim" }, { info = false })[1].path .. "/public/style.css"
local rule = ".markdown-body { max-width: none; }"
if not vim.list_contains(vim.fn.readfile(css), rule) then
  vim.fn.writefile({ rule }, css, "a")
end

local previews = {}

-- peek supports one preview per loaded copy of its modules, so load a copy per buffer.
local function load_peek(buf)
  for name in pairs(package.loaded) do
    if name == "peek" or name:match("^peek%.") then
      package.loaded[name] = nil
    end
  end

  -- peek keeps a reference to this function. The suffix stops copies from clearing each other's autocmds.
  local create_augroup = vim.api.nvim_create_augroup
  vim.api.nvim_create_augroup = function(name, o)
    return create_augroup(name .. buf, o)
  end
  local ok, peek = pcall(require, "peek")
  vim.api.nvim_create_augroup = create_augroup
  assert(ok, peek)

  peek.setup(opts)
  return peek
end

vim.keymap.set("n", "<leader>mo", function()
  local buf = vim.api.nvim_get_current_buf()
  previews[buf] = previews[buf] or load_peek(buf)
  previews[buf].open()
end, { desc = "Markdown preview open" })
