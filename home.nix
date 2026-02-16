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
