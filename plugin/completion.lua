-- blink.cmp comes from Nix with its Rust fuzzy library prebuilt.
require("blink.cmp").setup({
  fuzzy = { prebuilt_binaries = { download = false } },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    -- Above the cursor so multi-line inline (Copilot) suggestions stay visible below it.
    menu = { direction_priority = { "n", "s" }, draw = { treesitter = { "lsp" } } },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
      window = { min_width = 120, max_width = 120, max_height = 40 },
    },
  },
  signature = { enabled = true },
  sources = { default = { "lsp", "path", "snippets", "buffer" } },
  -- Native wildtrigger() handles the cmdline.
  cmdline = { enabled = false },
  keymap = {
    preset = "enter",
    ["<C-y>"] = { "select_and_accept" },
    -- Snippet jump, then accept the inline (Copilot) suggestion, then a normal <Tab>.
    ["<Tab>"] = {
      "snippet_forward",
      function()
        return vim.lsp.inline_completion.get()
      end,
      "fallback",
    },
  },
})
