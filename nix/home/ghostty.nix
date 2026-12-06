{ config, pkgs, ... }:

# Terminal: Ghostty (replaced kitty), in the theme palette (../theme).
# Opaque on purpose; the CRT shader adds faint scanlines, RGB fringing and
# phosphor bloom. Drop `custom-shader` if it ever costs too much.
let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) c;
in
{
  xdg.configFile."ghostty/shaders/crt.glsl".source = ./ghostty-crt.glsl;
  xdg.configFile."ghostty/themes/cosm".text = ''
    background = ${c.void}
    foreground = ${c.bone}
    cursor-color = ${c.orange}
    cursor-text = ${c.void}
    selection-background = ${c.orange}
    selection-foreground = ${c.void}
    palette = 0=${c.void}
    palette = 1=${c.red}
    palette = 2=${c.green}
    palette = 3=${c.amber}
    palette = 4=${c.steel}
    palette = 5=${c.burnt}
    palette = 6=${c.teal}
    palette = 7=${c.dim}
    palette = 8=${c.ash}
    palette = 9=${c.orange}
    palette = 10=#C5E0B4
    palette = 11=#FFCC66
    palette = 12=#A9C2D6
    palette = 13=#FF8A50
    palette = 14=#C0DCD6
    palette = 15=${c.bone}
  '';

  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      theme = "cosm";
      font-family = theme.font.mono;
      font-size = 12;
      background-opacity = 1.0;
      cursor-style = "block";
      cursor-style-blink = false;
      custom-shader = "${config.xdg.configHome}/ghostty/shaders/crt.glsl";
      window-padding-x = 12;
      window-padding-y = 10;
      window-padding-color = "extend";
      window-decoration = false; # Hyprland draws the borders
      confirm-close-surface = false;
      keybind = [ "ctrl+enter=unbind" ];
    };
  };
}
