# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:

  {
   imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      #./home.nix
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
  services.displayManager.gdm.enable = true;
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
  ]; 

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
    /** kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ]; **/
    # Hide the OS choice for bootloaders.
    # It's still possible to open the bootloader list by pressing any key
    # It will just not appear on screen unless a key is pressed
    loader.timeout = 3;
  };

  # Lid action
  services.logind.settings.Login = {
	HandleLidSwitch = "ignore";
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

  # Setting up swap and hibernation
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 32 * 1024; # 32GB in MB
    }
  ];

  boot.kernelParams = ["resume_offset=2332672"];
  boot.resumeDevice = "/dev/disk/by-uuid/aee68c1b-2dd1-494c-8c9e-ee33f219355d";
  powerManagement.enable = true;

  # flakes and experimental features
  nix.settings.experimental-features = [ "nix-command" "flakes" ] ;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;
  users.groups.ambuj = {};
  
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ambuj = {
    isNormalUser = true;
    description = "Ambuj";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "ambuj" ];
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
    ptyxis
    qutebrowser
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
    #games
    lutris
    bottles
    cartridges
    wineWowPackages.stable
    mangohud
    protonup-qt
    #productivity
    foliate
    logseq
    errands
    buku
    # media
    mpv
    celluloid
    # misc
    htop
    dconf
    libnotify
    zenity
    morewaita-icon-theme
    ];
  };

  users.users.focus = {
    isNormalUser = true;
    description = "Focused";
    extraGroups = [ "ambuj" ];
    packages = with pkgs; [
    # dev
    kitty
    neovim
    tmux
    #study
    foliate
    # productivity
    logseq
    # media
    amberol
    celluloid
    #theme
    morewaita-icon-theme
        ];
  };

  users.users.family = {
    description = "Family";
    extraGroups = [ "networkmanager" ];
    packages = with pkgs; [
    firefox
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;
  # programs.kdeconnect.enable = true;

  # Gaming Setup
  programs.steam.enable = true;
  programs.steam.gamescopeSession.enable = true;
  programs.gamemode.enable = true;
  environment.extraSetupMonitor = ''
    rm -f $out/share/applications/steam.desktop
  '';
  hardware.graphics.enable32Bit = true;


  # Configure Shell
  programs.fish.enable = true;
  users.users.ambuj.shell = pkgs.fish;
  users.users.focus.shell = pkgs.fish;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  vim
  openrgb-with-all-plugins
  helvum
  ];

  # Shared folder
  systemd.tmpfiles.rules = [
  "d /srv/shared 2775 root ambuj - -"
  ];


   # PAM Blocklist for main user
   /** security.pam.services.login = {
    text = ''
      account required pam_time.so
    '';
  };

  security.pam.services.sshd = {
    text = ''
      account required pam_time.so
    '';
    sshd  ; * ; focus ; Th0000-2400
  };  
   environment.etc."pam.d/login".text = ''
   account    required     pam_time.so
  '';
environment.etc."pam.d/sshd".text = ''
   account    required     pam_time.so
  ''; 
security.pam.services.common-account = {
    text = ''
      account required pam_time.so
    '';
  };

  environment.etc."security/time.conf".text = ''
    # User ambuj allowed only on Sunday → blocked Mon–Sat
    login ; * ; ambuj ; Su0000-2400
    sshd  ; * ; ambuj ; Su0000-2400
    login ; * ; focus ; Th0000-2400
    sshd  ; * ; focus ; Th0000-2400
  ''; 


  security.pam.services = {
    login.rules = [
      { control = "required"; module = "pam_time.so"; }
    ];
    sshd.rules = [
      { control = "required"; module = "pam_time.so"; }
    ];
  }; 

   security.pam.services.sshd.text = lib.mkAfter ''
    account required pam_time.so
  '';

  security.pam.services.login.text = lib.mkAfter ''
    account required pam_time.so
  ''; 

  
  security.pam.services.login.extraRules.account = ''
    required pam_time.so
  '';

  security.pam.services.sshd.extraRules.account = ''
    required pam_time.so
  ''; 

  security.pam.services.login.text = ''
  # Account management.
account required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_unix.so # unix (order 10900)

# Authentication management.
auth optional /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_unix.so likeauth nullok # unix-early (order 11600)
auth optional /nix/store/50sj4l0yj9ip94khqba7diyn9gb48p6c-gnome-keyring-48.0/lib/security/pam_gnome_keyring.so # gnome_keyring (order 12200)
auth sufficient /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_unix.so likeauth nullok try_first_pass # unix (order 12900)
auth required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_deny.so # deny (order 13700)

# Password management.
password sufficient /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_unix.so nullok yescrypt # unix (order 10200)
password optional /nix/store/50sj4l0yj9ip94khqba7diyn9gb48p6c-gnome-keyring-48.0/lib/security/pam_gnome_keyring.so use_authtok # gnome_keyring (order 11200)

# Session management.
session required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_env.so conffile=/etc/pam/environment readenv=0 # env (order 10100)
session required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_unix.so # unix (order 10200)
session required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_loginuid.so # loginuid (order 10300)
session required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_lastlog.so silent # lastlog (order 10700)
session optional /nix/store/ymmaa926pv3f3wlgpw9y1aygdvqi1m7j-systemd-257.6/lib/security/pam_systemd.so # systemd (order 12000)
session required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_limits.so conf=/nix/store/acvq603ybkpcmcc2cfaby87ca7pbhwx7-limits.conf # limits (order 12200)
session optional /nix/store/50sj4l0yj9ip94khqba7diyn9gb48p6c-gnome-keyring-48.0/lib/security/pam_gnome_keyring.so auto_start # gnome_keyring (order 12600)
# PAM
account  required /nix/store/rdfi5iybhbi0ngxdw9ckd687rk542jhc-linux-pam-1.6.1/lib/security/pam_time.so
  '';

 environment.etc."security/time.conf".text = ''
sshd;*;ambuj;Su0000-2400
login;*;ambuj;Su0000-2400
''; **/

  
  # For not able to use su
  security.pam.services.su.requireWheel = true; 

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

services.dovecot2 = {
  enable = true;
  mailLocation = "maildir:~/Maildir";

  extraConfig = ''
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
  '';
};
  # Setting up AI
  # Vibe coding
  # Enable Ollama with CUDA acceleration
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    # acceleration = "cuda"; # Specifically tells Ollama to use your RTX 2050
   };

  # Non-free packages
  nixpkgs.config.allowUnfree = true;

  # Nvidia graphics
  # Enable OpenGL
  hardware.graphics = {
    enable = true;
  };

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
