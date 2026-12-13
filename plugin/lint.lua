local lint = require("lint")

lint.linters_by_ft = {
  markdown = { "markdownlint-cli2" },
  nix = { "statix" },
  sql = { "sqlfluff" },
  mysql = { "sqlfluff" },
  plsql = { "sqlfluff" },
}

---@diagnostic disable-next-line: inject-field
lint.linters["markdownlint-cli2"].prepend_args = {
  "--config",
  vim.fn.stdpath("config") .. "/.markdownlint-cli2.yaml",
}

local timer = assert(vim.uv.new_timer())
-- Run the linters shortly after saving, reading or leaving insert mode.
vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
  callback = function()
    timer:start(
      100,
      0,
      vim.schedule_wrap(function()
        lint.try_lint()
      end)
    )
  end,
})
