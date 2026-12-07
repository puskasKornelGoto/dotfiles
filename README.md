# dotfiles
this is a nice setup.

## Telepítés

```sh
./install.sh
```

Symlinkeket hoz létre a repóból a helyükre (a meglévő, nem symlink fájlokat nem írja felül).

## Tartalom

### Neovim: `config/nvim-craft` → `~/.config/nvim-craft`

LazyVim nélküli config az nvim 0.12 beépített pluginkezelőjével (`vim.pack`) és natív LSP-vel.
Indítás: `nvimc` (`bin/nvimc` → `~/.local/bin/nvimc`), ami `NVIM_APPNAME=nvim-craft nvim`.

- `init.lua` → `lua/craft/{options,keymaps,autocmds,util,tabline,indent,kanso-vivid}.lua`
- `lua/craft/plugins/{ui,editor,lsp,treesitter,ai}.lua`: pluginok és beállításaik
- `after/lsp/*.lua`: nyelvszerverenkénti LSP beállítások
- `nvim-pack-lock.json`: rögzített pluginverziók (`<space>u` frissít)
- `bin/npm`: a mason ezt az npm-et használja (npm 11, Node v24), mert az npm 12
  letiltja a céges Artifactory csomagjait

Követelmények: Neovim 0.12+, git, ripgrep, fd, fzf, lazygit, Node (nvm v24.21.0 a `bin/npm` miatt),
Go, Rust, Python, .NET SDK a `~/.dotnet` alatt (C#-hoz), Nerd Font.
