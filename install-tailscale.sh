#!/usr/bin/env bash
# Install Tailscale, start its daemon and connect this machine.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then SUDO=""; else SUDO="sudo"; fi

if ! command -v curl >/dev/null; then
  echo "==> Installing curl"
  if command -v pacman >/dev/null; then
    $SUDO pacman -S --needed --noconfirm curl
  elif command -v apt-get >/dev/null; then
    $SUDO apt-get update
    $SUDO apt-get install -y curl ca-certificates
  elif command -v dnf >/dev/null; then
    $SUDO dnf install -y curl ca-certificates
  else
    echo "Unsupported distro: install curl and rerun this script." >&2
    exit 1
  fi
fi

if command -v tailscale >/dev/null && command -v tailscaled >/dev/null; then
  echo "==> Tailscale is already installed"
else
  echo "==> Installing Tailscale"
  installer="$(mktemp)"
  trap 'rm -f "$installer"' EXIT
  curl --fail --silent --show-error --location \
    https://tailscale.com/install.sh --output "$installer"
  [[ -s $installer ]] || { echo "Tailscale installer download was empty." >&2; exit 1; }
  $SUDO sh "$installer"
  if ! command -v tailscale >/dev/null || ! command -v tailscaled >/dev/null; then
    echo "Tailscale installation did not provide the expected commands." >&2
    exit 1
  fi
fi

echo "==> Starting tailscaled"
if command -v systemctl >/dev/null; then
  $SUDO systemctl enable --now tailscaled
else
  echo "systemd is required to manage tailscaled on this machine." >&2
  exit 1
fi

if $SUDO tailscale status >/dev/null 2>&1; then
  echo "==> This machine is already connected"
else
  echo "==> Connecting this machine"
  if [[ -n ${TAILSCALE_AUTH_KEY:-} ]]; then
    $SUDO tailscale up --auth-key="$TAILSCALE_AUTH_KEY"
  else
    echo "Follow the login URL printed below."
    $SUDO tailscale up
  fi
fi

echo "Done."
