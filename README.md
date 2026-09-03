# dotfiles

Personal, portable development environment. **One repo, one command, and a fresh
machine ends up configured the same way** — WSL2 (Ubuntu) today, macOS later.

The whole environment is declared with **Nix + home-manager**, so setting up a new
machine is reproducible instead of a pile of manual steps.

## What's in the stack

| Layer | Tool |
|-------|------|
| Package manager | Nix (Determinate installer) + home-manager |
| Terminal | WezTerm (one Lua config, Windows + macOS) |
| Shell | zsh (autosuggestions + syntax highlighting) |
| Prompt | Starship (clean & minimal; old Powerlevel10k oh-my-posh theme kept for PowerShell) |
| Editor | LazyVim (Neovim distro) |
| Multiplexer | tmux + vim-tmux-navigator (Ctrl+h/j/k/l across panes & splits) |
| Windows extras | AutoHotkey vim bindings, VSCode keybindings |

## Repo layout

```
dotfiles/
  flake.nix          # wires up home-manager (Linux now; macOS/Darwin added later)
  home.nix           # packages + programs — the shared, cross-platform core
  home/
    .config/
      nvim/          # LazyVim config (live-edited via mkOutOfStoreSymlink) — TODO
      tmux/          # tmux.conf
      wezterm/       # wezterm.lua — canonical config for both Windows and macOS
      vscode/        # settings.json + keybindings.json — snapshot only, not
                      # yet Nix-managed (VS Code runs as a Windows app here)
    oh-my-posh/      # Powerlevel10k_classic.omp.json (Windows PowerShell only)
  windows/
    autohotkey/      # Vim.ahk  (CapsLock->Esc, CapsLock+hjkl nav, modifier remaps)
    wezterm/         # wezterm-stub.lua -> %USERPROFILE%\.wezterm.lua
    wslconfig.txt    # -> %USERPROFILE%\.wslconfig
  bootstrap.sh       # fresh machine: install Nix + first home-manager switch
  rebuild.sh         # daily: apply config changes (home-manager switch)
```

## Config map

Where a config actually lives, and how a change to it takes effect.

**Live-symlinked** (`mkOutOfStoreSymlink`) — edit the repo path directly, effective immediately:

| Config | Path | Notes |
|---|---|---|
| Starship | `home/.config/starship.toml` | Re-read every prompt — no reload needed. |
| Neovim (LazyVim) | `home/.config/nvim/` | Restart nvim; `:Lazy sync` if the plugin spec changed. |
| tmux | `home/.config/tmux/` | `tmux source-file ~/.config/tmux/tmux.conf` to reload. |
| WezTerm | `home/.config/wezterm/` | `Ctrl+Shift+R` — its watcher doesn't cross `\\wsl.localhost`. |
| Claude Code (global) | `home/.claude/settings.json` | → `~/.claude/settings.json`; applies to every session on the machine. |
| Scripts | `home/.local/bin/*` | `pc-dev`, `wsl-vpn-mtu`, `tmux-snap`, `dev-workspace`. |

**Nix-store-generated** — editing the real file is a no-op (overwritten on rebuild); edit the
`home.nix` block instead, then `./rebuild.sh`:

| Config | Real file | Edit instead |
|---|---|---|
| zsh | `~/.zshrc` | `programs.zsh` in `home.nix` |
| git | `~/.config/git/config` | `programs.git` in `home.nix` |

**Claude Code project settings** (this repo only, distinct from the global one above):

| File | Tracked? | Scope |
|---|---|---|
| `.claude/settings.json` | yes | Read-only-command allowlist for sessions rooted in `~/.dotfiles`. |
| `.claude/skills/dotfiles-edit/SKILL.md` | yes | The `/dotfiles-edit` skill. |
| `.claude/settings.local.json` | no | Personal permission grants accumulated from use; machine-specific. |

**Windows-side** — edited in the repo, but not symlinked; re-copy (or re-run) after editing:

| File | Deployed to |
|---|---|
| `windows/wezterm/wezterm-stub.lua` | `%USERPROFILE%\.wezterm.lua` |
| `windows/wslconfig.txt` | `%USERPROFILE%\.wslconfig` (then `wsl --shutdown`) |
| `windows/autohotkey/Vim.ahk` | run from `\\wsl.localhost\Ubuntu\home\<user>\.dotfiles\windows\autohotkey\Vim.ahk` |

Quick check for which bucket a file is in: `readlink -f <path>` — resolves into `~/.dotfiles/...`
means live-symlinked, `/nix/store/...` means Nix-store-generated.

## Claude Code skills

Project skills live in `.claude/skills/<name>/SKILL.md` and are auto-discovered by any Claude
Code session started in this repo. Invoke with `/<name>`. Keep this list current when adding one.

| Skill | Use it for |
|-------|-----------|
| `/dotfiles-edit` | Changing anything in this repo — which edits need `./rebuild.sh` vs none, per-app reload semantics, secret handling, and the verification bar |

Skills are discovered at session start, so a newly added one only appears in **new** sessions.

## Setting up a new machine

### A. Windows host prep (skip on macOS)
1. Install **WSL2 + Ubuntu**: `wsl --install -d Ubuntu`
2. Install **WezTerm** (https://wezterm.org), then copy `windows/wezterm/wezterm-stub.lua`
   to `%USERPROFILE%\.wezterm.lua`. The stub finds the WSL distro and loads the real
   config from the repo, so `home/.config/wezterm/wezterm.lua` stays the single source
   of truth. WezTerm then opens straight into WSL running `zsh -l`.
3. Install **AutoHotkey**, then run `windows/autohotkey/Vim.ahk` (add a shortcut to it
   in `shell:startup` to load it at login).
4. Install the **Hack Nerd Font** *on Windows* (https://nerdfonts.com) — WezTerm renders
   Windows-side, so a font installed only inside WSL won't be found.

### B. The Nix part (identical on WSL2 Ubuntu and macOS)
1. **Install Determinate Nix:**
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
   ```
2. **Clone this repo** to `~/.dotfiles` (native filesystem — same path on WSL2 and macOS):
   ```bash
   git clone https://github.com/ryanurbanski/dotfiles.git ~/.dotfiles
   ```
   > The repo lives natively in the Linux/macOS home dir (mac-like layout), **not**
   > on the Windows drive — this avoids the `/mnt/c` git/Nix friction. GitHub is the
   > backup/source of truth. Windows-side files (`windows/…`) are reached from
   > Windows via `\\wsl.localhost\Ubuntu\home\<user>\.dotfiles\windows\…` when needed.
3. **Apply the environment:**
   ```bash
   nix run home-manager/master -- switch --flake ~/.dotfiles#urbanskr -b backup
   ```
   `bootstrap.sh` wraps steps 1 and 3 for a one-shot setup; after that use
   `./rebuild.sh` for subsequent changes.

### C. Authenticate the tools
```bash
gh auth login          # GitHub (personal account)
claude auth login      # Claude Code CLI
ssh-keygen -t ed25519 -C "you@example.com"   # then add ~/.ssh/id_ed25519.pub to GitHub
```

## Daily use

Edit configs in this repo, then:
```bash
./rebuild.sh           # = home-manager switch --flake ~/.dotfiles#urbanskr -b backup
```
**Neovim/LazyVim config is the exception** — it's symlinked live via
`mkOutOfStoreSymlink`, so edits under `home/nvim/` take effect immediately with **no
rebuild**.

**Switching nvim colorschemes:** default is `nord-deep` (custom, `home/.config/nvim/colors/nord-deep.lua`,
built from Ryan's VS Code "Nord Deep" theme), with `tokyonight` kept installed alongside it.
Press `<leader>uC` for a live-preview picker of every installed colorscheme, or run
`:colorscheme tokyonight` / `:colorscheme nord-deep` directly — either way that only affects the
running session. To change the default that comes back after a restart, edit `opts.colorscheme`
in `home/.config/nvim/lua/plugins/colorscheme.lua`.

## macOS migration (when the time comes)

The `home.nix` packages and programs are **identical** on macOS. To add a Mac:
1. Install Determinate Nix (same command as above).
2. Add a `darwinConfigurations` block to `flake.nix` and a `nix-homebrew` input for
   GUI apps (casks).
3. `darwin-rebuild switch --flake ~/.dotfiles`.
4. Install WezTerm (dmg) — the same `wezterm.lua` works; its OS detection skips the
   WSL-specific bits.

## Status

Built incrementally — this tracks what actually works right now:

- [x] Repo created (private), personal git identity
- [x] Windows AutoHotkey vim bindings (`windows/autohotkey/Vim.ahk`)
- [x] `flake.nix` + `home.nix` (+ `flake.lock` pinned)
- [x] Determinate Nix + home-manager installed and switching cleanly in WSL2
- [x] WSL2 mirrored networking (restores IPv6 with VPN on; IPv4/GitHub still needs VPN off — see gotchas)
- [x] Repo migrated to native WSL filesystem (`~/.dotfiles`, mac-like)
- [x] Starship prompt (`programs.starship`)
- [x] `rebuild.sh` + `bootstrap.sh`
- [x] tmux base config (`home/.config/tmux/tmux.conf`, live-symlinked)
- [x] WezTerm installed on Windows + config (`home/.config/wezterm/wezterm.lua`) and Windows stub
- [x] Default shell → zsh via WezTerm launching a login bash that `exec`s `zsh -l` (no `chsh` needed)
- [x] Starship prompt format pinned explicitly (no toolchain modules; duration on the right)
- [x] LazyVim (`home/.config/nvim/`) — 33 plugins, 23 treesitter parsers building
- [x] vim-tmux-navigator wired on both sides (Ctrl+h/j/k/l across nvim splits + tmux panes),
      including Snacks.explorer (a floating window, needed its own fix) and tmux zoom-respect
- [x] VSCode-style nvim fold keybindings (`<leader>k` prefix) + comment/import fold support
- [x] Material Design icons for mini.icons (explorer, bufferline, statusline)
- [x] zsh vi-mode (`bindkey -v`) with a starship mode indicator and the bell disabled
- [x] node/npm (`nodejs_22`) — installed for npm-based LSP servers (ts_ls, angularls); Mason
      hasn't installed those servers yet
- [ ] LazyVim customization (options, keymaps, language extras)
- [ ] Claude Code + `AGENTS.md`

## Known gotchas (WSL2 + corporate network)

Two things bit us during setup — a fresh machine will hit them too:

1. **The corporate VPN blocks WSL2's IPv4 traffic.** With the VPN on, WSL2 can't
   reach IPv4-only hosts — notably **github.com** — even though Windows is fine.
   (DNS resolves; HTTPS just times out over IPv4. IPv6 CDNs like the Nix cache
   still work.) Mirrored networking (`%USERPROFILE%\.wslconfig` below) restores
   IPv6 with the VPN on, but does **not** fix IPv4/GitHub:
   ```ini
   [wsl2]
   networkingMode=mirrored
   dnsTunneling=true
   autoProxy=true
   ```
   **Working practice:** turn the **VPN off** for dev-environment changes — Nix
   switches, `git push/pull`, LazyVim plugin installs — then back on for normal
   work. None of the day-to-day editing needs the network. (Also a copy of the
   `.wslconfig` lives at `windows/wslconfig.txt`.)
2. **Git "dubious ownership" if a repo is on `/mnt/c`.** We originally kept this repo
   on the Windows drive and libgit2 refused to read the flake. Fixed by moving it to
   the **native** WSL filesystem (`~/.dotfiles`) — the recommended layout. If you ever
   put a git repo under `/mnt/c`, run `git config --global --add safe.directory '*'`
   (also baked into `home.nix`).

## Security notes

- Repo is **private**.
- `.gitignore` blocks keys, `.env`, and the surrounding OneDrive folder's
  `google_gemini_api/` and `CloudKey.ps1` (corporate credential tooling — never
  committed).
- No secrets live in shell configs; API keys come from the environment at runtime.
