vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("vim._core.ui2").enable({})

require("config.options")

local function gh(repo)
  return "https://github.com/" .. repo
end

-- peek.nvim builds with deno on install or update. Run the build by hand if it was installed before this hook.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "peek.nvim" and ev.data.kind ~= "delete" then
      vim.system({ "deno", "task", "--quiet", "build:fast" }, { cwd = ev.data.path }):wait()
    end
  end,
})

-- Plugins with a native build step (blink.cmp, nvim-treesitter + parsers) come from Nix.
vim.pack.add({
  { src = gh("catppuccin/nvim"), name = "catppuccin" },
  gh("neovim/nvim-lspconfig"),
  { src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
  gh("rafamadriz/friendly-snippets"),
  gh("folke/snacks.nvim"),
  gh("nvim-mini/mini.nvim"),
  gh("stevearc/oil.nvim"),
  gh("stevearc/conform.nvim"),
  gh("mfussenegger/nvim-lint"),
  gh("lewis6991/gitsigns.nvim"),
  gh("stevearc/quicker.nvim"),
  gh("OXY2DEV/markview.nvim"),
  gh("toppair/peek.nvim"),
  gh("b0o/SchemaStore.nvim"),
  gh("Saecki/crates.nvim"),
  gh("antob/c64.nvim"),
})

require("config.colorscheme")
require("config.snacks")
require("config.statusline")
