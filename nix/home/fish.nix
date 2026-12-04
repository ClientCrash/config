{ config, pkgs, ... }:

{
  # audio visualizer in the terminal: run `cava` (q quits), Catppuccin gradient like the screenshot
  programs.cava = {
    enable = true;
    settings = {
      general = { bar_width = 2; bar_spacing = 1; };
      color = {
        gradient = 1;
        gradient_count = 3;
        gradient_color_1 = "'#94e2d5'"; # teal
        gradient_color_2 = "'#89b4fa'"; # blue
        gradient_color_3 = "'#cba6f7'"; # mauve
      };
    };
  };

  programs.fish = {
    enable = true;
    shellAliases = {
      ll = "ls -alF";
      update = "sudo nixos-rebuild switch --flake ~/dev/config/nix#nixos";
      clock = "tty-clock -c -C 2 -f '%F'"; # big centered green clock + date (q quits)
    };
    interactiveShellInit = ''
      set -g fish_greeting
    '';
  };
}
