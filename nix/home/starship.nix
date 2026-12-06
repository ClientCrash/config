{ config, pkgs, ... }:

# Prompt in the theme (../theme): user as an orange tag, path in bone,
# git in ash, an orange chevron that turns red after a failed command.
let
  theme = import ../theme { inherit pkgs; };
in
{
  programs.starship = {
    enable = true;
    settings = {
      format = "$username$directory$git_branch$git_status$character";
      add_newline = false;

      palette = "cosm";
      palettes.cosm = theme.c;

      username = {
        show_always = true;
        style_user = "bg:orange fg:void bold";
        style_root = "bg:red fg:void bold";
        format = "[ $user ]($style) ";
      };

      directory = {
        style = "bold bone";
        read_only = " RO";
        read_only_style = "red";
        truncation_symbol = "…/";
      };

      git_branch = {
        symbol = " ";
        style = "ash";
        format = "[$symbol$branch]($style) ";
      };

      git_status = {
        format = "([\\[$all_status$ahead_behind\\]]($style) )";
        style = "orange";
      };

      character = {
        success_symbol = "[>](bold orange)";
        error_symbol = "[>](bold red)";
      };
    };
  };
}
