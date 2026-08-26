{ config, pkgs, ... }:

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
      # This repo lives on /mnt/c (Windows drvfs); libgit2 rejects it as "dubious
      # ownership" otherwise, which breaks Nix reading the flake.
      safe.directory = "*";
    };
  };
}
