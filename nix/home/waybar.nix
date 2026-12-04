{ config, pkgs, ... }:

# One floating, rounded, translucent top bar on every monitor (Catppuccin Mocha).
#   left:   launcher · workspaces (colored dots, active = wide pill) · clipboard history
#   center: clock (click: date, hover: calendar)
#   right:  now playing · mic/screenshare indicator · notifications · volume · tray · stay-awake · power
let
  powermenu = pkgs.writeShellScriptBin "powermenu" ''
    choice=$(printf '󰌾  Lock\n󰍃  Logout\n󰜉  Reboot\n󰐥  Shutdown' | rofi -dmenu -i -p power)
    case "$choice" in
      *Lock) loginctl lock-session ;;
      *Logout) hyprctl dispatch 'hl.dsp.exit()' ;;
      *Reboot) systemctl reboot ;;
      *Shutdown) systemctl poweroff ;;
    esac
  '';
  clipmenu = pkgs.writeShellScriptBin "clipmenu" ''
    cliphist list | rofi -dmenu -i -p clipboard | cliphist decode | wl-copy
  '';
  notif-status = pkgs.writeShellScriptBin "notif-status" ''
    if makoctl mode | grep -q do-not-disturb; then echo "󰂛"; else echo "󰂚"; fi
  '';
in
{
  home.packages = [ pkgs.pavucontrol pkgs.cliphist powermenu clipmenu notif-status ];

  # clipboard history for the clipboard button
  services.cliphist.enable = true;

  # "do not disturb" mode toggled by the bell
  services.mako.settings."mode=do-not-disturb".invisible = 1;

  programs.waybar = {
    enable = true;
    systemd.enable = true; # starts with the Hyprland session

    settings.main = {
      layer = "top";
      position = "top";
      height = 32;
      margin-top = 6;
      margin-left = 80;
      margin-right = 80;

      modules-left = [ "custom/launcher" "hyprland/workspaces" "custom/clipboard" ];
      modules-center = [ "clock" ];
      modules-right = [ "mpris" "privacy" "custom/notification" "pulseaudio" "tray" "idle_inhibitor" "custom/power" ];

      "custom/launcher" = {
        format = "";
        tooltip = false;
        on-click = "rofi -show drun";
      };
      "hyprland/workspaces" = {
        all-outputs = false;
        format = "{id}";
        on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
        on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
      };
      "custom/clipboard" = {
        format = "󰅇";
        tooltip-format = "clipboard history";
        on-click = "clipmenu";
      };

      clock = {
        format = "{:%H:%M}";
        format-alt = "{:%A, %d %B}";
        tooltip-format = "<tt>{calendar}</tt>";
        calendar = {
          mode = "month";
          weeks-pos = "left";
          format = {
            today = "<span color='#f5c2e7'><b>{}</b></span>";
            weeks = "<span color='#6c7086'>W{}</span>";
          };
        };
      };

      mpris = {
        format = "{player_icon} {title} - {artist}";
        format-paused = "{status_icon} {title} - {artist}";
        max-length = 40;
        player-icons = { default = "󰎈"; spotify = ""; };
        status-icons.paused = "󰏤";
      };
      privacy = { icon-size = 14; };
      "custom/notification" = {
        exec = "notif-status";
        interval = 2;
        tooltip-format = "click: do not disturb";
        on-click = "makoctl mode -t do-not-disturb";
      };
      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰝟";
        format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
        on-click = "pavucontrol";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        scroll-step = 5;
      };
      tray = { spacing = 8; icon-size = 15; };
      idle_inhibitor = {
        format = "{icon}";
        format-icons = { activated = "󰅶"; deactivated = "󰾪"; };
        tooltip-format-activated = "staying awake";
        tooltip-format-deactivated = "screen locks when idle";
      };
      "custom/power" = {
        format = "⏻";
        tooltip = false;
        on-click = "powermenu";
      };
    };

    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font";
        font-size: 13px;
        border: none;
        min-height: 0;
      }

      window#waybar {
        background: rgba(24, 24, 37, 0.85); /* mantle */
        color: #cdd6f4;
        border-radius: 10px;
      }

      #custom-launcher, #custom-clipboard, #clock, #mpris, #privacy,
      #custom-notification, #pulseaudio, #tray, #idle_inhibitor, #custom-power {
        padding: 0 10px;
      }

      #custom-launcher { margin-left: 6px; font-size: 15px; color: #cdd6f4; }
      #custom-launcher:hover, #custom-clipboard:hover, #custom-power:hover,
      #custom-notification:hover, #idle_inhibitor:hover { color: #b4befe; }

      /* workspaces: small colored dots, the active one becomes a wide pink pill */
      #workspaces { margin: 0 4px; }
      #workspaces button {
        min-width: 18px;
        margin: 6px 3px;
        padding: 0;
        border-radius: 9999px;
        color: #1e1e2e;
        font-size: 11px;
        font-weight: bold;
        background: #6c7086;
        transition: all 0.2s ease;
      }
      #workspaces button:nth-child(4n+1) { background: #a6e3a1; }
      #workspaces button:nth-child(4n+2) { background: #89dceb; }
      #workspaces button:nth-child(4n+3) { background: #89b4fa; }
      #workspaces button:nth-child(4n+4) { background: #7f849c; }
      #workspaces button.active { min-width: 36px; background: #f5c2e7; }
      #workspaces button.urgent { background: #f38ba8; }
      #workspaces button:hover  { background: #b4befe; }

      #clock { color: #cdd6f4; }
      #mpris { color: #bac2de; }
      #mpris.paused { color: #6c7086; }
      #privacy { color: #f38ba8; }
      #pulseaudio.muted { color: #6c7086; }
      #idle_inhibitor.activated { color: #f9e2af; }
      #custom-power { margin-right: 6px; color: #f38ba8; }

      tooltip {
        background: #1e1e2e;
        border: 1px solid #b4befe;
        border-radius: 10px;
      }
    '';
  };
}
