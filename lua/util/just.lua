local M = {}

--- Run a justfile recipe from the project root in a bottom terminal split.
---@param recipe string
function M.run(recipe)
  local root = vim.fs.root(0, { "justfile", "Justfile" })
  if not root then
    return vim.notify("No justfile found in project root", vim.log.levels.WARN)
  end
  local res = vim.system({ "just", "--summary" }, { cwd = root, text = true }):wait()
  if res.code ~= 0 then
    return vim.notify("just --summary failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
  end
  if not vim.tbl_contains(vim.split(vim.trim(res.stdout), "%s+"), recipe) then
    return vim.notify("Recipe '" .. recipe .. "' not found in justfile", vim.log.levels.WARN)
  end
  vim.cmd("botright 15new")
  vim.fn.jobstart({ "just", recipe }, { term = true, cwd = root })
  vim.cmd("startinsert")
end

return M
