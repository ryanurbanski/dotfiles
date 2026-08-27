---
name: dotfiles-edit
description: Use when making changes to this dotfiles repo — home.nix, app configs under home/.config/, or scripts in home/.local/bin/. Covers the live-symlink pattern, which changes need ./rebuild.sh versus none, the per-app reload semantics, secret handling, and the verification bar. Invoke before editing, not after.
---

# Editing these dotfiles

CLAUDE.md is auto-loaded and holds the facts and working style. This skill is the **procedure**
for changing things without breaking them.

## Know which kind of change you are making

| Change | To apply it |
|---|---|
| App config under `home/.config/<app>/` | **Nothing** — real files, live-symlinked via `mkOutOfStoreSymlink` |
| `home.nix` | `./rebuild.sh` from the repo root, **and a new shell** for PATH/aliases/env |
| Script in `home/.local/bin/` | Nothing — also live-symlinked |
| New file needing a symlink | Add a `home.file` entry to `home.nix`, then `./rebuild.sh` |

Editing a live-symlinked file and then running `./rebuild.sh` is harmless but pointless. Adding
a *new* linked path does need the rebuild.

## Reload semantics differ per app — do not guess

- **starship** — re-reads the TOML every prompt. Nothing to do; press Enter.
- **tmux** — `tmux source-file ~/.config/tmux/tmux.conf`. Easiest from a shell, not via the
  prefix, to avoid old-vs-new prefix confusion mid-change.
- **wezterm** — `Ctrl+Shift+R`. Its file watcher does not fire across the `\\wsl.localhost`
  share, so saving is not enough.
- **nvim** — restart. Plugin *spec* changes also need `:Lazy sync`.
- **home.nix** — `./rebuild.sh` plus a new shell.

## Hard rules

1. **Never commit or push without asking.** Not even "obviously safe" changes.
2. **Secrets stay in `$HOME`, never in this repo** — `~/.npmrc`, `~/.nuget/NuGet/NuGet.Config`,
   `/mnt/c/Users/urbanskr/.aws/credentials`. Do not move them here, do not print their contents,
   do not echo a token into a command line (it lands in `ps` and shell history). If a secret must
   be captured, use a script that reads it with `read -rs` and never echoes it.
3. **Do not edit `~/.config/<app>/…` as if it were the source.** It is a symlink into the nix
   store which resolves back to this repo. Edit `home/.config/<app>/…` here.
4. **Anchor edits precisely.** A plain substring search for a bracketed TOML table name or a Nix
   attribute can match a *comment* that mentions it — this has already destroyed a config file
   in this repo. Use anchored regexes (`^\[section\]$`), assert the match count is 1, and prefer
   editing the smallest unique region.

## Verification bar

**A successful write is not evidence the change works.** Prove it by exercising the real thing:

- rendered a prompt (`starship prompt`), not just saved the TOML
- sourced the tmux config in a throwaway server (`tmux -L test -f <file> new-session -d`) and
  listed the resulting bindings
- confirmed a symlink resolves into the repo (`readlink -f`)
- checked a command is on PATH **in a login shell** (`zsh -lc 'command -v x'`) — the tool shell
  and the login shell have different PATHs, and `.local/bin` was once "verified" present when
  only the *Windows* one was
- for anything nix-related, `./rebuild.sh` output, since a Nix syntax error fails there

If a check cannot be run, say which one and why.

## Repo-specific traps worth re-reading before touching these files

- `.gitignore` **does not support inline comments** — `pattern # note` is a literal pattern.
- Layout strings in `home/.config/tmux/layouts/` assign geometry by **pane order**, so
  reordering panes in a `workspaces/*.conf` invalidates the matching saved layout.
- `home.nix` uses `${dotfiles}` from its `let` block for symlink targets; keep new entries
  consistent with that so they stay live-editable.
