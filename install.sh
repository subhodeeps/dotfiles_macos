#!/usr/bin/env bash
# Symlink configs from this repo into place. Existing non-symlink targets are backed up.
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {  # link <repo-path> <target>
  local src="$DOTFILES/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.bak.$(date +%Y%m%d%H%M%S)"
    echo "backed up $dst"
  fi
  ln -sfn "$src" "$dst"
  echo "linked $dst -> $src"
}

# Kitty
link kitty "$HOME/.config/kitty"

# Ghostty
link ghostty "$HOME/.config/ghostty"

# Claude Code: Cmd+V for images
link claude/keybindings.json "$HOME/.claude/keybindings.json"

# Oh My Zsh + custom plugins
[ -d "$HOME/.oh-my-zsh" ] || RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
ZC="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
[ -d "$ZC/zsh-autosuggestions" ]     || git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$ZC/zsh-autosuggestions"
[ -d "$ZC/zsh-syntax-highlighting" ] || git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZC/zsh-syntax-highlighting"

# Zsh + Starship
link zsh/.zshrc "$HOME/.zshrc"
link zsh/.zprofile "$HOME/.zprofile"
link starship/starship.toml "$HOME/.config/starship.toml"

# Fastfetch (Mac version kept)
link fastfetch "$HOME/.config/fastfetch"

# purrtex, from its own repository
PURRTEX="$HOME/Documents/purrtex"
[ -d "$PURRTEX" ] || git clone https://github.com/subhodeeps/purrtex "$PURRTEX"
cargo install --quiet --path "$PURRTEX" --root "$HOME/.local"

# mactop
link mactop/config.json "$HOME/.mactop/config.json"

# btop
link btop "$HOME/.config/btop"

# bookokrat: the folder, because the program replaces a link to the file
link bookokrat "$HOME/.config/bookokrat"

# micro: Option+J shows the line in the PDF
link micro/init.lua "$HOME/.config/micro/init.lua"
link micro/bindings.json "$HOME/.config/micro/bindings.json"

# Hide the "Last login: ..." line in new terminals
touch "$HOME/.hushlogin"
