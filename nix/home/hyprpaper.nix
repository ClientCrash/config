{ config, pkgs, ... }:

{
  xdg.configFile."hypr/hyprpaper.conf".text = ''
    splash = false

    wallpaper {
      monitor = HDMI-A-1
      path = /home/noah/Downloads/background.png
      fit_mode = cover
    }

    wallpaper {
      monitor = DP-1
      path = /home/noah/Downloads/background.png
      fit_mode = cover
    }

    wallpaper {
      monitor = DP-2
      path = /home/noah/Downloads/background.png
      fit_mode = cover
    }
  '';
}
