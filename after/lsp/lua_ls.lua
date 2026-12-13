-- Same dir check by inode: the config is bind mounted from ~/Projects/nvim-config.
local function is_config_dir(path)
  local a, b = vim.uv.fs_stat(path), vim.uv.fs_stat(vim.fn.stdpath("config"))
  return a and b and a.ino == b.ino and a.dev == b.dev
end

---@type vim.lsp.Config
return {
  on_init = function(client)
    local folder = client.workspace_folders and client.workspace_folders[1]
    if not (folder and is_config_dir(folder.name)) then
      return
    end

    -- Replaces lazydev: Nvim runtime, luv types and every plugin on the runtimepath.
    local library = { vim.env.VIMRUNTIME, "${3rd}/luv/library" }
    for _, path in ipairs(vim.api.nvim_list_runtime_paths()) do
      if not is_config_dir(path) and vim.uv.fs_stat(path .. "/lua") then
        library[#library + 1] = path
      end
    end

    local current = client.config.settings.Lua or {}
    ---@cast current table
    client.config.settings.Lua = vim.tbl_deep_extend("force", current, {
      runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
      workspace = { library = library },
    })
  end,
  settings = {
    Lua = {
      workspace = {
        checkThirdParty = false,
        ignoreDir = { ".devenv", ".direnv" },
      },
      codeLens = { enable = true },
      diagnostics = { disable = { "assign-type-mismatch" }, globals = { "Snacks", "MiniIcons" } },
      completion = { callSnippet = "Replace" },
      doc = { privateName = { "^_" } },
      hint = {
        enable = true,
        setType = false,
        paramType = true,
        paramName = "Disable",
        semicolon = "Disable",
        arrayIndex = "Disable",
      },
    },
  },
}
