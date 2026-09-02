{ config, pkgs, ... }:

let
  # Repo path on disk. mkOutOfStoreSymlink targets must be absolute paths OUTSIDE
  # the Nix store, so we point straight at the working tree — edits to linked config
  # files are then live (no rebuild needed for content changes).
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
in
{
  home.username = "urbanskr";
  home.homeDirectory = "/home/urbanskr";

  # Don't change this after the first install — it pins state-migration behavior.
  home.stateVersion = "24.11";

  # Let home-manager manage itself.
  programs.home-manager.enable = true;

  # Core CLI tooling. LazyVim/tmux/wezterm configs get layered in later steps.
  home.packages = with pkgs; [
    neovim
    tmux
    ripgrep
    fd
    fzf
    jq
    lazygit
    gh # GitHub CLI — also configures the git credential helper for push/pull
    claude-code # Claude Code CLI (unfree — needs allowUnfree in flake.nix)

    # LazyVim toolchain. Not optional: nvim-treesitter compiles its parsers from C, so
    # without a compiler + make every `:TSInstall` fails, and Mason unpacks most LSP
    # servers from zips. WSL2 Ubuntu ships none of these.
    gcc
    gnumake
    unzip
    # nvim-treesitter's `main` branch (what LazyVim 16 ships) compiles parsers via the
    # tree-sitter CLI, not just a C compiler — without it every parser install fails.
    # Mason can't supply it here because its installer needs npm or cargo, and neither
    # is present; nix is the more reliable source anyway.
    tree-sitter
    stylua # Lua formatter — the starter ships a stylua.toml expecting it

    # Work toolchain (the FeaturePeer/Search repos in ~/dev). Global nodejs_22 rather than
    # fnm: none of those repos pins a version (no .nvmrc, no `engines`) and all gate on
    # Node >= 22, so per-project switching buys nothing. fnm is the escape hatch if that
    # changes. dotnet-sdk_8 covers the `8.0.0` global.json pins, and the stricter 8.0.302
    # one in Gns.Search.
    nodejs_22
    dotnet-sdk_8
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
  };

  # home-manager does NOT put ~/.local/bin on PATH by default. Easy to be fooled here:
  # WSL's PATH interop drags in the *Windows* /mnt/c/users/urbanskr/.local/bin, so a naive
  # `echo $PATH | grep .local/bin` matches and looks fine while the Linux one is absent.
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      # Absolute path on purpose: this works even in a shell whose PATH predates
      # home.sessionPath, which is exactly the "command not found" case.
      pcdev = "${dotfiles}/home/.local/bin/pc-dev";      # kept for muscle memory
      dw = "${dotfiles}/home/.local/bin/dev-workspace";  # the real, config-driven builder
      # Muscle memory. Interactive shells only — scripts calling `vim` still get the real
      # binary (or nothing), which is why EDITOR/VISUAL are set to nvim separately.
      vim = "nvim";
      vi = "nvim";
      lsl = "ls -al";
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";
      "....." = "cd ../../../..";
    };
    # Vi-mode command-line editing. starship's [character] module already has a
    # vimcmd_symbol set (a yellow ": ") specifically for this -- it just had nothing to
    # react to until vi-mode was actually on.
    initContent = ''
      bindkey -v
      # Default 0.4s wait after Esc, to disambiguate a plain Esc from the start of an Alt-key
      # escape sequence, reads as "did that even register" and invites mashing it -- which is
      # a much more common bell trigger day-to-day than a genuine wrong-mode keystroke. 10ms
      # is imperceptible for a deliberate press.
      export KEYTIMEOUT=1
      # Silence zle's own bell (wrong-mode keystrokes, backspace at an empty line, etc.) at
      # the source, on top of the mode indicator above -- belt and suspenders.
      unsetopt beep
    '';
  };

  # Starship prompt — clean, fast, minimal (the same prompt the reference dotfiles
  # used). The old Powerlevel10k oh-my-posh theme is kept at home/oh-my-posh/ for
  # reference and still works in Windows PowerShell.
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    # No `settings` here on purpose. The config is a real TOML file, live-symlinked below
    # (kunchenguid pattern) so it can be edited and re-read without a home-manager rebuild.
    # Setting `settings` as well would make home-manager generate ~/.config/starship.toml
    # and collide with that symlink.
  };

  # zoxide — frecency-based `cd` replacement (commands: `z`, `zi`). The module installs
  # the package AND generates the zsh init hook, same pattern as starship above.
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  # Personal identity for this machine. NOTE: this sets the *global* git identity in
  # WSL2. Before doing real work in ~/dev (work repos), add a directory-conditional
  # include so those use the work email — tracked as a later step.
  programs.git = {
    enable = true;
    settings = {
      user.name = "Ryan Urbanski";
      user.email = "36831427+ryanurbanski@users.noreply.github.com";
      # Defensive: the drvfs "dubious ownership" guard from when this lived on
      # /mnt/c. Harmless now that the repo is on the native WSL filesystem.
      safe.directory = "*";
    };

    # Work repos must NOT be authored with the personal noreply address. Conditional
    # includes keep the global identity personal while overriding per-directory.
    # NOTE: gitdir: patterns need the trailing slash to match a directory subtree.
    includes = [
      {
        # Native clones of work repos.
        condition = "gitdir:~/dev/";
        contents = {
          user.email = "urbanskr@legal.regn.net";
          # These repos declare end_of_line=crlf in .editorconfig but store LF, matching
          # Git-for-Windows' system-level autocrlf=true. WSL git has no such default, so
          # without this every editor save shows the whole file as changed.
          core.autocrlf = "input";
        };
      }
      {
        # Windows-side clones, if edited directly over /mnt/c.
        condition = "gitdir:/mnt/c/";
        contents = {
          user.email = "urbanskr@legal.regn.net";
          core.autocrlf = true;
        };
      }
    ];
  };

  # ── Live-symlinked configs (kunchenguid pattern) ──────────────────────────────
  # Point ~/.config/<app> straight at the repo via mkOutOfStoreSymlink: edit
  # ~/.dotfiles/home/.config/<app> directly and it's live (no rebuild for content).
  # Workspace launcher (~/.local/bin is already on PATH via home-manager).
  home.file.".local/bin/pc-dev".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.local/bin/pc-dev";
  home.file.".local/bin/wsl-vpn-mtu".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.local/bin/wsl-vpn-mtu";
  home.file.".local/bin/tmux-snap".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.local/bin/tmux-snap";
  home.file.".local/bin/dev-workspace".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.local/bin/dev-workspace";
  # Claude Code permission posture (defaultMode + ask rules). Versioned so it reaches the Mac
  # and survives being clobbered. Only settings.json is linked — settings.local.json holds
  # per-machine accumulated approvals, is gitignored, and Claude Code writes to it directly.
  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/settings.json";
  home.file.".config/starship.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/starship.toml";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/tmux".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/tmux";
  # WezTerm runs Windows-side under WSL2 and loads this via windows/wezterm/wezterm-stub.lua,
  # so this link is unused here today — it's what macOS will read, and it keeps the
  # canonical config in one place.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
}
