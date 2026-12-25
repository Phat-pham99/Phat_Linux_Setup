#!/usr/bin/env bash
# Install micro, its plugins and this repo's micro config (pacman, apt or dnf).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO/home/.config/micro"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/micro"

if [[ $EUID -eq 0 ]]; then SUDO=""; else SUDO="sudo"; fi

echo "==> Installing micro"
if command -v pacman >/dev/null; then
  $SUDO pacman -S --needed --noconfirm micro
elif command -v apt-get >/dev/null; then
  $SUDO apt-get update
  # ca-certificates is needed for micro's plugin downloads on minimal installs.
  $SUDO apt-get install -y micro ca-certificates
elif command -v dnf >/dev/null; then
  $SUDO dnf install -y micro
else
  echo "Unsupported distro: need pacman, apt-get or dnf." >&2
  exit 1
fi

echo "==> Micro config"
stamp="$(date +%Y%m%d%H%M%S)"
while IFS= read -r -d '' src; do
  rel="${src#"$SRC"/}"
  dst="$DEST/$rel"
  mkdir -p "$(dirname "$dst")"
  if [[ -f $dst && "$(<"$dst")" != "$(<"$src")" ]]; then
    cp "$dst" "$dst.bak.$stamp"
    echo "  backed up $dst to $dst.bak.$stamp"
  fi
  cp "$src" "$dst"
done < <(find "$SRC" -type f -print0)

echo "==> Micro plugins"
while read -r plugin; do
  [[ -z $plugin ]] && continue
  if [[ -d $DEST/plug/$plugin ]]; then
    echo "  $plugin already installed"
  else
    micro -plugin install "$plugin"
    # micro exits 0 even when the install fails.
    if [[ ! -d $DEST/plug/$plugin ]]; then
      echo "  failed to install plugin: $plugin" >&2
      exit 1
    fi
  fi
done < "$REPO/packages/micro-plugins.txt"

echo "Done."
