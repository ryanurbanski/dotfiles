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
  ];

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
  };

  # Starship prompt — clean, fast, minimal (the same prompt the reference dotfiles
  # used). The old Powerlevel10k oh-my-posh theme is kept at home/oh-my-posh/ for
  # reference and still works in Windows PowerShell.
  programs.starship = {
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
  };

  # ── Live-symlinked configs (kunchenguid pattern) ──────────────────────────────
  # Point ~/.config/<app> straight at the repo via mkOutOfStoreSymlink: edit
  # ~/.dotfiles/home/.config/<app> directly and it's live (no rebuild for content).
  # nvim gets added here the same way once authored.
  home.file.".config/tmux".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/tmux";
  # WezTerm runs Windows-side under WSL2 and loads this via windows/wezterm/wezterm-stub.lua,
  # so this link is unused here today — it's what macOS will read, and it keeps the
  # canonical config in one place.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
}
