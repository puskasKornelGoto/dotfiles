# dotfiles
this is a nice setup.

## Install

```sh
./install.sh
```

Symlinks the files from this repo into place (existing files that are not symlinks are left alone).

## Contents

### Neovim: `config/nvim-craft` → `~/.config/nvim-craft`

A LazyVim-free config built on nvim 0.12's built-in plugin manager (`vim.pack`) and native LSP.
Start it with `nvimc` (`bin/nvimc` → `~/.local/bin/nvimc`), which runs `NVIM_APPNAME=nvim-craft nvim`.

- `init.lua` → `lua/craft/{options,keymaps,autocmds,util,tabline,indent,kanso-vivid}.lua`
- `lua/craft/plugins/{ui,editor,lsp,treesitter,ai}.lua`: plugins and their setup
- `after/lsp/*.lua`: per-server LSP settings
- `nvim-pack-lock.json`: pinned plugin versions (`<space>u` updates them)
- `bin/npm`: the npm that mason uses (npm 11 on Node v24), because npm 12 blocks
  packages served by the corporate Artifactory

Requirements: Neovim 0.12+, git, ripgrep, fd, fzf, lazygit, Node (nvm v24.21.0 for `bin/npm`),
Go, Rust, Python, a .NET SDK in `~/.dotnet` (for C#), a Nerd Font.
