# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, pkgs-unstable, lib, inputs, ... }:

  {
   imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      # ./network.nix
      #./home.nix
      inputs.dms-greeter.nixosModules.default
    ];

  # Bootloader.
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.enable = true;
  boot.loader.grub.devices = [ "nodev" ];
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.useOSProber = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  /** services.displayManager.gdm.enable = true;
  services.displayManager.gdm.settings = {
  "org/gnome/login-screen" = {
    disable-user-list = true;
    banner-message-enable = true;
    banner-message-text= "Testing stuff";
  }; 
  };
  services.desktopManager.gnome.enable = true;
  environment.gnome.excludePackages = with pkgs; [
    # baobab      # disk usage analyzer
    # cheese      # photo booth
    # eog         # image viewer
    epiphany    # web browser
    # gedit       # text editor
    # simple-scan # document scanner
    # totem       # video player
    # yelp        # help viewer
    # evince      # document viewer
    # file-roller # archive manager
    geary       # email client
    # seahorse    # password manager

    # these should be self explanatory
    # gnome-calculator gnome-calendar gnome-characters gnome-clocks gnome-contacts
    # gnome-font-viewer gnome-logs gnome-maps gnome-weather gnome-music gnome-photos gnome-screenshot
    # gnome-system-monitor gnome-disk-utility pkgs.gnome-connections
    gnome-maps gnome-weather
  ]; **/

  /** # Kde setup
  services = {
  desktopManager.plasma6.enable = true;
  displayManager.sddm.enable = true;
  displayManager.sddm.wayland.enable = true;
  }; **/

  /** # Cosmic setup
   # Enable the COSMIC login manager
  services.displayManager.cosmic-greeter.enable = true;

  # Enable the COSMIC desktop environment
  services.desktopManager.cosmic.enable = true; **/

  # Sway Setup
  # programs.sway.enable = true;
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # 3. Enable greetd with tuigreet as the login screen for all users
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd \"sway --unsupported-gpu\"";
        user = "greeter";
      };
    };
  };

  # --- INJECT FLAKE PACKAGES INTO PKGS ---
  /** nixpkgs.overlays = [
    (final: prev: {
      mango = inputs.mango.packages.${prev.system}.default;
    })
  ];

  # --- 1. Secure Multi-User Login Screen (Greetd + Dux Greeter) ---
  programs.dms-greeter = {
    enable = true;
    compositor.name = "mango";
    # Primary user whose theme the greeter inherits for the login screen
    configHome = "/home/ambuj"; 
  }; **/

  # Plymouth setup
  boot = {
    plymouth = {
      enable = true;
      theme = "cubes";
      themePackages = with pkgs; [
        # By default we would install all themes
        (adi1090x-plymouth-themes.override {
          selected_themes = [ "rings" "cubes" "splash" "connect" "circuit" "blockchain"];
        })
      ];
    };

    # Enable "Silent boot"
    consoleLogLevel = 3;
    initrd.verbose = false;
    initrd.systemd.enable = true;
    kernelParams = [
      "quiet" # less logs 
      "splash" # splash screen
      # "systemd.show_status=true" # Systemd print all logs
      "loglevel=3"               # Restricts kernel logs to errors
      "rd.udev.log_level=3" # log level
      "udev.log_priority=3" # log level
      "boot.shell_on_fail" # boots shell for safety
      "rd.systemd.show_status=auto" # Less logs for ramdisk
      "resume_offset=2332672"
    ]; 

    resumeDevice = "/dev/disk/by-uuid/aee68c1b-2dd1-494c-8c9e-ee33f219355d";
 
    # Hide the OS choice for bootloaders.
    # It's still possible to open the bootloader list by pressing any key
    # It will just not appear on screen unless a key is pressed
    loader.timeout = 3;
  };

  # Lid action
  services.logind.settings.Login = {
	HandleLidSwitch = "ignore";
	HandleLidSwitchDocked = "ignore";
    	HandleLidSwitchExternalPower = "ignore";
  };

  /** # Enable Kde plasma
  services = {
  desktopManager.plasma6.enable = true;
  displayManager.sddm.enable = true;
  displayManager.sddm.wayland.enable = true;
  }; **/

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  }; 

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  security.polkit.enable = true;

  # Setting up swap and hibernation
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 32 * 1024; # 32GB in MB
    }
  ];

   powerManagement.enable = true;

  # flakes and experimental features
  nix.settings.experimental-features = [ "nix-command" "flakes" ] ;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;
  users.groups.manager = {};
  users.users.family.group = "family";
  users.groups.family = {};
  
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ambuj = {
    isNormalUser = true;
    description = "Personal";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "manager" "dialout" ];
    packages = with pkgs; [
    # programming
    zed-editor
    neovim
    kitty
    git
    # social
    thunderbird
    fractal
    newsflash
    aerc
    newsboat
    toot
    iamb
    # basics
    firefox
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    librewolf
    ptyxis
    keepassxc
    tor-browser
    # professional
    libreoffice-fresh
    openjdk11
    gimp
    # virtualisation
    virt-manager
    virt-viewer
    spice spice-gtk spice-protocol
    virtio-win win-spice
    # containers
    distrobox
    # ai
    aider-chat
    nvtopPackages.nvidia
    #productivity
    foliate
    #logseq
    # errands
    buku
    # media
    mpv
    celluloid
    # Games
    faugus-launcher
    umu-launcher
    wineWow64Packages.stable
    winetricks 
    vulkan-tools
    mangohud
    protonup-qt
    pkgs-unstable.input-remapper
    # networking
    aria2
    wget
    # misc
    htop
    dconf
    libnotify
    zenity
    morewaita-icon-theme
    mailutils
    ];
  };

  users.users.focus = {
    isNormalUser = true;
    description = "Work";
    extraGroups = [ "manager" "dialout" "wheel" "networkmanager" ];
    uid = 1002;
    packages = with pkgs; [
    # dev
    kitty
    neovim
    tmux
    distrobox
    unityhub
    #study
    foliate
    # productivity
    # logseq
    # media
    mpv
    # Security
    keepassxc
    # networking
    aria2
    wget
    mailutils
    #theme
    morewaita-icon-theme
        ];
  };

  users.users.family = {
    isNormalUser = true;
    description = "Family";
    extraGroups = [ "networkmanager" ];
    packages = with pkgs; [
    ];
  };

  # Install firefox.
  # programs.firefox.enable = true;
  # programs.kdeconnect.enable = true;

  # /** # Gaming Setup
  programs.steam.enable = true;
  programs.steam.gamescopeSession.enable = true; 
  programs.gamemode.enable = true; 

  # Configure Shell
  programs.fish.enable = true;
  users.users.ambuj.shell = pkgs.fish;
  users.users.focus.shell = pkgs.fish;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  vim
  neovim
  git
  openrgb-with-all-plugins
  crosspipe
  mailutils
  firefox
  gnome-menus
  ];

  services.udev.packages = [ pkgs.openocd ];

  # flatpak
  # services.flatpak.enable = true;

  # Shared folder
  systemd.tmpfiles.rules = [
  "d /srv/shared 2775 root manager - -"
  ];

  # PAM Setup

  # 1. Define the time constraints in time.conf
  environment.etc."security/time.conf".text = ''
    # Syntax: services ; ttys ; users ; times
    # Allow ambuj to login via TTY (login) and SSH (sshd) 
    # Mon-Sat (MoTuWeThFrSa) from 20:00 to 24:00 OR Sunday (Su) full day (0000-2400)
    
    login   ; * ; ambuj ; MoTuWeThFrSa2000-2400 | Su0000-2400
    sshd    ; * ; ambuj ; MoTuWeThFrSa2000-2400 | Su0000-2400
    
    # --- GUI Desktop Support ---
    # If you use a desktop environment, uncomment the line for your Display Manager:
    # gdm     ; * ; ambuj ; MoTuWeThFrSa2000-2400 | Su0000-2400
    # sddm    ; * ; ambuj ; MoTuWeThFrSa2000-2400 | Su0000-2400
    # lightdm ; * ; ambuj ; MoTuWeThFrSa2000-2400 | Su0000-2400
  '';

  # 2. Tell the PAM stack to enforce time.conf rules for these specific services
  # This uses the structured PAM rules module available in modern NixOS.
  security.pam.services = {
    login.rules.account.time = {
      control = "required";
      modulePath = "${pkgs.linux-pam}/lib/security/pam_time.so";
      order = 10901; # Priority order ensures it runs immediately after pam_unix.so
    };
    
    sshd.rules.account.time = {
      control = "required";
      modulePath = "${pkgs.linux-pam}/lib/security/pam_time.so";
      order = 10901;
    };
    
    # Uncomment for your specific graphical Display Manager if needed:
    gdm.rules.account.time = {
      control = "required";
      modulePath = "${pkgs.linux-pam}/lib/security/pam_time.so";
      order = 10901;
    };
    #
    # sddm.rules.account.time = {
    #   control = "required";
    #   modulePath = "${pkgs.linux-pam}/lib/security/pam_time.so";
    #   order = 10901;
    # };
  };

  # For not able to use su
  # security.pam.services.su.requireWheel = true; 
  /** # Wrapping nix-commands
  environment.interactiveShellInit = ''
    if [ "$USER" = "focus" ]; then
      alias nix-env='echo "Error: nix-env is disabled by the administrator."'
      alias nix-shell='echo "Error: nix-shell is disabled by the administrator."'
      alias nix='echo "Error: The nix command is disabled by the administrator."'
    fi
  ''; **/
  # Only allow users in the 'wheel' group (sudoers) to use Nix
  nix.settings.allowed-users = [ "root" "@wheel" ];

  /** environment.etc."security/time.conf".text = ''
  # services ; ttys ; users ; times
  login ; * ; ambuj ; Su0000-2400
  * ; * ; ambuj ; Su0000-2400
  '';

  # 2. Add the pam_time module to the ACCOUNT stack without breaking others
security.pam.services.login.rules.account.pam_time = {
  control = "required";
  modulePath = "pam_time.so";
  order = 10; # Ensures it runs alongside other account checks
};

# 3. Do the same for your display manager (e.g., GDM, SDDM, or LightDM)
security.pam.services.common-account.rules.account.pam_time = {
  control = "required";
  modulePath = "pam_time.so";
  order = 10;
}; **/

  # For unable to use internet
  /** networking.nftables = {
  enable = true;
  ruleset = ''
    table inet filter {
      chain output {
        type filter hook output priority 0; policy accept;
        # Block user with UID 1001 from sending any traffic
        skuid 1002 drop
      }
    }
  '';
  }; **/

  /** ## dns for focus user
  services.nextdns.enable = true;
  services.nextdns.arguments = [ "-config" "48bb27" "-listen" "127.0.0.1:5354" ];

  networking.firewall.extraCommands = ''
  # Replace '1000' with the actual UID of the user
  iptables -t nat -A OUTPUT -p udp --dport 53 -m owner --uid-owner 1002 -j DNAT --to-destination 127.0.0.1:5354
  iptables -t nat -A OUTPUT -p tcp --dport 53 -m owner --uid-owner 1002 -j DNAT --to-destination 127.0.0.1:5354
''; **/
  
  # customization
  services.hardware.openrgb.enable = true;
  services.locate = {
    enable = true;
    package = pkgs.plocate;
  };

  # setting up firewall
  networking.firewall = {
  	enable = true;
	allowedTCPPorts = [ 5232 ];
  };

  hardware.bluetooth = {
    enable = true;
    # powerOnBoot = true; # optional: powers on adapter at boot
  };

  # Kde connect
  /** programs.kdeconnect = {
  enable = true;
  package = pkgs.gnomeExtensions.gsconnect;
  }; **/

  # Input remapper
  services.input-remapper.enable = true;

  # setting local servers
  # radicale
  services.radicale = {
  	enable = true;
  	settings.server.hosts = [ "0.0.0.0:5232" ];
	settings.auth.type = "none";
  };
  # syncthing
  /** services = {
    syncthing = {
        enable = true;
        group = "ambuj";
        # user = "ambuj" "focus" "work";
        dataDir = "/home/ambuj/Sync";    # Default folder for new synced folders
        configDir = "/home/ambuj/.config/syncthing";   # Folder for Syncthing's settings and keys
    };
  }; **/

  # mail server
  services.postfix = {
  enable = true;
  settings.main = {
    # Local delivery only
    inet_interfaces = "loopback-only";
    mydestination = "localhost";

    # Deliver mail to Maildir in each user's home
    home_mailbox = "Maildir/";

  };

};

