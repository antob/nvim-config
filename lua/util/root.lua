local M = {}

--- Project root: deepest LSP root containing the buffer, then `.git`/`lua` markers, then cwd.
---@param buf? integer
---@return string
function M.get(buf)
  buf = buf or 0
  local path = vim.api.nvim_buf_get_name(buf)
  local best ---@type string?
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    local root = client.root_dir
    if client.name ~= "copilot" and root and (path == "" or vim.fs.relpath(root, path)) then
      if not best or #root > #best then
        best = root
      end
    end
  end
  return best or vim.fs.root(buf, { ".git", "lua" }) or assert(vim.uv.cwd())
end

---@return string
function M.git()
  return vim.fs.root(0, ".git") or M.get()
end

return M
