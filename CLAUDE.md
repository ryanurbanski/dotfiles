# dotfiles — Claude Context

Personal, portable dev environment (Nix + home-manager). WSL2 (Ubuntu) now, macOS later.
This file is auto-loaded when a Claude Code session is rooted here so the context carries over.

## Working style (applies to every session in this repo)
- **Say WHERE to run a command** — the directory, and whether it is inside or outside tmux, WSL
  or Windows. This environment has many look-alike contexts and several commands are
  context-sensitive (`tmux-snap` needs to be inside tmux, `npm ci` needs `client/`).
- **Verify before asserting.** Check the actual file, process, or command output on this machine
  rather than reasoning from upstream defaults — several things here deliberately differ
  (starship is a live TOML not Nix `settings`; tmux prefix is Ctrl+Space; nvim honours
  `.editorconfig` so it writes CRLF in the work repos). If something cannot be verified, say so
  instead of guessing.
- **Don't re-derive or re-explain what is already in this file.**
- **Be concise.** Lead with the answer, then the reasoning. Tables for anything comparative.
- **Never commit or push without asking first — but ask in conversation, not via a prompt.**
  Commits are deliberately NOT gated by a permission rule; the asking is behavioural, which is
  what makes the rhythm work. The pattern to follow: finish a coherent chunk of work, summarise
  what would be committed, and offer. Do not interrupt mid-task to ask, and do not batch up
  unrelated changes silently. `git push` IS gated by a permission rule as a second line of
  defence, so a push always surfaces even if the conversational ask is missed.
- No `Co-Authored-By` trailer in commit messages.
- **Always `cd` into the repo before committing — never `git -C <path> commit`.** Permission
  rules match a command prefix, so `Bash(git commit *)` (an `ask` rule, so commits always
  prompt) does NOT match `git -C /path commit`. Using `git -C` for a commit silently bypasses
  that prompt. Read-only `git -C ... status/diff/log` is fine.
- When adding a skill under `.claude/skills/`, also add it to the skills table in README.md.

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
- **IPv4 issues resolved.** The earlier VPN-blocking problems were likely MTU-related (confirmed and fixed
  via `wsl-vpn-mtu.service`). IPv4 traffic to github.com and npm registries now works reliably with the VPN on.
  IPv6 (Nix cache) also works. No more need to toggle the VPN for dev work.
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
- Stock LazyVim starter with customizations: `lua/config/options.lua` has WSL2 clipboard
  integration (copy via `clip.exe`, paste via `powershell.exe Get-Clipboard`); `lua/config/autocmds.lua`
  adds autosave on `InsertLeave` and `FocusLost` (like VSCode, for live reload). Only other addition
  is `lua/plugins/tmux-navigator.lua`.
- **Treesitter needs the `tree-sitter` CLI**, not just a C compiler: LazyVim 16 ships
  nvim-treesitter's `main` branch, which compiles parsers via the CLI. Mason can't install
  it here (its installer wants npm or cargo, neither present), so `tree-sitter` comes from
  nix in `home.nix`, along with `gcc`/`gnumake`/`unzip`/`stylua`.
- **`nodejs_22` IS installed** (global, in `home.nix`) — the earlier "no node on purpose" call was
  reversed once the work repos landed: none of them pins a version (no `.nvmrc`, no `engines`) and
  all gate on Node >= 22, so per-project switching bought nothing. `fnm` is the escape hatch if a
  repo ever pins differently. Mason can now install ts_ls/angularls/eslint (not yet done).
- Headless `nvim --headless +"Lazy! sync"` aborts async Mason/treesitter work on exit. To
  install parsers non-interactively use
  `nvim --headless -c "lua require('nvim-treesitter').install({'lua'}):wait(400000)" -c qa`.

## Work repos in WSL (~/dev) — hard-won gotchas

Repos are cloned **natively** into `~/dev` (never built over `/mnt/c`: no inotify there, so
dev-server watch mode never fires, and the 9p penalty is real — 22 MB of `.git` took 2 min).
`/dev` at the filesystem root is the Linux device filesystem; `~/dev` is the `C:\dev` equivalent.

