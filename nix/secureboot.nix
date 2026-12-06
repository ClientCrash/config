{ config, pkgs, lib, inputs, ... }:

# Secure Boot via lanzaboote (replaces systemd-boot with a signed one).
#
# Keys are generated on the first boot of this config (/var/lib/sbctl) and
# staged on the ESP; systemd-boot enrolls them into the firmware on the next
# boot, but only while the firmware is in "Setup Mode". Microsoft's keys are
# enrolled too, which keeps Windows bootable and the GPU's option ROM trusted.
#
# Once:
#   1. nixos-rebuild switch, reboot           (keys get created + staged)
#   2. firmware setup: Secure Boot -> "Reset to Setup Mode" / "Clear Secure Boot keys"
#   3. boot NixOS once                        (systemd-boot enrolls the keys)
#   4. firmware setup: enable Secure Boot
#   5. check: `bootctl status` -> "Secure Boot: enabled (user)"; `sudo sbctl verify`
# If Windows uses BitLocker, have the recovery key at hand before step 2.
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  environment.systemPackages = [ pkgs.sbctl ];

  boot.loader.systemd-boot.enable = lib.mkForce false;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 10;
    autoGenerateKeys.enable = true;
    autoEnrollKeys = {
      enable = true;
      includeMicrosoftKeys = true; # never drop these: dual boot + nvidia option ROM
    };
  };

  boot.loader.timeout = 30;

  system.activationScripts.windowsBootEntry = ''
    win=/run/windows-esp
    mkdir -p $win
    if ${pkgs.util-linux}/bin/mount -o ro /dev/disk/by-partuuid/3f820845-8878-4d16-b0c9-de9336948eb0 $win 2>/dev/null; then
      if [ -f $win/EFI/Microsoft/Boot/bootmgfw.efi ]; then
        mkdir -p /boot/EFI/Microsoft
        cp -rT $win/EFI/Microsoft /boot/EFI/Microsoft
      fi
      ${pkgs.util-linux}/bin/umount $win
    fi
    rmdir $win 2>/dev/null || true
  '';
}
