{ config, pkgs, system, lib, inputs, ... }:

let
  espIdf = inputs.esp-dev.packages.${pkgs.system}.esp-idf-esp32;

in {
  home.username = "focus";
  home.homeDirectory = "/home/focus";
  home.stateVersion = "23.11"; 

  # User-specific packages
  home.packages = (with pkgs; [
    # firefox (Already enabled via programs.firefox)
    # vscode
    vscodium
    (lib.lowPrio espIdf)
    clang-tools
    # discord
    # programming
    neovim
    python3
    # antigravity
    gcc
    gnumake
    # social
    aerc
    thunderbird
    # media
    celluloid
    # office
    libreoffice-fresh
    sc-im
    # Productivity
    blanket
    # theme
    morewaita-icon-theme
    # networking
    proton-vpn
    wget
  ]) ++ lib.imap1 (i: pkg: lib.setPrio (10 + i) pkg) espIdf.propagatedBuildInputs;

  programs.fish.enable = true;

  home.sessionVariables = {
    IDF_PATH = "${espIdf}";
  };

  home.sessionPath = [
    "${espIdf}/tools"
  ];

	#  programs.vscodium = {
	#    enable = true;
	#    package = pkgs.vscodium;
	#
	#    # Lock down the GUI
	#    mutableExtensionsDir = false;
	#    # enableUpdateCheck = false;
	#    # enableExtensionUpdateCheck = false;
	#
	#    profiles.default = {
	#     enableUpdateCheck = true;
	#     enableExtensionUpdateCheck = true;
	# extensions = with pkgs.vscode-extensions; [
	#        # Python
	#        ms-python.python
	#        charliermarsh.ruff
	#
	#        # Markdown
	#        yzhang.markdown-all-in-one
	#        davidanson.vscode-markdownlint
	#
	# # Vim
	# vscodevim.vim
	#      ];
	#
	#      userSettings = {
	#        # Global cleanups
	#        "editor.formatOnSave" = true;
	#        "files.trimTrailingWhitespace" = true;
	#        "telemetry.telemetryLevel" = "off";
	#
	# # Vim
	# "vim.useSystemClipboard" = true;
	#        "vim.hlsearch" = true;
	#        "extensions.experimental.affinity" = {
	#          "vscodevim.vim" = 1;
	#        };
	#
	#        # Python: Jedi for autocomplete (FOSS)
	#        "python.languageServer" = "Jedi";
	#
	#        # Python: Ruff for formatting and linting
	#        "[python]" = {
	#          "editor.defaultFormatter" = "charliermarsh.ruff";
	#          "editor.codeActionsOnSave" = {
	#            "source.fixAll" = "explicit";
	#            "source.organizeImports" = "explicit";
	#          };
	#        };
	#
	#        # Markdown: Markdownlint for formatting
	#        "[markdown]" = {
	#          "editor.defaultFormatter" = "davidanson.vscode-markdownlint";
	#          "editor.wordWrap" = "on";
	#          "editor.quickSuggestions" = false;
	#        };
	#      };
	#    };
	#  }; 
	#

  services.syncthing = {
    enable = true;
    # Keeps device and folder configuration entirely in the Web UI
    overrideDevices = false;
    overrideFolders = false;
  };

  /** programs.firefox = {
    enable = true;
    policies = {
      URLAllowlist = [ "https://nixos.org/*" "https://github.com/*" ];
      URLBlocklist = [ "*" ]; # Blocks everything else
      # 1. Prevent users from disabling/uninstalling specific extensions
      ExtensionSettings = {
        "*" = {
          installation_mode = "blocked"; 
        };
        
        "uBlock0@raymondhill.net" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
        };

        "leechblockng@proginosko.com" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/leechblock-ng/latest.xpi";
          installation_mode = "force_installed";
        };

        "tridactyl.vim@cmcaine.co.uk" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tridactyl-vim/latest.xpi";
          installation_mode = "force_installed";
        };

        "{3c41e330-94d7-4632-9a00-349f2b87e2b1}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/youtube-shorts-redirect/latest.xpi";
          installation_mode = "force_installed";
        };

        "besttimetracker@sheep.zh" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/besttimetracker/latest.xpi";
          installation_mode = "force_installed";
        };
      };

      # Lockdown preferences
      Preferences = {
        "browser.privatebrowsing.autostart" = { Value = false; Status = "locked"; };
        "extensions.enabledScopes" = { Value = 1; Status = "locked"; }; 
        "extensions.postDownloadThirdPartyPrompt" = { Value = false; Status = "locked"; };
      };

      BlockAboutAddons = true;
      DisablePrivateBrowsing = true;
      BlockAboutProfiles = true;
      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";
    }; # End of policies
  }; # End of firefox **/

  programs.home-manager.enable = true;
}
