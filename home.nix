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

 programs.vscodium = {
    enable = true;
    package = pkgs.vscodium;

    # Lock down the GUI
    mutableExtensionsDir = false;
    # enableUpdateCheck = false;
    # enableExtensionUpdateCheck = false;

    profiles.default = {
      enableExtensionUpdateCheck = true;
      enableUpdateCheck = true;
      extensions = with pkgs.vscode-extensions; [
        # Python
        ms-python.python
        charliermarsh.ruff
        
        # Markdown
        yzhang.markdown-all-in-one
        davidanson.vscode-markdownlint

	# Vim
	vscodevim.vim
      ];

      userSettings = {
        # Global cleanups
        "editor.formatOnSave" = true;
        "files.trimTrailingWhitespace" = true;
        "telemetry.telemetryLevel" = "off";

	# Vim
	"vim.useSystemClipboard" = true;
        "vim.hlsearch" = true;
        "extensions.experimental.affinity" = {
          "vscodevim.vim" = 1;
        };

        # Python: Jedi for autocomplete (FOSS)
        "python.languageServer" = "Jedi";

        # Python: Ruff for formatting and linting
        "[python]" = {
          "editor.defaultFormatter" = "charliermarsh.ruff";
          "editor.codeActionsOnSave" = {
            "source.fixAll" = "explicit";
            "source.organizeImports" = "explicit";
          };
        };

        # Markdown: Markdownlint for formatting
        "[markdown]" = {
          "editor.defaultFormatter" = "davidanson.vscode-markdownlint";
          "editor.wordWrap" = "on";
          "editor.quickSuggestions" = false;
        };
      };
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
