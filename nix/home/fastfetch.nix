{ config, pkgs, ... }:

# fastfetch readout (runs once in the startup terminal, see hyprland.nix):
# NixOS logo in bone + orange, all-caps keys in orange.
# Colors are ANSI indices, which the terminal palette maps to the theme:
# 91 = orange, 97 = bone, 90 = ash.
{
  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        source = "nixos";
        color = { "1" = "97"; "2" = "91"; };
        padding = { top = 1; right = 4; };
      };
      display = {
        separator = "  ";
        color = { keys = "91"; title = "97"; };
        key.width = 10;
      };
      modules = [
        { type = "title"; format = "{user-name}@{host-name}"; }
        { type = "custom"; format = "{#90}──────────────────────────────"; }
        { type = "os"; key = "OS"; }
        { type = "kernel"; key = "KERNEL"; }
        { type = "uptime"; key = "UPTIME"; }
        { type = "packages"; key = "PKGS"; }
        { type = "wm"; key = "WM"; }
        { type = "terminal"; key = "TERM"; }
        { type = "shell"; key = "SHELL"; }
        { type = "cpu"; key = "CPU"; }
        { type = "gpu"; key = "GPU"; }
        { type = "memory"; key = "MEM"; }
        { type = "disk"; key = "DISK"; folders = "/"; }
        {
          type = "command";
          key = "SECBOOT";
          text = "bootctl status 2>/dev/null | awk -F': *' '/Secure Boot/ {print toupper($2); exit}'";
        }
        "break"
        { type = "colors"; symbol = "block"; }
      ];
    };
  };
}
