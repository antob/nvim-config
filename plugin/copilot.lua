-- Native inline completion with copilot-language-server (config from nvim-lspconfig,
-- sign in with :LspCopilotSignIn). Accepted with <Tab>, see plugin/completion.lua.
vim.lsp.config("copilot", {
  handlers = {
    didChangeStatus = function(err, res)
      if err then
        return
      end
      -- Shown in the statusline (lua/config/statusline.lua).
      vim.g.copilot_status = res.kind ~= "Normal" and "error" or res.busy and "pending" or "ok"
      vim.cmd.redrawstatus()
      if res.status == "Error" then
        vim.notify("Please use `:LspCopilotSignIn` to sign in to Copilot", vim.log.levels.ERROR)
      end
    end,
  },
})
vim.lsp.enable("copilot")
vim.lsp.inline_completion.enable()

vim.keymap.set({ "i", "n" }, "<M-]>", function()
  vim.lsp.inline_completion.select({ count = 1 })
end, { desc = "Next Copilot Suggestion" })
vim.keymap.set({ "i", "n" }, "<M-[>", function()
  vim.lsp.inline_completion.select({ count = -1 })
end, { desc = "Prev Copilot Suggestion" })
