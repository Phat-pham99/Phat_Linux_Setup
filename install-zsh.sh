#!/usr/bin/env bash
# Install zsh, oh-my-zsh, custom plugins and this repo's zsh config (pacman, apt or dnf).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSH_DIR="$HOME/.oh-my-zsh"
ZSH_CUSTOM_DIR="$ZSH_DIR/custom"

if [[ $EUID -eq 0 ]]; then SUDO=""; else SUDO="sudo"; fi

echo "==> Installing zsh and git"
if command -v pacman >/dev/null; then
  $SUDO pacman -S --needed --noconfirm zsh git
elif command -v apt-get >/dev/null; then
  $SUDO apt-get update
  $SUDO apt-get install -y zsh git
elif command -v dnf >/dev/null; then
  # chsh lives in util-linux-user on Fedora/RHEL.
  $SUDO dnf install -y zsh git util-linux-user
else
  echo "Unsupported distro: need pacman, apt-get or dnf." >&2
  exit 1
fi

echo "==> oh-my-zsh"
if [[ -d $ZSH_DIR ]]; then
  echo "  already installed at $ZSH_DIR"
else
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$ZSH_DIR"
fi

echo "==> oh-my-zsh custom plugins"
while read -r url; do
  [[ -z $url ]] && continue
  name="$(basename "$url" .git)"
  if [[ -d $ZSH_CUSTOM_DIR/plugins/$name ]]; then
    echo "  $name already installed"
  else
    git clone --depth=1 "$url" "$ZSH_CUSTOM_DIR/plugins/$name"
  fi
done < "$REPO/packages/oh-my-zsh-plugins.txt"

echo "==> Zsh config"
stamp="$(date +%Y%m%d%H%M%S)"
for f in .zshrc .zshenv; do
  if [[ -f $HOME/$f && "$(<"$HOME/$f")" != "$(<"$REPO/home/$f")" ]]; then
    cp "$HOME/$f" "$HOME/$f.bak.$stamp"
    echo "  backed up ~/$f to ~/$f.bak.$stamp"
  fi
  cp "$REPO/home/$f" "$HOME/$f"
done

echo "==> Default shell"
zsh_path="$(command -v zsh)"
user="$(id -un)"
if ! grep -qx "$zsh_path" /etc/shells; then
  echo "$zsh_path" | $SUDO tee -a /etc/shells >/dev/null
fi
if [[ "$(getent passwd "$user" | cut -d: -f7)" == "$zsh_path" ]]; then
  echo "  zsh is already the login shell"
else
  $SUDO chsh -s "$zsh_path" "$user"
  echo "  login shell set to $zsh_path (log out and back in to apply)"
fi

echo "Done."