**"The VPN blocks things" — SUSPECTED to be the MTU bug, NOT the VPN. Needs confirmation.**
Historically: with the VPN on, `github.com` returned nothing and `npm ci` died after ~1300
`ECONNRESET`s from `*.blob.core.windows.net` (npm reports the useless "Exit handler never
called!"), while Azure DevOps feed *metadata* stayed reachable. `dotnet restore` failed the same
way with 100s timeouts. The workaround was: install with the VPN off, run with it on.

**Evidence it was really the MTU problem** (see the section above): with `eth2` clamped to 1350
and the VPN **on**, `github.com` returns 200, `raw.githubusercontent.com` fetches fine, and
`git push` succeeds — all of which failed the day before under the same VPN state. The mechanism
matches exactly: DNS and the TCP handshake fit under the limit, the TLS payload does not, so
connections stall or reset rather than being refused.

**Not yet proven.** A `git push` and a 5 KB fetch are not 806 MB of small tarballs. The honest
test is `npm ci` on another repo with the VPN on and the MTU service running. Until then keep
the VPN-off fallback in mind, but try VPN-on first — it will probably just work.
Also note the original gotcha predates `networkingMode=mirrored`, so part of it may simply be
stale rather than wrong.
- Quick reachability check: `curl -s -o /dev/null -w '%{http_code}' https://github.com`
  → `200` = public internet works. `000` = something is blocking it (MTU or VPN).
- Toggling the VPN takes a moment to propagate into WSL. Verify before concluding anything;
  internal DNS resolving (`getent hosts cdc1c-i-services.route53.lexis.com`) means it is on.

**VPN + MTU: the silent packet black-hole.** With the VPN on, the path to internal services
drops packets over **1380 bytes**, but WSL sets the VPN-routed interface (`eth2`) to **1400**.
Symptom: DNS resolves, TCP connects, then nothing — the app looks *hung*, not failed. The tell is
`ss -tnp` showing an ESTABLISHED connection with bytes stuck in Send-Q. Fix (temporary, resets on
WSL restart or VPN reconnect):
```bash
ip route get 10.148.140.117          # confirm which iface carries internal traffic (name can change)
sudo ip link set dev eth2 mtu 1350
```
Probe the ceiling with `ping -c1 -M do -s <payload> <host>` (payload+28 = packet size).
TODO: make permanent — prefer TCP MSS clamping (adapts per-route, survives interface renaming)
over a fixed MTU, plus a preflight check in `pc-dev` that warns instead of hanging.

**Private feed auth** (per `confluence.lexisnexis.dev/spaces/ds/pages/793687557`):
- `~/.npmrc`: PAT must be **base64-encoded** in `_password` (raw is rejected), and needs entries
  for **both** `pkgs.dev.azure.com` *and* legacy `tfs-glo-lexisadvance.pkgs.visualstudio.com` —
  lockfiles pin `resolved` URLs to the legacy host.
- `~/.nuget/NuGet/NuGet.Config`: source names with spaces must escape them as `_x0020_`, i.e.
  `<Lexis_x0020_Advance_x0020_Feed>`. An unescaped name is **silently ignored** and restore keeps
  returning 401 with no hint. Linux has no encrypted option (DPAPI is Windows-only), so
  `ClearTextPassword` + `chmod 600` it is.
- PAT needs **Packaging: Read**; the scope list is collapsed behind "Show all scopes" when
  creating one. Editing an existing PAT's scopes preserves the token value — no regenerate needed.
- Both files hold secrets, live in `$HOME` (never the repo), and are gitignored defensively.

**CloudKey / AWS**: Windows-only, writes `C:\Users\urbanskr\.aws\credentials`; WSL has no
`~/.aws`. Point at the Windows file rather than copying (temporary STS creds go stale):
`AWS_SHARED_CREDENTIALS_FILE=/mnt/c/Users/urbanskr/.aws/credentials` — set in `pc-dev`, not
`home.nix`, since it's WSL-specific. There is no `~/.aws/config`, so no default region is defined.

**PeopleCard specifics**: the *committed* `client/package-lock.json` is out of sync with
`package.json` (6 transitive packages missing) and `npm ci` refuses it — the lockfile that works
is the **uncommitted** one in the Windows working tree. A fresh clone on any machine hits this.
`npm test` uses the cmd.exe `set VAR=x&&` idiom which silently loses the variable on bash; use
`npm run test:cli`. Client is started with `npm run start` (the team script).

**Workspace**: `pc-dev` opens the 4-pane tmux layout (nvim / client / api / claude). Server
commands are pre-typed, not executed.
Maybe later: a shorter `home.shellAliases` entry for `pc-dev`, and a generalised version for the
other repos (ConvoSearch / CompanyProfile / Search.Gns). Deferred — Ryan is still learning tmux
and wants to drive it manually first.

## Appshell cycle in WSL — PROVEN end to end (2026-08-27)

All four processes run natively in WSL: PeopleCard client `:3000`, PeopleCard API `:44306`,
config server `:5500` (served from `/mnt/c/dev/Maximus.Nexis`), Maximus shell `:44308`
(from `~/dev/Radix.Maximus`). Verified the shell reads the WSL-served config and resolves all
five peopleCard remotes to `localhost:3000` — `/Diagnostics/Settings` returns 5 occurrences.

**Document root for `:5500` is the Maximus.Nexis REPO ROOT**, not `configuration/`. The active
env var in `Radix.Maximus/src/Maximus.WebApplication/Properties/launchSettings.json` is
`REMOTE_CONFIGURATION_LOCATION=http://127.0.0.1:5500/configuration/latest/`, which already
contains `/configuration/`. The committed Radix docs give three different, mutually inconsistent
roots and all match a commented-out line — follow the env var. Radix.Maximus has its own
`configuration/latest/` with the same filenames but stub content and **zero** peopleCard entries;
serving that root starts the shell with peopleCard silently missing.
Run: `cd /mnt/c/dev/Maximus.Nexis && python3 -m http.server 5500`.

**Config is re-fetched every ~2-3 min** (observed 17:18:04 / 17:21:04 / 17:23:04), so JSON edits
are picked up without restarting the shell. The shell also requests `appsettings.Staging.json`,
which does not exist; the static server 404s it harmlessly.

**Radix.Maximus MUST be cloned natively — building over `/mnt/c` fails outright.**
`artifacts/obj/` there was generated by a Windows restore and bakes in the Visual Studio
fallback package folder (`C:\Program Files (x86)\...\Shared\NuGetPackages`), which a Linux
build cannot resolve: `MSB4018` / `NuGet.Packaging.Core.PackagingException`. **MSBuild
intermediates are platform-specific**, so the platforms need separate trees — deleting `obj/`
only inverts the problem and breaks the Windows build. `artifacts/obj` is gitignored, so a clone
starts clean. Native restore+build: 1.3 GB, 5 projects, 10.6 s, zero errors. The uncommitted
launch-profile override has to be copied across after cloning.

**Expected noise in the shell log, not errors:**
- `Connection refused (localhost:4318)` — OTLP telemetry export; no local OTel collector runs.
- Coralogix exporter `HttpRequestException` — same category.
- Endless `HttpMessageHandler cleanup cycle` DEBUG lines bury the real output. Grep for
  `Request starting|Request finished` to see what the shell actually handled.

**Login redirects to a PUBLIC host, not an internal one.** `GET /` returns 302 to
`https://cdc1-signin.lexisnexis.com/lnaccess/app/signin?back=https://localhost:44308/`
(34.203.164.124). A 500 from there is the sign-in service's, not this setup's — the shell's own
request finished `302` in 86 ms. Compare against the Windows appshell to distinguish a service
outage from a rejected `localhost` callback.

**STARTUP ORDER MATTERS — the one to remember.** The shell fetches every peer's manifest **once,
at boot**, and never retries. If the PeopleCard API is not already listening on `:44306` when the
shell starts, registration fails with `Error Processing Manifest: fppeoplecard` /
`KeyNotFoundException`, no routes are created, and `POST /f/People/Search` returns **404** even
though client and API are both healthy. Confirmed: restarting in the correct order fixes it.

Correct order: **config `:5500` → client `:3000` → API `:44306` → shell `:44308`**, waiting for the
API to log `Now listening` before starting the shell.

Check it: `tmux capture-pane -p -J -S -30000 -t radix-maximus.2 | grep -i 'Error Processing Manifest'`
(absent = registered), and `/Diagnostics/Routes` should contain `peoplecard` — zero occurrences
there while other peers show dozens means registration failed.

An earlier version of this note blamed CoreFx version skew (PeopleCard emits with
`serviceapi.annotations 0.1.x`, Radix parses with `3.0.2`, and the parser knows
`webSocket`/`serverSentEvent`/`bindingSource`/`tokenType`, which the manifest omits). That was a
hypothesis and it was **wrong** — the same package versions work when the order is right. Noted
only so it is not re-derived.

## Next up (2026-08-27 — reprioritised after the appshell cycle worked end to end)

Nothing here is blocking. Roughly in order of daily value.

1. **Roll the workspace out** to ConvoSearch / CompanyProfile / Search.Gns. Mechanical now: a
   `workspaces/*.conf` each (~10 lines) plus a name in `DEFAULT_ORDER`. Start with **Search.Gns**
   (pure JS/TS, no .NET). Clone natively — see the MSBuild-intermediates trap above.
2. **Secret in a tracked file** (parked by choice — long-standing).
   `FeaturePeer.PeopleCard/server/src/PeopleCard.PeerApplication/appsettings.Development.json`
   holds the `DefaultUser` password and *is* tracked, so it is both committable by accident and
   destroyed by merges — which has already happened once. Fix when ready:
   `ApplicationOptions__Authentication__DefaultUser__Password` in an untracked
   `~/.config/peoplecard.env` (mode 600) sourced by `pc-dev`. Interim guard:
   `git update-index --skip-worktree <file>`.
3. **README.md has drifted**, and one line is actively wrong: it still claims node/npm was "left
   out on purpose" (nodejs_22 is installed). The repo-layout tree predates
   starship.toml/layouts/workspaces/.local/bin/systemd; "Daily use" claims nvim is the only
   live-symlinked config; the gotchas section still asserts the VPN blocks IPv4 as fact rather
   than suspected-MTU. Worth a pass before anyone else reads it.
4. **Starship styling pass** — the format is the reference's, untuned. See the TODO in `home.nix`.
   Five palettes ship in `starship.toml`; `tokyonight_night` would sit better with the
   rose-pine-moon WezTerm theme than catppuccin does.
5. **LazyVim customization** — `options.lua` and `autocmds.lua` carry the clipboard
   (`clip.exe`) and autosave (`InsertLeave`/`FocusLost`) additions; `keymaps.lua` is no longer
   the untouched default (see the folding section below). Angular LSP is now possible (node is
   installed); `angularls` may need pinning for Angular 12.
6. **`AGENTS.md`**; `~/OneDrive` convenience symlink. (`~/dev` exists; Claude Code CLI installed.)
7. **Push to ln-internal from WSL** needs work-GitHub credentials. Identity is already correct
   per-directory via the git conditional includes — this is only about *credentials*. Committing
   needs none. SSH host aliases are the clean answer; `gh auth switch` is global, so not automatic.
8. **Report upstream:** the *committed* `client/package-lock.json` in PeopleCard is out of sync
   with `package.json`, so `npm ci` fails on any fresh clone on any OS. The working lockfile is
   uncommitted in the Windows tree.

### Status facts worth keeping
- Shell: zsh is reached by WezTerm launching a login bash that `exec`s `zsh -l` (no `chsh`;
  login shell is still `/bin/bash` by design).
- WezTerm 20240203-110809 installed on Windows via winget; Hack Nerd Font installed per-user from
  the ryanoasis GitHub release (winget has no Hack package).
- MTU fix is permanent: `wsl-vpn-mtu.service` is installed and enabled (verified reacting to link
  events). Earlier plans for TCP MSS clamping are moot — `iptables`/`nft` are not installed.

## Neovim folding, Material icons, and tmux-nav fixes (2026-09-02)

**Folding — `<leader>k` mirrors VSCode's Ctrl+K fold chords.** Bare `Ctrl+j/k/h/l` are already
claimed by tmux-navigator (see below), and remapping `z` would clobber real `zj`/`zk`/`zl`/`zh`
built-ins, so `<leader>k` (unused) was the clean prefix. Lives in `lua/config/keymaps.lua`:
`kj`=`zR` (unfold all), `kl`=`za` (toggle), `k0`-`k9`=`foldlevel=N`, `k/`=toggle all multi-line
comment folds, `ku`=toggle all import/`import_from` folds.
- `k[`/`k]` (fold/unfold recursively) are **custom functions, not `zC`/`zO`**. `:help zC` says
  "close all folds *under the cursor* recursively" — verified this means ascending through
  every fold that *contains* the cursor line (closing parents), not descending into a target
  fold's own children: on a method's signature line, `zC` collapsed the whole enclosing class
  instead of just the method. `zO` has the mirror bug — it only acts on a fold that literally
  contains the cursor's *current* line, so `k[` then `kl` (open one level; cursor stays on the
  now-open header line) leaves plain `zO` unable to reach sibling folds nested deeper in the
  body. Both custom functions probe the cursor's own fold range non-destructively
  (`zc`+`foldclosed`/`foldclosedend`+`zo`) and then close/open every fold-start strictly inside
  that range, sidestepping cursor-position dependence entirely.
