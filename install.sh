#!/bin/sh
# Symlink files from this dotfiles repo into place.
# If a target already exists and is not a symlink, it is left alone and reported.
set -eu

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {
  src="$DOTFILES/$1"
  dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"
    echo "updated: $dst -> $src"
  elif [ -e "$dst" ]; then
    echo "SKIPPED: $dst already exists (not a symlink) - review it and move it manually"
  else
    ln -s "$src" "$dst"
    echo "created: $dst -> $src"
  fi
}

# Neovim (nvim-craft config, launcher: nvimc)
link config/nvim-craft "$HOME/.config/nvim-craft"
link bin/nvimc "$HOME/.local/bin/nvimc"
