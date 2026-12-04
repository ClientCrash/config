{ config, pkgs, ... }:

{
  services.mako = {
    enable = true;
    settings = {
      background-color = "#1e1e2e";
      text-color = "#cdd6f4";
      border-color = "#b4befe";
      progress-color = "over #313244";
      border-radius = 8;
      default-timeout = 5000;
      font = "JetBrainsMono Nerd Font 10";
    };
  };
}
