{ config, pkgs, ... }:

{
  programs.starship = {
    enable = true;
    settings = {
      format = "$username$directory$git_branch$git_status$character";
      add_newline = false;

      palette = "catppuccin_mocha";
      palettes.catppuccin_mocha = {
        rosewater = "#f5e0dc";
        flamingo = "#f2cdcd";
        pink = "#f5c2e7";
        mauve = "#cba6f7";
        red = "#f38ba8";
        maroon = "#eba0ac";
        peach = "#fab387";
        yellow = "#f9e2af";
        green = "#a6e3a1";
        teal = "#94e2d5";
        sky = "#89dceb";
        sapphire = "#74c7ec";
        blue = "#89b4fa";
        lavender = "#b4befe";
        text = "#cdd6f4";
        overlay0 = "#6c7086";
        surface0 = "#313244";
        base = "#1e1e2e";
      };

      username = {
        show_always = true;
        style_user = "rosewater bold";
        style_root = "red bold";
        format = "[$user]($style) ";
      };

      directory = {
        style = "bold lavender";
        read_only = " ";
        read_only_style = "peach";
      };

      git_branch = {
        symbol = " ";
        style = "peach";
        format = "[$symbol$branch]($style) ";
      };

      git_status = {
        format = "([$all_status$ahead_behind]($style) )";
        style = "maroon";
      };

      character = {
        success_symbol = "[➜](green)";
        error_symbol = "[➜](red)";
      };
    };
  };
}
