local severity = vim.diagnostic.severity

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
  severity_sort = true,
  signs = {
    text = {
      [severity.ERROR] = "\u{f057} ",
      [severity.WARN] = "\u{f071} ",
      [severity.HINT] = "\u{f0eb} ",
      [severity.INFO] = "\u{f05a} ",
    },
  },
  jump = {
    on_jump = function(diagnostic, bufnr)
      if diagnostic then
        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
      end
    end,
  },
})
