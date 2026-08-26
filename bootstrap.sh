#!/usr/bin/env bash
# Fresh-machine setup (WSL2 Ubuntu or macOS).
# Prereq: this repo cloned to ~/.dotfiles  (git clone git@github.com:ryanurbanski/dotfiles.git ~/.dotfiles)
# NOTE (WSL2 + corporate VPN): turn the VPN OFF for this — it needs GitHub (IPv4).
set -euo pipefail

# 1. Install Determinate Nix if missing.
if ! command -v nix >/dev/null 2>&1; then
  echo ">> Installing Determinate Nix..."
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh 2>/dev/null || true
fi

# 2. Only needed if the repo lives on Windows drvfs (/mnt/c); harmless otherwise.
git config --global --add safe.directory '*' 2>/dev/null || true

# 3. First activation — bootstraps home-manager from the flake.
echo ">> Activating home-manager..."
nix run home-manager/master -- switch --flake "$HOME/.dotfiles#urbanskr" -b backup

echo ">> Done. Open a new shell (or run 'zsh') to pick up the environment."
