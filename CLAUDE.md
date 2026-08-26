# dotfiles — Claude Context

Personal, portable dev environment (Nix + home-manager). WSL2 (Ubuntu) now, macOS later.
This file is auto-loaded when a Claude Code session is rooted here so the context carries over.

## What this is
- **Repo:** private `ryanurbanski/dotfiles` (personal GitHub). Lives **natively** at `~/.dotfiles`
  in WSL2 (real dir, mac-like) — NOT on the Windows drive. GitHub is the source of truth/backup.
- **Stack:** Nix (Determinate) + home-manager → zsh + **Starship** prompt, core CLI tools
  (neovim 0.12, tmux, ripgrep, fd, fzf, jq, lazygit, gh, claude-code). tmux + WezTerm configs done
  (live-symlinked); LazyVim config still TODO.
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
  home/.config/tmux/tmux.conf      (done — live-symlinked via mkOutOfStoreSymlink)
  home/.config/wezterm/wezterm.lua (done — canonical, cross-platform; branches on wezterm.target_triple)
  home/.config/nvim/ (LazyVim starter + lua/plugins/tmux-navigator.lua; lazy-lock.json is committed)
  home/oh-my-posh/  (old Powerlevel10k theme, kept for Windows PowerShell; not WSL-linked)
  windows/autohotkey/Vim.ahk  windows/wslconfig.txt  windows/wezterm/wezterm-stub.lua
```

## WezTerm on WSL2 (important)
WezTerm is a **Windows** app here, so it reads config from the Windows home dir, not WSL.
`windows/wezterm/wezterm-stub.lua` → `%USERPROFILE%\.wezterm.lua` discovers the distro via
`wezterm.default_wsl_domains()` and `dofile`s the repo config over `\\wsl.localhost`, keeping
one source of truth. Consequences: the font must be installed **on Windows** (Hack Nerd Font),
and hot-reload may not fire across the share — use Ctrl+Shift+R. The `~/.config/wezterm`
symlink in `home.nix` is unused on WSL; it's what macOS will read.

**Nix-profile binaries need a login shell.** WSL execs `default_prog` through a *non-login*
`bash -c`, so `/etc/profile.d/nix.sh` hasn't run and nothing in `~/.nix-profile/bin` is on
PATH — a bare `zsh` dies with exit 127. Hence `default_prog = { "bash", "-lc", "exec zsh -l" }`.
Same trap applies to anything else launching nix binaries non-interactively (tmux
`default-command`, nvim jobs, cron, Windows shortcuts): go through a login shell or use an
absolute `~/.nix-profile/bin/` path. Verify with `env -i HOME=$HOME bash -lc 'command -v <bin>'`
(keep HOME — clearing it breaks profile sourcing and gives a false negative).

## LazyVim notes
- Stock LazyVim starter — no options/keymaps/autocmds customized yet, so
  `lua/config/*.lua` are still the untouched defaults and `lua/plugins/example.lua` is
  entirely commented out. Only addition is `lua/plugins/tmux-navigator.lua`.
- **Treesitter needs the `tree-sitter` CLI**, not just a C compiler: LazyVim 16 ships
  nvim-treesitter's `main` branch, which compiles parsers via the CLI. Mason can't install
  it here (its installer wants npm or cargo, neither present), so `tree-sitter` comes from
  nix in `home.nix`, along with `gcc`/`gnumake`/`unzip`/`stylua`.
- **No node/npm installed**, deliberately — a global nix nodejs would fight the per-project
  versions work Angular repos pin. Mason can't install npm-based LSP servers (ts_ls, angularls,
  eslint) until node exists; decide per-project (fnm/nvm) rather than globally.
- Headless `nvim --headless +"Lazy! sync"` aborts async Mason/treesitter work on exit. To
  install parsers non-interactively use
  `nvim --headless -c "lua require('nvim-treesitter').install({'lua'}):wait(400000)" -c qa`.

## TODO (rough order)
1. `AGENTS.md`; `~/dev` + `~/OneDrive` convenience symlinks  (Claude Code CLI itself: installed ✓)
2. Starship prompt styling pass (format is the reference's, untuned — see TODO in `home.nix`)
3. LazyVim customization: options/keymaps + language extras once node is sorted
- Shell: zsh is reached by WezTerm launching a login bash that `exec`s `zsh -l` (DONE, no `chsh`;
  login shell is still `/bin/bash` by design).
- WezTerm 20240203-110809 installed on Windows via winget; Hack Nerd Font installed per-user from
  the ryanoasis GitHub release (winget has no Hack package). Config parse, WSL-domain discovery,
  `dofile` over the share, and font/glyph resolution all verified. Only the rendered window is
  unverified (needs an interactive desktop).

## Conventions
- Keep `home.nix` cross-platform; macOS specifics go in a future `darwinConfigurations` block in `flake.nix`.
- Prefer home-manager's native `programs.*` modules over hand-written shell hooks.
- App configs use the **kunchenguid pattern**: real files under `home/.config/<app>/`, linked live via
  `home.file.".config/<app>".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/<app>"`.
  Editing those files is live (no rebuild). The `dotfiles` path var is defined in `home.nix`'s `let` block.
- Commit messages: concise, imperative. Push only when the VPN is off.
- A redundant OneDrive copy may still exist at `…/ryan/dotfiles.old*` — ignore it; this repo is authoritative.
