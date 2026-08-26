# dotfiles — Claude Context

Personal, portable dev environment (Nix + home-manager). WSL2 (Ubuntu) now, macOS later.
This file is auto-loaded when a Claude Code session is rooted here so the context carries over.

## What this is
- **Repo:** private `ryanurbanski/dotfiles` (personal GitHub). Lives **natively** at `~/.dotfiles`
  in WSL2 (real dir, mac-like) — NOT on the Windows drive. GitHub is the source of truth/backup.
- **Stack:** Nix (Determinate) + home-manager → zsh + **Starship** prompt, core CLI tools
  (neovim 0.12, tmux, ripgrep, fd, fzf, jq, lazygit, gh, claude-code). WezTerm + LazyVim + tmux config still TODO.
  Flake sets `config.allowUnfree = true` (for claude-code).

## How to work in this repo
- **Apply config changes:** `./rebuild.sh`  (= `home-manager switch --flake ~/.dotfiles#urbanskr -b backup`).
  Works offline for config-only changes; new packages download from the Nix cache (IPv6, works with VPN on).
- **Fresh machine:** `./bootstrap.sh` (installs Nix, first switch). Re-run `gh auth login` per machine.
- **Git identity:** personal noreply in `~/.config/git/config` (home-manager-managed, read-only symlink).
  `gh` credential helper lives in `~/.gitconfig` (survives rebuilds). Push/pull works from WSL.

## Gotchas (WSL2 + corporate network)
- **Corporate VPN blocks WSL2 IPv4** → github.com (and LazyVim plugin fetches, `git push/pull`) time out
  with the VPN on; IPv6 (Nix cache) still works. **Turn the VPN OFF for dev-environment changes**, on for
  normal work. Mirrored networking (`.wslconfig`) is set but only restores IPv6.
- If a git repo ever lives on `/mnt/c`, set `git config --global --add safe.directory '*'` (also in home.nix).

## Layout
```
~/.dotfiles/
  flake.nix  home.nix  flake.lock  rebuild.sh  bootstrap.sh
  home/nvim/ (LazyVim — TODO)  home/tmux/ (TODO)  home/wezterm/ (TODO)
  home/oh-my-posh/  (old Powerlevel10k theme, kept for Windows PowerShell)
  windows/autohotkey/Vim.ahk  windows/wslconfig.txt
```

## TODO (rough order)
1. Default shell → zsh (plan: WezTerm launches `zsh -l`, avoids fiddly `chsh` with nix shells)
2. WezTerm install + config (`home/wezterm/wezterm.lua`)
3. LazyVim config (`home/nvim/`)
4. tmux config (`home/tmux/tmux.conf`) + vim-tmux-navigator
5. `AGENTS.md`; `~/dev` + `~/OneDrive` convenience symlinks  (Claude Code CLI itself: installed ✓)

## Conventions
- Keep `home.nix` cross-platform; macOS specifics go in a future `darwinConfigurations` block in `flake.nix`.
- Prefer home-manager's native `programs.*` modules over hand-written shell hooks.
- Commit messages: concise, imperative. Push only when the VPN is off.
- A redundant OneDrive copy may still exist at `…/ryan/dotfiles.old*` — ignore it; this repo is authoritative.