/** services.dovecot2 = {
  enable = true;
  # mailLocation = "maildir:~/Maildir";

  settings = {
  	mail_path = "~/mail";
	protocols = {
    		imap = true;
    		submission = true;
	};
	"passdb pam" = null;
	"userdb passwd" = null;
	auth_mechanisms = ["plain" "login"];

  };

  /** extraConfig = ''
    # Enable IMAP protocol
    protocols = imap

    # Bind only to localhost
    listen = 127.0.0.1 ::1

    # No SSL for local usage
    ssl = no

    # Auth using system users
    auth_mechanisms = plain login

    passdb {
      driver = pam
    }

    userdb {
      driver = passwd
    }
  ''; **/
# }; **/

  services.dovecot2 = {
  enable = true;

  settings = {
    # Dovecot expects 'mail_location' rather than 'mail_path'.
    # It also requires the mailbox format prefix (e.g., maildir: or mbox:).
    mail_location = "maildir:~/Maildir";

    protocols = [ "imap" "submission" ];
    auth_mechanisms = [ "plain" "login" ];

    # Bind only to localhost
    listen = "127.0.0.1 ::1";

    # No SSL for local usage
    ssl = "no";

    # Setting these to `null` deletes them. You need to assign the driver explicitly.
    passdb = {
      driver = "pam";
    };

    userdb = {
      driver = "passwd";
    };
  };
};

  # Setting up AI
  # Vibe coding
  # Enable Ollama with CUDA acceleration
  /** services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    # acceleration = "cuda"; # Specifically tells Ollama to use your RTX 2050
   }; **/

  # Non-free packages
  nixpkgs.config.allowUnfree = true;

  # Insecure packages
  nixpkgs.config.permittedInsecurePackages = [
                "electron-39.8.10"
              ];

  # Session variables
  environment.sessionVariables = {
    GI_TYPELIB_PATH =
      "${pkgs.gnome-menus}/lib/girepository-1.0";
  };

  # Gamedev
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
  };

  # Nvidia graphics
  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  # Changind nvidia driver download path
  nix.settings = {
  substituters = [
    "https://cuda-maintainers.cachix.org"
  ];
  trusted-public-keys = [
    "cuda-maintainers.cachix.org-1:0dq3bujKpuEPMCX6U4WylrUPT9uzdzG5jSPSH18NwgU="
  ]; };
  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = ["nvidia"];

  hardware.nvidia = {

    # Modesetting is required.
    modesetting.enable = true;

    # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
    # Enable this if you have graphical corruption issues or application crashes after waking
    # up from sleep. This fixes it by saving the entire VRAM memory to /tmp/ instead 
    # of just the bare essentials.
    powerManagement.enable = false;

    # Fine-grained power management. Turns off GPU when not in use.
    # Experimental and only works on modern Nvidia GPUs (Turing or newer).
    powerManagement.finegrained = false;

    # Use the NVidia open source kernel module (not to be confused with the
    # independent third-party "nouveau" open source driver).
    # Support is limited to the Turing and later architectures. Full list of 
    # supported GPUs is at: 
    # https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus 
    # Only available from driver 515.43.04+
    open = true;

    # Enable the Nvidia settings menu,
	# accessible via `nvidia-settings`.
    nvidiaSettings = true;

    # Optionally, you may need to select the appropriate driver version for your specific GPU.
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # virtualisation
  # podman containers
  virtualisation.containers.enable = true;
  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  # virtual machines
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        swtpm.enable = true;
        # ovmf.enable = true;
        # ovmf.packages = [ pkgs.OVMFFull.fd ];
      };
    };
    spiceUSBRedirection.enable = true;
  };
  services.spice-vdagentd.enable = true;

  # waydroid
  # virtualisation.waydroid.enable = true;


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}