- Comment folding needed new query files, `after/queries/{ecma,lua,json}/folds.scm`
  (`; extends` + `((comment) @fold (#match? @fold "\n"))`) — none of nvim-treesitter's shipped
  fold queries capture comments at all. TOML/YAML/bash/Vimscript comments are single-line-only
  by their own grammars (no multi-line comment token exists), so the same treatment there would
  be a no-op, not a gap worth closing. Markdown has no distinct "comment" node either.
- Import folding needed no new query: `ecma`/`python`'s shipped `folds.scm` already group
  *every consecutive* import into one combined fold (`(import_statement)+ @fold`).

**Icons: `mini.icons` is the real engine here, not `nvim-web-devicons`.** LazyVim 16 mocks
`nvim-web-devicons` (`MiniIcons.mock_nvim_web_devicons()`, wired via `package.preload` in its
own `plugins/ui.lua`) so older plugins keep working, but that mock's `set_icon`/
`set_icon_by_filetype` are literal no-ops (`mini/icons.lua:615-616` — confirmed by reading the
installed source, not the README). This rules out `DaikyXendo/nvim-material-icon` directly:
it's a full devicons *replacement* (same module name as the real plugin), so installing it would
race the mock for the same `package.preload` slot, and even "winning" that race wouldn't reach
UI pieces that call `mini.icons` directly (bufferline/statusline), giving an inconsistent mix.
Fix: ported that project's icon *data* (MIT-licensed) into `lua/util/material-icons-data.lua`
(~1900 entries), wired into mini.icons' own `opts.extension`/`opts.file` override tables via
`lua/plugins/material-icons.lua`. Colors are bucketed into mini.icons' 9 fixed `MiniIcons*`
highlight groups (theme-tinted, shifts with the colorscheme) — a fixed-hex-per-icon version
(colorscheme-independent) was built and explicitly reverted; theme-tinted was preferred.
**Gotcha, bit us once already:** that data file must live under `lua/util/`, never
`lua/plugins/` — lazy.nvim's `{ import = "plugins" }` treats every file directly under
`lua/plugins/` as a plugin spec to validate, and throws "Invalid plugin spec" on any plain data
table lacking a `[1]`/`dir`/`url`/`import` key.

