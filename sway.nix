{ pkgs, lib, ... }:

let
  modifier = "Mod4"; # Super/Windows key
in
{
  # Essential utilities for a usable Sway environment
  home.packages = with pkgs; [
    foot          # Lightweight Wayland terminal
    wofi          # Application launcher
    j4-dmenu-desktop
    bemenu
    wl-clipboard  # Copy/paste support
    grim          # Screenshots
    slurp         # Region selection for screenshots
    mako          # Notification daemon
    brightnessctl # Screen brightness control
  ];

  # Declaratively configure the items shown in swaybar
  programs.i3status = {
    enable = true;
    enableDefault = false;

    general = {
      colors = true;
      interval = 5;
      # Catppuccin Mocha accents to match your bar
      color_good = "#a6e3a1";
      color_degraded = "#f9e2af";
      color_bad = "#f38ba8";
    };

    modules = {
      "wireless _first_" = {
        position = 1;
        settings = {
          format_up = "W: %essid (%quality)";
          format_down = "W: down";
        };
      };
      "ethernet _first_" = {
        position = 2;
        settings = {
          format_up = "E: %ip";
          format_down = "";
        };
      };
      "cpu_usage" = {
        position = 3;
        settings.format = "CPU: %usage";
      };
      "memory" = {
        position = 4;
        settings = {
          format = "RAM: %used/%total";
          threshold_degraded = "10%";
        };
      };
      "volume master" = {
        position = 5;
        settings = {
          format = "Vol: %volume";
          format_muted = "Vol: muted";
          device = "default";
        };
      };
      "battery all" = {
        position = 6;
        settings = {
          format = "%status %percentage";
          status_chr = "CHR";
          status_bat = "BAT";
          status_full = "FULL";
          low_threshold = 20;
        };
      };
      "tztime local" = {
        position = 7;
        settings.format = "%Y-%m-%d %H:%M";
      };
    };
  };

  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;

    config = {
      inherit modifier;
      terminal = "kitty";
      menu = "BEMENU_OPTS=\"-c -l 10 -W 0.4 --fixed-height -i\" j4-dmenu-desktop --dmenu=\"bemenu\"
";

      # Merge custom keybinds with Sway's defaults
      keybindings = lib.mkOptionDefault {
        # Screenshots (region to clipboard, full screen to clipboard)
        "${modifier}+Shift+s" = ''exec grim -g "$(slurp)" - | wl-copy'';
        "Print" = "exec grim - | wl-copy";

        # Brightness
        "XF86MonBrightnessUp" = "exec brightnessctl set 5%+";
        "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";

        # Audio (PipeWire / WirePlumber)
        "XF86AudioRaiseVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
        "XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";

        # Notifications
        "${modifier}+n" = "exec makoctl dismiss";
      };

      # Swaybar configuration
      bars = [
        {
          position = "top";
          statusCommand = "${pkgs.i3status}/bin/i3status";
          fonts = {
            names = [ "monospace" ];
            size = 10.0;
          };
          colors = {
            background = "#1e1e2e";
            statusline = "#cdd6f4";
            separator = "#6c7086";
            focusedWorkspace = {
              border = "#89b4fa";
              background = "#89b4fa";
              text = "#1e1e2e";
            };
            inactiveWorkspace = {
              border = "#1e1e2e";
              background = "#1e1e2e";
              text = "#cdd6f4";
            };
            urgentWorkspace = {
              border = "#f38ba8";
              background = "#f38ba8";
              text = "#1e1e2e";
            };
          };
        }
      ];
    };
  };
}
