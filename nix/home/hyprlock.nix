{ config, pkgs, ... }:

# Lockscreen in the theme (../theme), same layout as the disk unlock screen at
# boot: a 50/50 split, black half with ticker, crosshair and a giant rotated
# NIXOS, orange half with the USER / PASSPHRASE / NODE form. The form only
# shows on the main monitor; the others get the split.
# Fixed pieces are the bitmaps rendered for the boot screen, so both match.
# Coordinates are for 1920x1080, anchored bottom-left (y grows upwards).
# Lock manually with SUPER + ESCAPE (see hyprland.nix).
let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) rgba;
  img = name: "${theme.assets}/plymouth/${name}.png";
  main = "DP-1"; # center monitor

  # form column (matches cosm.script: FX = 960 + 0.09 * 1920, rows 112px apart)
  fx = 1133;
  row = k: 719 - 112 * k; # pill bottom edge; the 50px field sits right under it
  field = k: row k - 50;

  piece = { name, size, x, y, monitor ? main }: {
    inherit monitor size;
    path = img name;
    position = "${toString x}, ${toString y}";
    halign = "left";
    valign = "bottom";
    rounding = 0;
    border_size = 0;
  };
  box = { color, w, h, x, y, monitor ? main }: {
    inherit monitor color;
    size = "${toString w}, ${toString h}";
    position = "${toString x}, ${toString y}";
    halign = "left";
    valign = "bottom";
    rounding = 0;
    border_size = 0;
  };
in
{
  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };

      background = [{
        monitor = "";
        color = rgba.void;
      }];

      shape = [
        # orange half, every monitor
        { monitor = ""; size = "50%, 100%"; color = rgba.orange; rounding = 0; border_size = 0;
          position = "0, 0"; halign = "right"; valign = "center"; }
        # crosshair in the black half
        (box { monitor = ""; color = rgba.bone; w = 44; h = 1; x = 458; y = 540; })
        (box { monitor = ""; color = rgba.bone; w = 1; h = 44; x = 480; y = 518; })
        # field backgrounds
        (box { color = rgba.burnt; w = 560; h = 50; x = fx; y = field 0; })
        (box { color = rgba.burnt; w = 560; h = 50; x = fx; y = field 2; })
      ];

      image = [
        (piece { monitor = ""; name = "vtitle"; size = 248; x = 706; y = 0; })
        (piece { monitor = ""; name = "ticker"; size = 22; x = 22; y = 51; })
        (piece { name = "pill-user"; size = 31; x = fx; y = row 0; })
        (piece { name = "val-user"; size = 18; x = fx + 18; y = field 0 + 16; })
        (piece { name = "pill-pass"; size = 31; x = fx; y = row 1; })
        (piece { name = "pill-node"; size = 31; x = fx; y = row 2; })
        (piece { name = "bar-unlock"; size = 50; x = fx; y = 350; })
        (piece { name = "footer"; size = 14; x = 1575; y = 22; })
      ];

      label = [
        {
          monitor = main;
          text = "$TIME";
          color = rgba.bone;
          font_family = "${theme.font.display} ExtraBold";
          font_size = 72;
          position = "80, -50";
          halign = "left";
          valign = "top";
        }
        {
          monitor = main;
          text = ''cmd[update:60000] date +"%Y.%m.%d  //  %A" | tr a-z A-Z'';
          color = rgba.ash;
          font_family = theme.font.ui;
          font_size = 14;
          position = "84, -160";
          halign = "left";
          valign = "top";
        }
        {
          monitor = main;
          text = "SESSION LOCKED";
          color = rgba.orange;
          font_family = theme.font.ui;
          font_size = 14;
          position = "84, -190";
          halign = "left";
          valign = "top";
        }
        {
          # NODE readout: host + uptime
          monitor = main;
          text = ''cmd[update:60000] echo "${theme.hostName} // $(uptime -p)" | tr a-z A-Z'';
          color = rgba.bone;
          font_family = theme.font.ui;
          font_size = 15;
          position = "${toString (fx + 18)}, ${toString (field 2 + 14)}";
          halign = "left";
          valign = "bottom";
        }
      ];

      input-field = [{
        monitor = main;
        size = "560, 50";
        position = "${toString fx}, ${toString (field 1)}";
        halign = "left";
        valign = "bottom";
        rounding = 0;
        outline_thickness = 3;
        outer_color = rgba.burnt;
        inner_color = rgba.burnt;
        font_color = rgba.bone;
        check_color = rgba.bone;
        fail_color = rgba.red;
        capslock_color = rgba.amber;
        dots_rounding = 0;
        dots_size = 0.4;
        dots_spacing = 0.35;
        dots_center = false;
        fade_on_empty = false;
        placeholder_text = ''<span foreground="##EBECE8">AWAITING INPUT_</span>'';
        fail_text = "ACCESS DENIED  [$ATTEMPTS]";
        font_family = theme.font.ui;
      }];
    };
  };

  # lock after 10 min idle, screens off after 15, always lock before suspend
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
      };
      listener = [
        { timeout = 600; on-timeout = "loginctl lock-session"; }
        {
          timeout = 900;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
      ];
    };
  };
}
