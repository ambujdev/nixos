{ config, pkgs, system, inputs, ... }:

{
  home.username = "ambuj";
  home.homeDirectory = "/home/ambuj";
  home.stateVersion = "23.11"; 

  # User-specific packages
  home.packages = with pkgs; [
    /** firefox
    vscode
    discord
    neovim **/
  ];

  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;

    # Declaratively install FOSS extensions from Nixpkgs
    extensions = with pkgs.vscode-extensions; [
      ms-python.python
      charliermarsh.ruff # FOSS Python linter and formatter
      tootone.org-mode
    ];

    # Configure everything purely through Nix; no GUI needed
    userSettings = {
      # Python: Force the FOSS Jedi server over proprietary Pylance
      "python.languageServer" = "Jedi";
      
      # Python: Delegate formatting to Ruff
      "python.formatting.provider" = "none";
      "[python]" = {
        "editor.defaultFormatter" = "charliermarsh.ruff";
        "editor.formatOnSave" = true;
      };

      # Org-mode: Basic workflow setup
      "org.todoKeywords" = [ "TODO" "WAITING" "DONE" ];
      
      # General IDE cleanliness
      "editor.wordWrap" = "on";
      "telemetry.telemetryLevel" = "off"; # Double-tapping privacy
    };
  };

  # Purely declarative dotfiles (e.g., shell aliases)
  /** programs.zsh = {
    enable = true;
    shellAliases = {
      ll = "ls -l";
      update = "sudo nixos-rebuild switch --flake /etc/nixos#nixos";
    };
  }; **/

  programs.home-manager.enable = true;
}
