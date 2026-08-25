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

  # Reuse the existing Powerlevel10k theme; module wires it into zsh automatically.
  programs.oh-my-posh = {
    enable = true;
    enableZshIntegration = true;
    settings = builtins.fromJSON (builtins.readFile ./home/oh-my-posh/Powerlevel10k_classic.omp.json);
  };

  # Personal identity for this machine. NOTE: this sets the *global* git identity in
  # WSL2. Before doing real work in ~/dev (work repos), add a directory-conditional
  # include so those use the work email — tracked as a later step.
  programs.git = {
    enable = true;
    userName = "Ryan Urbanski";
    userEmail = "36831427+ryanurbanski@users.noreply.github.com";
  };
}
