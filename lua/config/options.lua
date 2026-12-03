local opt = vim.opt

opt.autowrite = true
-- Empty over SSH so OSC 52 is used.
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
opt.conceallevel = 2
opt.confirm = true
opt.cursorline = true
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.shiftround = true
opt.fillchars = { fold = " ", diff = "╱", eob = " " }
opt.foldlevel = 99
opt.foldtext = ""
opt.formatoptions = "jcroqlnt"
-- Default adds -uu, which also searches ignored files.
opt.grepprg = "rg --vimgrep"
opt.grepformat = "%f:%l:%c:%m"
opt.ignorecase = true
opt.smartcase = true
opt.jumpoptions = "clean,view"
opt.laststatus = 3
opt.linebreak = true
opt.breakindent = true
opt.list = true
opt.listchars = { tab = "> ", trail = "-", nbsp = "+" }
opt.mouse = "a"
opt.number = true
opt.relativenumber = true
opt.pumheight = 10
opt.ruler = false
opt.scrolloff = 4
opt.sidescrolloff = 8
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
opt.shortmess:append({ W = true, I = true, c = true })
opt.showmode = false
opt.signcolumn = "yes"
opt.smartindent = true
opt.smoothscroll = true
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.timeoutlen = 300
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200
opt.virtualedit = "block"
opt.wildmode = "noselect:lastused,full"
opt.winborder = "rounded"
opt.winminwidth = 5
opt.wrap = false

vim.g.markdown_recommended_style = 0
vim.g.asmsyntax = "asm68k"
-- oil handles directory buffers instead of the builtin read-only `dir` browser.
vim.g.loaded_nvim_dir_plugin = 1

vim.filetype.add({
  extension = {
    asm = "kickass",
    s = "asm68k",
  },
})
-- ftplugin ]m / [[ maps clash with the treesitter textobject moves.
vim.g.no_ruby_maps = 1
vim.g.no_python_maps = 1
vim.g.no_rust_maps = 1

for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
  vim.g["loaded_" .. provider .. "_provider"] = 0
end
