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
  ];

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
  };

  # Prompt theming disabled for now — the Powerlevel10k theme is too busy. Revisit
  # and pick a cleaner theme once the rest of the environment is working. Flip
  # enable back to true to restore.
  programs.oh-my-posh = {
    enable = false;
    enableZshIntegration = true;
    settings = builtins.fromJSON (builtins.readFile ./home/oh-my-posh/Powerlevel10k_classic.omp.json);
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
