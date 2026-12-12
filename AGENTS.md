# AGENTS.md

Personal Neovim 0.13 (nightly) config using `vim.pack`. See `README.md` for the layout, keys and plugin workflow.

## Rules

- Do not stage, commit, or push unless asked. When asked to commit, use the `commit` skill (Conventional Commits with a scope, for example `feat(snacks): ...`). Commit `nvim-pack-lock.json` changes separately as `chore`, unless the user says to include them.
- Do not run `vim.pack.update()` or add or remove plugins unasked. Plugin changes alter `nvim-pack-lock.json` and need review.
- `nvim --headless` is fine for checking that config loads or that a highlight, option or API resolves. Starting nvim installs missing plugins, so check `git status` for `nvim-pack-lock.json` afterwards.
- `nix run nixpkgs#stylua -- <files>` is allowed for formatting.
- Do not add Mason or any plugin that downloads binaries. Language servers, formatters, linters, `blink.cmp` and `nvim-treesitter` come from Nix (`nixos-config`, `modules/editors/neovim.nix`). C64 tools (`kickass`, `kickass_ls`, `x64`) come from the project dev shell. Do not edit files outside this repo.
- Say what was and was not verified. The user reloads Neovim and reports back, often with screenshots (`/tmp/pi-clipboard-*.png`). Make one small change per round.
- `../nvim-config-lazyvim-bak` is the previous LazyVim based config. It is the reference when porting features. Keep keymaps close to LazyVim's layout.

## Where things go

- `init.lua`: leader keys, `vim.loader.enable()`, the `vim.pack.add` plugin list and early setup only.
- `plugin/<topic>.lua`: setup, keymaps and autocmds for one topic. Loaded automatically, so no `require` is needed. Adding a plugin means one entry in `init.lua` plus one file here. Plugin keymaps live next to the plugin setup. Core keymaps are in `plugin/keymaps.lua`.
- `lua/config/`: modules `require`d from `init.lua` (options, colorscheme, `hl_overrides`, snacks, statusline). Highlight tweaks go in `hl_overrides.lua`.
- `lua/util/`: shared helpers (`root.lua`, `just.lua`).
- `after/lsp/<server>.lua`: overrides for a server. Use `after/`, not `lsp/`, because nvim-lspconfig's configs would win otherwise. Enable servers in `plugin/lsp.lua`.
- `after/ftplugin/`: per filetype settings. `syntax/kickass.vim`: the user's own KickAssembler syntax colors.

## Conventions

- Lua is formatted with stylua (2 spaces, 120 columns). Run it on every Lua file you touch. Tables of one line keymaps are wrapped in `-- stylua: ignore start` / `-- stylua: ignore end`, so keep the end marker when adding to them.
- Markdown is checked with markdownlint-cli2 (`MD013` is off).
- Every mapping has a `desc`.
- Use the built in APIs (`vim.pack`, `vim.lsp.config`, `vim.lsp.enable`, `vim.lsp.inline_completion`) rather than plugin managers or lspconfig's `setup()`.
- Autocmd groups are named `user_*` with `clear = true`. Add a one line comment above an autocmd.
- Comments only for non obvious reasons or workarounds.
- Update `README.md` when keys, layout or requirements change.

## Gotchas

- `require("vim._core.ui2")` in `init.lua` is the experimental message and cmdline UI. The `MsgArea` highlight and the cmdline come from it.
- Copilot uses `copilot-language-server` through native inline completion (`plugin/copilot.lua`), not a Lua plugin. Sign in with `:LspCopilotSignIn`.
- `*.asm` is KickAssembler (C64) through the user's fork `antob/c64.nvim`. `*.s` is 68000 assembly (`m68k`). Do not mix them up. `kickass_ls` reports a false positive for `true`/`false` in `.assert`. The user chose to leave it.
- Semantic token colors for KickAssembler are mapped from `@lsp.type` groups to the colors of the old syntax file. Match colors against that file, not the plugin defaults.
- `<leader>ca` is the LSP code action and `<leader>cA` is source actions only. Nix warnings from statix come from nvim-lint, not LSP, so they have no code actions.
