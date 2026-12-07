#!/bin/sh
# Symlinkeket hoz létre a dotfiles repóból a helyükre.
# Ha a cél már létezik és nem symlink, nem írja felül, csak szól.
set -eu

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {
  src="$DOTFILES/$1"
  dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"
    echo "frissítve: $dst -> $src"
  elif [ -e "$dst" ]; then
    echo "KIHAGYVA: $dst már létezik (nem symlink) - nézd át, és helyezd át kézzel"
  else
    ln -s "$src" "$dst"
    echo "létrehozva: $dst -> $src"
  fi
}

# Neovim (nvim-craft config, indító: nvimc)
link config/nvim-craft "$HOME/.config/nvim-craft"
link bin/nvimc "$HOME/.local/bin/nvimc"
