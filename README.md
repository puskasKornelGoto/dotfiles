# dotfiles
this is a nice setup.

## Install

```sh
./install.sh
```

Symlinks the files from this repo into place (existing files that are not symlinks are left alone).

## Contents

### Rex: `rex/`

Rex for Mac keeps its app settings in macOS preferences (`com.superlogical.rex`), not in a file,
so they are tracked as an exported plist.

- `rex/settings.plist`: the app settings (theme, font, transparency, panes, sidebar, tabs, ...)
- `rex/export.sh`: refresh `settings.plist` from the current Rex settings (drops window frames,
  session IDs and other internal state); run it after changing something in Rex Settings
- `rex/import.sh`: merge `settings.plist` into the Rex settings on a machine; quit Rex first
  (or restart it afterwards)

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
