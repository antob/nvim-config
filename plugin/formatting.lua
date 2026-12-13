local conform = require("conform")

local prettier_fts = {
  "css",
  "graphql",
  "handlebars",
  "html",
  "javascript",
  "javascriptreact",
  "json",
  "jsonc",
  "less",
  "markdown",
  "markdown.mdx",
  "scss",
  "typescript",
  "typescriptreact",
  "vue",
  "yaml",
}

---@type table<string, string[]|fun(bufnr: integer): string[]>
local formatters_by_ft = {
  lua = { "stylua" },
  sh = { "shfmt" },
  nix = { "nixfmt" },
  ruby = { "rubocop" },
  eruby = { "erb_format" },
  sql = { "sqlfluff" },
  mysql = { "sqlfluff" },
  plsql = { "sqlfluff" },
  -- No formatter configured: use the LSP if one can format, otherwise trim whitespace.
  ["_"] = function(bufnr)
    if #vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/formatting" }) > 0 then
      return {}
    end
    return { "trim_whitespace", "trim_newlines" }
  end,
}
for _, ft in ipairs(prettier_fts) do
  formatters_by_ft[ft] = { "prettier" }
end
for _, ft in ipairs({ "markdown", "markdown.mdx" }) do
  ---@diagnostic disable-next-line: param-type-mismatch
  vim.list_extend(formatters_by_ft[ft], { "markdownlint-cli2", "markdown-toc" })
end

conform.setup({
  formatters_by_ft = formatters_by_ft,
  default_format_opts = { lsp_format = "fallback" },
  formatters = {
    injected = { options = { ignore_errors = true } },
    sqlfluff = { args = { "format", "--dialect=ansi", "-" } },
    ["markdown-toc"] = {
      condition = function(_, ctx)
        for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
          if line:find("<!%-%- toc %-%->") then
            return true
          end
        end
        return false
      end,
    },
    -- Only fix when markdownlint reported something.
    ["markdownlint-cli2"] = {
      condition = function(_, ctx)
        return #vim.tbl_filter(function(d)
          return d.source == "markdownlint"
        end, vim.diagnostic.get(ctx.buf)) > 0
      end,
    },
  },
  -- vim.g.autoformat / vim.b.autoformat, toggled with <leader>uf / <leader>uF.
  format_on_save = function(buf)
    local enabled = vim.b[buf].autoformat
    if enabled == nil then
      enabled = vim.g.autoformat ~= false
    end
    if enabled then
      return { timeout_ms = 3000 }
    end
  end,
})

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

local function format()
  conform.format({ async = true })
end

vim.keymap.set({ "n", "x" }, "=", format, { desc = "Format" })
vim.keymap.set({ "n", "x" }, "<leader>cf", format, { desc = "Format" })
vim.keymap.set({ "n", "x" }, "<leader>cF", function()
  conform.format({ formatters = { "injected" }, timeout_ms = 3000 })
end, { desc = "Format Injected Langs" })

Snacks.toggle({
  name = "Auto Format (Global)",
  get = function()
    return vim.g.autoformat ~= false
  end,
  set = function(state)
    vim.g.autoformat = state
    vim.b.autoformat = nil
  end,
}):map("<leader>uf")
Snacks.toggle({
  name = "Auto Format (Buffer)",
  get = function()
    local b = vim.b.autoformat
    if b == nil then
      return vim.g.autoformat ~= false
    end
    return b
  end,
  set = function(state)
    vim.b.autoformat = state
  end,
}):map("<leader>uF")
