{ pkgs, lib, ... }:

let
  modifier = "Mod4"; # Super/Windows key

  fishPopupInit = pkgs.writeText "fish-popup-init.fish" ''
    function fish_greeting
    end

    function fish_prompt
      set_color cyan
      echo -n "fish> "
      set_color normal
    end

    function _popup_exec
      # Let Enter accept a completion when the Tab pager is open
      if commandline --paging-mode
        commandline -f execute
        return
      end

      set -l cmd (commandline | string collect | string trim)
      if test -z "$cmd"
        exit 0
      end

      # Keep the popup open if the command syntax is still incomplete
      if not commandline --is-valid
        commandline -f execute
        return
      end

      builtin history append -- "$cmd"
      builtin history save
      ${pkgs.util-linux}/bin/setsid -f ${pkgs.fish}/bin/fish -c "$cmd" >/dev/null 2>&1 </dev/null
      exit 0
    end

    # Register after fish finishes loading its default key bindings
    function _popup_setup_binds --on-event fish_prompt
      bind enter _popup_exec
      functions -e _popup_setup_binds
    end
  '';

  # Auto-closing detached runner (Super + Space)
  fishPopupAutoClose = pkgs.writeShellScript "fish-popup-autoclose" ''
    exec ${pkgs.kitty}/bin/kitty \
      --class=fish-popup \
      -o remember_window_size=no \
      -o initial_window_width=80c \
      -o initial_window_height=12c \
      ${pkgs.fish}/bin/fish --init-command="source ${fishPopupInit}"
  '';

  # Non-auto-closing interactive shell (Super + Shift + Space)
  fishPopupKeepOpen = pkgs.writeShellScript "fish-popup-keepopen" ''
    exec ${pkgs.kitty}/bin/kitty \
      --class=fish-popup \
      -o remember_window_size=no \
      -o initial_window_width=80c \
      -o initial_window_height=12c \
      ${pkgs.fish}/bin/fish
  '';
  
  windowSwitcher = pkgs.writeShellScript "sway-window-switcher" ''
    selected=$(
      ${pkgs.sway}/bin/swaymsg -t get_tree | ${pkgs.jq}/bin/jq -r '
        .nodes[] | select(.name != "__i3") |
        .nodes[] | select(.type == "workspace") as $ws |
        $ws | recurse(.nodes[]?, .floating_nodes[]?) |
        select(.pid != null and .name != null) |
        "[\($ws.name)] \(.app_id // .window_properties.class // "app") — \(.name) [id:\(.id)]"
      ' | ${pkgs.bemenu}/bin/bemenu -c -l 10 -W 0.5 --fixed-height -i -p "Windows:"
    )

    if [ -n "$selected" ]; then
      id=$(echo "$selected" | sed -n 's/.*\[id:\([0-9]*\)\]$/\1/p')
      ${pkgs.sway}/bin/swaymsg "[con_id=$id] focus"
    fi
  '';

  btStatusScript = pkgs.writeShellScript "bt-status" ''
    BT="${pkgs.bluez}/bin/bluetoothctl"

    # Output nothing (hides the block) if Bluetooth is off
    if ! $BT show 2>/dev/null | grep -q "Powered: yes"; then
      exit 0
    fi

    connected=$($BT devices Connected 2>/dev/null | grep '^Device ')

    if [ -z "$connected" ]; then
      echo "T:Down"
    else
      count=$(echo "$connected" | wc -l)
      if [ "$count" -eq 1 ]; then
        name=$(echo "$connected" | cut -d' ' -f3-)
        echo "T:$name"
      else
        echo "T:Paired"
      fi
    fi
  '';

in

{
  # Essential utilities for a usable Sway environment
  home.packages = with pkgs; [
    foot          # Lightweight Wayland terminal
    wofi          # Application launcher
    imv
    zathura
    j4-dmenu-desktop
    bemenu
    wl-clipboard  # Copy/paste support
    grim          # Screenshots
    slurp         # Region selection for screenshots
    mako          # Notification daemon
    brightnessctl # Screen brightness control
    wiremix
    bluetui
  ];

  # Declaratively configure the items shown in swaybar using i3status-rust
  programs.i3status-rust = {
    enable = true;
    bars.default = {
      settings = {
        icons = {
          icons = "none"; # Keeps text-only labels; no Nerd Font required
        };
        theme = {
          theme = "plain";
          overrides = {
            idle_bg = "#1e1e2e";
            idle_fg = "#cdd6f4";
            info_bg = "#1e1e2e";
            info_fg = "#89b4fa";
            good_bg = "#1e1e2e";
            good_fg = "#a6e3a1";
            warning_bg = "#1e1e2e";
            warning_fg = "#f9e2af";
            critical_bg = "#1e1e2e";
            critical_fg = "#f38ba8";
            separator = " | ";
            separator_bg = "#1e1e2e";
            separator_fg = "#6c7086";
          };
        };
      };

      blocks = [
        {
          block = "net";
          format = "W:$ssid($signal_strength)";
          inactive_format = "W:down";
          interval = 5;
        }
	{
          block = "custom";
          command = "${btStatusScript}";
          interval = 5;
          hide_when_empty = true;
          format = " $text ";
        }
        {
          block = "cpu";
          format = "C:$utilization";
          interval = 5;
        }
        {
          block = "memory";
          format = "M:$mem_used.eng(w:3)";
          warning_mem = 80.0;
          critical_mem = 90.0;
          interval = 5;
        }
        {
          block = "backlight";
          format = "S:$brightness";
        }
        {
          block = "sound";
          format = "V:$volume";
        }
        {
          block = "battery";
          format = "B:$percentage";
          charging_format = "C:$percentage";
          full_format = "F:$percentage";
          warning = 20;
          critical = 10;
        }
        {
          block = "time";
          interval = 5;
          format = "$timestamp.datetime(f:'%d-%m:%H:%M')";
        }
      ];
    };
  };

  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;

    config = {
      inherit modifier;
      defaultWorkspace = "workspace number 1";
      terminal = "kitty";
      menu = "BEMENU_OPTS=\"-c -l 10 -W 0.4 --fixed-height -i\" j4-dmenu-desktop --dmenu=\"bemenu\"";
      input = {
        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
        };
      };

      window = {
  	titlebar = false;
  	border = 3; # Change to 1 or 2 if you want a thin focus border without a titlebar
	commands = [
          {
            criteria = { app_id = "fish-popup"; };
            command = "floating enable, move position center";
          }
        ];
      };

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

	# Windows
	"${modifier}+m" = "exec ${windowSwitcher}";

	# Auto-closing detached fish popup (Super + Space)
        "${modifier}+space" = "exec ${fishPopupAutoClose}";

        # Persistent interactive fish popup (Super + Shift + Space)
        "${modifier}+Shift+space" = "exec ${fishPopupKeepOpen}";

      };

      # Swaybar configuration
      bars = [
        {
          position = "top";
          statusCommand = "${pkgs.i3status-rust}/bin/i3status-rs ~/.config/i3status-rust/config-default.toml";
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
