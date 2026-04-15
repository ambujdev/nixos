{ config, pkgs, ... }:

let
  # Change this to match your existing username
  restrictedUser = "focus"; 
  # Change this to match the UID you set for them above
  restrictedUid = 1050;                  
  proxyPort = 3128;
in
{
  # 1. Squid Proxy (The Domain Filter)
  services.squid = {
    enable = true;
    proxyPort = proxyPort;
    extraConfig = ''
      # Your wildcard allow-list
      acl allowed_domains dstdomain .nixos.org
      acl allowed_domains dstdomain .github.com
      
      http_access allow allowed_domains
      http_access deny all
    '';
  };

  # 2. Iptables Killswitch (The Perfect Blocker)
  networking.firewall.extraCommands = ''
    # Allow local communication (Proxy & DNS)
    iptables -A OUTPUT -m owner --uid-owner ${toString restrictedUid} -d 127.0.0.0/8 -j ACCEPT
    # Reject all other IPv4 traffic for this user
    iptables -A OUTPUT -m owner --uid-owner ${toString restrictedUid} -j REJECT

    # Allow local IPv6 communication
    ip6tables -A OUTPUT -m owner --uid-owner ${toString restrictedUid} -d ::1 -j ACCEPT
    # Reject all other IPv6 traffic for this user
    ip6tables -A OUTPUT -m owner --uid-owner ${toString restrictedUid} -j REJECT
  '';

  # 3. Fish Shell Integration (Terminal Apps)
  programs.fish.interactiveShellInit = ''
    if test "$USER" = "${restrictedUser}"
      set -gx http_proxy "http://127.0.0.1:${toString proxyPort}"
      set -gx https_proxy "http://127.0.0.1:${toString proxyPort}"
      set -gx HTTP_PROXY "http://127.0.0.1:${toString proxyPort}"
      set -gx HTTPS_PROXY "http://127.0.0.1:${toString proxyPort}"
    end
  '';

  # 4. GNOME Desktop Integration (GUI Apps)
  # This creates a background service that automatically forces GNOME's 
  # system-wide proxy settings ON when this specific user logs in.
  systemd.user.services.force-gnome-proxy = {
    description = "Force GNOME proxy settings for restricted user";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    
    # Only run this service if the logged-in user is our restricted user
    conditionUser = restrictedUser;
    
    script = ''
      # Apply manual proxy mode in GNOME settings
      ${pkgs.glib}/bin/gsettings set org.gnome.system.proxy mode 'manual'
      
      # Set HTTP proxy
      ${pkgs.glib}/bin/gsettings set org.gnome.system.proxy.http host '127.0.0.1'
      ${pkgs.glib}/bin/gsettings set org.gnome.system.proxy.http port ${toString proxyPort}
      
      # Set HTTPS proxy
      ${pkgs.glib}/bin/gsettings set org.gnome.system.proxy.https host '127.0.0.1'
      ${pkgs.glib}/bin/gsettings set org.gnome.system.proxy.https port ${toString proxyPort}
      
      # Ignore local traffic
      ${pkgs.glib}/bin/gsettings set org.gnome.system.proxy ignore-hosts "['localhost', '127.0.0.0/8', '::1']"
    '';
  };
}
