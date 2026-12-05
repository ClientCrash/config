{ config, pkgs, ... }:

# Terminal: Ghostty (replaced kitty)
{
  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      theme = "Catppuccin Mocha";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      background-opacity = 0.8;
      window-padding-x = 8;
      window-padding-y = 8;
      window-decoration = false; # Hyprland draws the borders
      confirm-close-surface = false;
      keybind = [ "ctrl+enter=unbind" ];
    };
  };
}
