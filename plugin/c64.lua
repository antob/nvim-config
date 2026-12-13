-- Set up on the first kickass buffer, like LazyVim's `ft = "kickass"`: setup starts
-- kickass_ls, which only exists inside the C64 devshells.
local function setup()
  local ls_config = vim.env.KICKASS_LS_CONFIG_DIR
  require("c64").setup({
    kickass_jar_path = vim.env.KICKASS_JAR or "",
    kickass_cmd = vim.fn.executable("kickass") == 1 and { "kickass" } or nil,
    monitor_autorun = true,
    lsp = {
      settings = {
        kickass_ls = {
          magicNumberDetection = { enabled = false, c64Addresses = false },
          memoryLayoutAnalysis = { showIOAccess = false },
        },
      },
    },
    c64memory_path = ls_config and (ls_config .. "/c64memory.json") or nil,
    highlight = {
      ["@lsp.type.number.kickass"] = { link = "Number" },
      ["@lsp.type.operator.kickass"] = { link = "Type" },
    },
  })
end

-- Set up KickAssembler highlights and LSP on the first kickass buffer.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_c64", { clear = true }),
  pattern = "kickass",
  once = true,
  callback = function(ev)
    setup()
    -- c64.nvim starts its LSP and keymaps from its own FileType autocmds, which missed
    -- this buffer.
    vim.api.nvim_exec_autocmds("FileType", { buffer = ev.buf, modeline = false })
  end,
})
