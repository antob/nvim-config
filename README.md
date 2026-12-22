# nvim-config

Personal config for Neovim 0.13 (nightly). It uses the built-in plugin manager, `vim.pack`,
and keeps a keymap layout close to LazyVim's.

## Requirements

- Neovim 0.13 nightly
- Provided by Nix, not by `vim.pack`:
  - `blink.cmp` and `nvim-treesitter` with its parsers and queries
  - Language servers, formatters and linters (there is no Mason)
  - Command line tools: `git`, `rg`, `fd`, `lazygit`, `deno` (markdown preview)
- From each project's own dev shell, when needed:
  - `rust-analyzer`
  - For C64 work: `kickass`, `kickass_ls` and `x64`
- Optional: `just`, for the `<leader>j` keys
- Optional: `chromium`, for the markdown preview (`<leader>mo`). Each buffer
  gets its own preview window. The window
  class is `chrome-peek.localhost__-Default`.

The Nix side is the `neovim` aspect in `nixos-config` (`modules/editors/neovim.nix`). It
installs everything above except the dev shell tools and `just`, and bind mounts this
repo at `~/.config/nvim`.

## Layout

| Path                  | Contents                                                        |
| --------------------- | --------------------------------------------------------------- |
| `init.lua`            | Leader keys, plugin list, early setup                           |
| `lua/config/`         | Options, colorscheme, snacks, statusline (loaded by `init.lua`) |
| `lua/util/`           | Helpers: project root, `just` runner                            |
| `plugin/`             | Plugin setup, keymaps and autocmds (loaded automatically)       |
| `after/lsp/`          | Language server overrides on top of nvim-lspconfig              |
| `after/ftplugin/`     | Settings per filetype                                           |
| `syntax/`             | KickAssembler syntax                                            |
| `nvim-pack-lock.json` | Pinned plugin versions                                          |

## Plugins

Missing plugins are installed on startup at the versions in `nvim-pack-lock.json`.

- **Update:** run `:lua vim.pack.update()`, review the changes, then `:write` to apply
  them. Commit the lock file afterwards.
- **Add:** add it to `vim.pack.add` in `init.lua` and create a file in `plugin/`.
- **Remove:** delete both, restart, then run `:lua vim.pack.del({ "name" })`.

## Keys

Leader is `<Space>`. Pause after pressing it to see the available keys, or search them all
with `<leader>sk`.

| Key                         | Action                                       |
| --------------------------- | -------------------------------------------- |
| `<leader><space>`           | Find files                                   |
| `<leader>/`                 | Search text                                  |
| `<leader>e` / `<leader>E`   | Explorer in the project root / cwd           |
| `<leader>o` / `<leader>O`   | Open oil in the cwd / project root           |
| `<leader>gg`                | Lazygit                                      |
| `<C-/>`                     | Terminal                                     |
| `=`                         | Format (replaces the `=` operator)           |
| `U`                         | Redo                                         |
| `<leader>qs`                | Restore the session for the cwd              |
| `<leader>jb` / `jd` / `jr`  | Run `just` `build` / `debug` / `run`         |
| `gd`, `grr`, `gri`, `grt`   | Definition, references, implementation, type |
| `grn`, `gra`                | Rename, code action                          |
| `<leader>uf` / `<leader>ua` | Toggle format on save / Copilot              |

## Assembly

- `*.asm` opens as KickAssembler (C64), using
  [c64.nvim](https://github.com/antob/c64.nvim). `KICKASS_LS_CONFIG_DIR` must point to the
  directory with the memory map.
- `*.s` opens as 68000 assembly, using `m68k-lsp-server`.