**Snacks.explorer breaks vim-tmux-navigator's edge detection.** It's a floating window under
the hood (`Snacks.win`) even though it's laid out to look like a left sidebar, and
vim-tmux-navigator decides "forward to tmux" by checking whether `wincmd h` changed `winnr()`
— unreliable from inside a float. Fixed in `lua/plugins/explorer-tmux-nav.lua` by giving the
explorer's list window an explicit `<C-h>` that shells out to `tmux select-pane -t $TMUX_PANE
-L` directly. Important: this does **not** just call `:TmuxNavigateLeft` — that command has
the identical wincmd-based gate internally, so it fires but still silently fails to cross over;
the plugin's own logic had to be bypassed entirely, not just invoked from a new place. This
also means it bypasses `g:tmux_navigator_disable_when_zoomed` (set in `tmux-navigator.lua`'s
`init`, so `<C-h/j/k/l>` don't kick a zoomed pane back out), so that check is replicated by hand
in `explorer-tmux-nav.lua` too.

**Shell: zsh vi-mode is on** (`bindkey -v`, `KEYTIMEOUT=1`, `unsetopt beep`, all in `home.nix`'s
`programs.zsh.initContent` — note `initExtra` is deprecated in the pinned home-manager, use
`initContent`). `starship.toml`'s `[character]` module already had `vimcmd_symbol` configured
and dormant — it just needed vi-mode actually turned on in the shell to have something to react
to. WezTerm's `audible_bell = "Disabled"` too, belt-and-suspenders with `unsetopt beep`.

## Conventions
- Keep `home.nix` cross-platform; macOS specifics go in a future `darwinConfigurations` block in `flake.nix`.
- Prefer home-manager's native `programs.*` modules over hand-written shell hooks.
- App configs use the **kunchenguid pattern**: real files under `home/.config/<app>/`, linked live via
  `home.file.".config/<app>".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/<app>"`.
  Editing those files is live (no rebuild). The `dotfiles` path var is defined in `home.nix`'s `let` block.
- **Starship is a live TOML, not Nix settings.** `home/.config/starship.toml` (from
  github.com/Sin-cy/dotfiles, catppuccin palette + 4 alternates) is symlinked, and
  `programs.starship` deliberately sets no `settings` — doing both would collide, since
  home-manager would generate the same path. Starship re-reads the file every prompt, so
  edits need no rebuild and no reload: press Enter.
  Gotcha: starship runs `custom` module commands via `/bin/sh`, which is **dash** on Ubuntu.
  Upstream's `custom.giturl` uses bash-only `[[ ... =~ ... ]]`, so it needs an explicit
  `shell = ["bash", "--noprofile", "--norc"]` or it fails silently.
- Commit messages: concise, imperative.
- A redundant OneDrive copy may still exist at `…/ryan/dotfiles.old*` — ignore it; this repo is authoritative.
