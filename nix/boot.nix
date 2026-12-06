{ config, pkgs, lib, ... }:

# Boot look (theme in ./theme): instead of raw kernel spam, plymouth draws a
# live log of every systemd unit as it starts (left) next to the NixOS mark,
# then switches to a split-screen unlock form for the LUKS passphrase.
#
# Test without rebooting (from a TTY, not inside Hyprland):
#   sudo plymouthd --debug --tty=$(tty) && sudo plymouth show-splash
#   sudo plymouth ask-for-password      # shows the unlock screen
#   sudo plymouth quit
let
  theme = import ./theme { inherit pkgs; };
in
{
  boot.plymouth = {
    enable = true;
    theme = "cosm";
    themePackages = [ (theme.plymouth { kernel = config.boot.kernelPackages.kernel.version; }) ];
    font = theme.uiFontFile; # the one font plymouth gets in the initrd, used for the live log
  };

  # stage 1 runs systemd (the only option on current NixOS), so plymouth gets
  # per-unit status updates for the live log and asks for the LUKS passphrase.

  # keep kernel text off the screen; the splash shows the unit log instead.
  # Press ESC during boot to drop to the raw console log.
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "udev.log_level=3"
    "rd.udev.log_level=3"
    "systemd.show_status=auto"
    # draw on the firmware framebuffer: the nvidia driver only loads after
    # the disk is unlocked, so this is the only display in the initrd
    "plymouth.use-simpledrm=1"
  ];

  # TTY colors (console, tuigreet) in the same palette
  console.colors = with theme.hex; [
    void red green amber steel burnt teal dim
    edge orange "C5E0B4" "FFCC66" "A9C2D6" "FF8A50" "C0DCD6" bone
  ];
}
