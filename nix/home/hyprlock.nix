{ config, pkgs, ... }:

# Lockscreen: blurred desktop, a sleeping ASCII cat, big clock, minimal password field.
# Catppuccin Mocha colors. Lock manually with SUPER + ESCAPE (see hyprland.nix).
let
  font = "JetBrainsMono Nerd Font";
  # classic ASCII cat by Felix Lee; <br/> = line break in hyprlock labels
  cat = builtins.concatStringsSep "<br/>" [
    "      |\\      _,,,---,,_"
    "ZZZzz /,`.-'`'    -.  ;-;;,_"
    "     |,4-  ) )-,_. ,\\ (  `'-'"
    "    '---''(_/--'  `-'\\_)"
  ];
  main = "DP-1"; # center monitor; the widgets only show here, the others just blur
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
        path = "screenshot";
        blur_passes = 3;
        blur_size = 8;
        brightness = 0.45;
        vibrancy = 0.15;
      }];

      label = [
        {
          monitor = main;
          text = ''<span font_family="${font}">${cat}</span>'';
          color = "rgba(b4befeee)"; # lavender
          font_size = 13;
          position = "0, 230";
          halign = "center";
          valign = "center";
        }
        {
          monitor = main;
          text = "$TIME";
          color = "rgba(cdd6f4ff)";
          font_family = "${font} ExtraBold";
          font_size = 110;
          position = "0, 60";
          halign = "center";
          valign = "center";
        }
        {
          monitor = main;
          text = ''cmd[update:60000] date +"%A, %d %B"'';
          color = "rgba(a6adc8ff)";
          font_family = font;
          font_size = 16;
          position = "0, -30";
          halign = "center";
          valign = "center";
        }
        {
          monitor = main;
          text = "$USER@nixos";
          color = "rgba(6c7086ff)";
          font_family = font;
          font_size = 11;
          position = "0, 30";
          halign = "center";
          valign = "bottom";
        }
      ];

      input-field = [{
        monitor = main;
        size = "260, 44";
        position = "0, -110";
        halign = "center";
        valign = "center";
        outline_thickness = 2;
        rounding = 10;
        outer_color = "rgba(b4befe55)";
        inner_color = "rgba(1e1e2ecc)";
        font_color = "rgba(cdd6f4ff)";
        check_color = "rgba(f9e2afff)";
        fail_color = "rgba(f38ba8ff)";
        capslock_color = "rgba(fab387ff)";
        dots_size = 0.25;
        dots_spacing = 0.4;
        fade_on_empty = true;
        placeholder_text = ''<span foreground="##6c7086">password</span>'';
        fail_text = "nope";
        font_family = font;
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
