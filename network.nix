{ config, pkgs, ... }:

let
  restrictedUser = "focus"; 
  restrictedUid = 1002; # This MUST match the uid defined in users.users."your_existing_user"
  proxyPort = 3128;
in
{
  # 1. Squid Proxy (The Domain Filter)
  services.squid = {
    enable = true;
    proxyPort = proxyPort;
    extraConfig = ''
      # At first blocklist 
      # acl blocked_domains dstdomain drive.google.com
      acl blocked_domains dstdomain news.google.com
      acl blocked_domains dstdomain play.google.com
      acl blocked_domains dstdomain artsandculture.google.com

      # Your wildcard allow-list
      acl allowed_domains dstdomain .nixos.org
      acl allowed_domains dstdomain .github.com
      acl allowed_domains dstdomain .githubassets.com
      acl allowed_domains dstdomain .githubusercontent.com
      acl allowed_domains dstdomain .google.com
      acl allowed_domains dstdomain .gstatic.com
      # acl allowed_domains dstdomain .whatsapp.com
      # acl allowed_domains dstdomain .whatsapp.net
      acl allowed_domains dstdomain .cloudfront.net
      acl allowed_domains dstdomain .googleapis.com
      acl allowed_domains dstdomain .cloudfare.com
      acl allowed_domains dstdomain .amazonaws.com
      acl allowed_domains dstdomain .examgoal.com
      acl allowed_domains dstdomain .examgoal.net
      acl allowed_domains dstdomain .examside.com
      acl allowed_domains dstdomain .jsdelivr.net
      acl allowed_domains dstdomain .iconify.design
      acl allowed_domains dstdomain .pw.live
      acl allowed_domains dstdomain .penpencil.co
      acl allowed_domains dstdomain .gmail.com
      acl allowed_domains dstdomain .harvard.edu
      acl allowed_domains dstdomain .gnb.my.site.com
      acl allowed_domains dstdomain .salesforce.com
      acl allowed_domains dstdomain .ac.in
      acl allowed_domains dstdomain .edu.in
      acl allowed_domains dstdomain .nic.in
      acl allowed_domains dstdomain .gov.in
      acl allowed_domains dstdomain .extensions.gnome.org


      http_access deny blocked_domains
      http_access allow allowed_domains
      http_access deny all

      shutdown_lifetime 5 seconds
    '';
  };

  systemd.services.squid = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];

    serviceConfig.TimeoutStopSec = "5s";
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
  systemd.user.services.force-gnome-proxy = {
    description = "Force GNOME proxy settings for restricted user";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    
    # CORRECTED: Systemd conditions must go inside unitConfig
    unitConfig = {
      ConditionUser = restrictedUser;
    };
    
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
