{ config, pkgs, ... }:

let
  theme = import ../theme { inherit pkgs; };
in
{
  imports = [
    ./fish.nix
    ./starship.nix
    ./nixvim.nix
    ./vscode.nix
    ./gtk.nix
    ./rofi.nix
    ./waybar.nix
    ./hyprland.nix
    ./hyprpaper.nix
    ./ghostty.nix
    ./mako.nix
    ./git.nix
    ./hyprlock.nix
    ./nixinstallcheck.nix
    ./fastfetch.nix
    ./aerc.nix
  ];

  home.username = "noah";
  home.homeDirectory = "/home/noah";
  programs.home-manager.enable = true;

  fonts.fontconfig.enable = true;

  services.network-manager-applet.enable = true;

  home.packages = with pkgs; [
    hyprshot
    stockfish
    hyprpaper
    rofi
    htop
    pfetch
    fastfetch
    noto-fonts-color-emoji
  ] ++ theme.fontPackages;

  home.stateVersion = "25.05";
}
