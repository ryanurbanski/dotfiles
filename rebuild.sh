#!/usr/bin/env bash
# Apply dotfiles changes: rebuild the home-manager generation from the flake.
# Run this after editing home.nix (or any config it pulls in).
# Works offline for config-only changes; new packages download from the Nix cache
# (reachable over IPv6 even with the VPN on).
set -euo pipefail

exec home-manager switch --flake "$HOME/.dotfiles#urbanskr" -b backup
