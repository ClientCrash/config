{ config, pkgs, ... }:

let
  theme = import ../theme { inherit pkgs; };
  h = theme.hex;
in
{
  # audio visualizer in the terminal: run `cava` (q quits), dark-to-orange bars
  programs.cava = {
    enable = true;
    settings = {
      general = { bar_width = 2; bar_spacing = 1; };
      color = {
        gradient = 1;
        gradient_count = 3;
        gradient_color_1 = "'#${h.edge}'";
        gradient_color_2 = "'#${h.burnt}'";
        gradient_color_3 = "'#${h.orange}'";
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

      # syntax colors (theme palette)
      set -g fish_color_command ${h.bone}
      set -g fish_color_keyword ${h.orange}
      set -g fish_color_param ${h.dim}
      set -g fish_color_option ${h.dim}
      set -g fish_color_quote ${h.green}
      set -g fish_color_redirection ${h.orange}
      set -g fish_color_end ${h.orange}
      set -g fish_color_operator ${h.orange}
      set -g fish_color_escape ${h.amber}
      set -g fish_color_error ${h.red}
      set -g fish_color_comment ${h.ash}
      set -g fish_color_autosuggestion 555555
      set -g fish_color_valid_path --underline
      set -g fish_color_selection --background=${h.orange} ${h.void}
      set -g fish_color_search_match --background=${h.edge}
      set -g fish_pager_color_prefix ${h.orange}
      set -g fish_pager_color_completion ${h.bone}
      set -g fish_pager_color_description ${h.ash}
      set -g fish_pager_color_selected_background --background=${h.orange}
      set -g fish_pager_color_selected_prefix ${h.void}
      set -g fish_pager_color_selected_completion ${h.void}
      set -g fish_pager_color_selected_description ${h.void}
    '';
  };
}
