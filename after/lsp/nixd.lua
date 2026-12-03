local flake = ('(builtins.getFlake "%s/Projects/nixos-config")'):format(vim.env.HOME)
local host = vim.fn.hostname()

---@type vim.lsp.Config
return {
  settings = {
    nixd = {
      nixpkgs = { expr = ("import %s.inputs.nixpkgs { }"):format(flake) },
      formatting = { command = { "nixfmt" } },
      options = {
        nixos = {
          expr = ("%s.nixosConfigurations.%s.options"):format(flake, host),
        },
        home_manager = {
          expr = ("%s.nixosConfigurations.%s.options.home-manager.users.type.getSubOptions [ ]"):format(flake, host),
        },
      },
    },
  },
}
