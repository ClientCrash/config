{ config, pkgs, ... }:

# One flat, opaque, square top bar on every monitor (theme in ../theme).
#   left:   NIXOS brand block (launcher) · workspace tabs (active = solid orange) · clipboard
#   center: clock (click: date, hover: calendar)
#   right:  now playing · mic/screenshare indicator · notifications · volume · tray · stay-awake · power
# Readouts are bracketed all-caps text instead of icons; modules are split by 1px rules.
let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) c;
  powermenu = pkgs.writeShellScriptBin "powermenu" ''
    choice=$(printf 'LOCK\nLOGOUT\nREBOOT\nSHUTDOWN' | rofi -dmenu -i -p POWER)
    case "$choice" in
      LOCK) loginctl lock-session ;;
      LOGOUT) hyprctl dispatch 'hl.dsp.exit()' ;;
      REBOOT) systemctl reboot ;;
      SHUTDOWN) systemctl poweroff ;;
    esac
  '';
  clipmenu = pkgs.writeShellScriptBin "clipmenu" ''
    cliphist list | rofi -dmenu -i -p CLIPBOARD | cliphist decode | wl-copy
  '';
  notif-status = pkgs.writeShellScriptBin "notif-status" ''
    if makoctl mode | grep -q do-not-disturb; then echo "NTF [OFF]"; else echo "NTF [ON]"; fi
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
      height = 30;

      modules-left = [ "custom/launcher" "hyprland/workspaces" "custom/clipboard" ];
      modules-center = [ "clock" ];
      modules-right = [ "mpris" "privacy" "custom/notification" "pulseaudio" "tray" "idle_inhibitor" "custom/power" ];

      "custom/launcher" = {
        format = "  NIXOS";
        tooltip = false;
        on-click = "rofi -show drun";
      };
      "hyprland/workspaces" = {
        all-outputs = false;
        format = "0{id}";
        on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
        on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
      };
      "custom/clipboard" = {
        format = "CLIP";
        tooltip-format = "clipboard history";
        on-click = "clipmenu";
      };

      clock = {
        format = "{:%H:%M:%S}";
        format-alt = "{:%Y.%m.%d  //  W%V}";
        interval = 1;
        tooltip-format = "<tt>{calendar}</tt>";
        calendar = {
          mode = "month";
          weeks-pos = "left";
          format = {
            today = "<span background='${c.orange}' color='${c.void}'><b>{}</b></span>";
            weeks = "<span color='${c.ash}'>W{}</span>";
            weekdays = "<span color='${c.ash}'>{}</span>";
            months = "<span color='${c.bone}'><b>{}</b></span>";
          };
        };
      };

      mpris = {
        format = "  {title} // {artist}";
        format-paused = "  {title} // {artist}";
        max-length = 44;
      };
      privacy = { icon-size = 14; };
      "custom/notification" = {
        exec = "notif-status";
        interval = 2;
        tooltip-format = "click: do not disturb";
        on-click = "makoctl mode -t do-not-disturb";
      };
      pulseaudio = {
        format = "VOL [{volume}%]";
        format-muted = "VOL [MUTE]";
        on-click = "pavucontrol";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        scroll-step = 5;
      };
      tray = { spacing = 8; icon-size = 15; };
      idle_inhibitor = {
        format = "{icon}";
        format-icons = { activated = "AWAKE"; deactivated = "IDLE"; };
        tooltip-format-activated = "staying awake";
        tooltip-format-deactivated = "screen locks when idle";
      };
      "custom/power" = {
        format = "PWR";
        tooltip = false;
        on-click = "powermenu";
      };
    };

    style = ''
      * {
        font-family: "${theme.font.ui}";
        font-size: 13px;
        letter-spacing: 1px;
        border: none;
        border-radius: 0;
        min-height: 0;
        box-shadow: none;
        text-shadow: none;
        background-image: none;
        transition: none;
      }

      window#waybar {
        background: ${c.void};
        color: ${c.bone};
        border-bottom: 2px solid ${c.edge};
      }

      /* brand block */
      #custom-launcher {
        background: ${c.bone};
        color: ${c.void};
        padding: 0 16px 0 12px;
        letter-spacing: 3px;
      }
      #custom-launcher:hover { background: ${c.orange}; }

      /* workspace tabs: flat, square, snap to solid orange */
      #workspaces button {
        padding: 0 12px;
        color: ${c.ash};
        background: transparent;
        border-right: 1px solid ${c.edge};
      }
      #workspaces button:hover { background: ${c.panel}; color: ${c.bone}; }
      #workspaces button.active { background: ${c.orange}; color: ${c.void}; }
      #workspaces button.urgent { background: ${c.red}; color: ${c.void}; }

      #custom-clipboard, #mpris, #privacy, #custom-notification,
      #pulseaudio, #tray, #idle_inhibitor {
        padding: 0 12px;
        border-left: 1px solid ${c.edge};
      }
      #custom-clipboard { border-left: none; color: ${c.ash}; }

      #custom-clipboard:hover, #custom-notification:hover,
      #pulseaudio:hover, #idle_inhibitor:hover { background: ${c.panel}; color: ${c.bone}; }

      #clock { color: ${c.bone}; letter-spacing: 3px; padding: 0 12px; }
      #mpris { color: ${c.dim}; }
      #mpris.paused { color: ${c.ash}; }
      #privacy { color: ${c.red}; }
      #pulseaudio.muted { color: ${c.ash}; }
      #idle_inhibitor { color: ${c.ash}; }
      #idle_inhibitor.activated { background: ${c.orange}; color: ${c.void}; }

      #custom-power {
        background: ${c.orange};
        color: ${c.void};
        padding: 0 14px;
        letter-spacing: 3px;
      }
      #custom-power:hover { background: ${c.red}; }

      tooltip {
        background: ${c.void};
        border: 1px solid ${c.orange};
      }
      tooltip label { color: ${c.bone}; }
    '';
  };
}
