{ pkgs, ... }:

# `nixinstallcheck`: first-boot setup + a few sanity checks. Run it until everything is green.
#   1. login password (still "changeme"?)  -> passwd
#   2. disk passphrase (still the temp one?) -> cryptsetup luksChangeKey
#   3. NAS login                             -> /etc/nixos/smb-secrets
# plus: boot entry, GPU/CUDA, monitor layout, internet, default browser.
let
  nixinstallcheck = pkgs.writeShellApplication {
    name = "nixinstallcheck";
    runtimeInputs = with pkgs; [ coreutils gnugrep jq iputils systemd efibootmgr cryptsetup perl util-linux xdg-utils ];
    bashOptions = [ "nounset" "pipefail" ];
    text = ''
      LUKS_DEV=/dev/disk/by-uuid/2f36fa3b-19af-49ca-976a-ac63dba91837
      fail=0
      g=$'\e[32m' y=$'\e[33m' r=$'\e[31m' b=$'\e[1m' d=$'\e[2m' n=$'\e[0m'

      ok()  { printf '  %s✔%s %s\n' "$g" "$n" "$1"; }
      wrn() { printf '  %s!%s %s\n' "$y" "$n" "$1"; [ -n "''${2:-}" ] && printf '    %s→ %s%s\n' "$d" "$2" "$n"; true; }
      bad() { printf '  %s✘%s %s\n' "$r" "$n" "$1"; [ -n "''${2:-}" ] && printf '    %s→ %s%s\n' "$d" "$2" "$n"; fail=$((fail + 1)); }
      ask() { local a; read -r -p "    $1 [Y/n] " a; [[ ! "$a" =~ ^[nN] ]]; }

      printf '%snixinstallcheck%s\n\n%sSetup%s\n' "$b" "$n" "$b" "$n"

      # 1. login password
      shadow=$(sudo getent shadow "$(id -un)" | cut -d: -f2)
      if [ "$(perl -e 'print crypt($ARGV[0], $ARGV[1])' changeme "$shadow")" = "$shadow" ]; then
        if ask "Login password is still 'changeme'. Change it now?" && passwd; then ok "login password changed"
        else bad "login password is still 'changeme'" "passwd"; fi
      else ok "login password set"; fi

      # 2. disk encryption passphrase
      if printf 'amogus' | sudo cryptsetup open --test-passphrase --key-file=- "$LUKS_DEV" 2>/dev/null; then
        echo "    (asks for the old passphrase 'amogus', then the new one twice)"
        if ask "Disk passphrase is still the temporary one. Change it now?" && sudo cryptsetup luksChangeKey "$LUKS_DEV"; then
          ok "disk passphrase changed"
        else bad "disk passphrase is still the temporary one" "sudo cryptsetup luksChangeKey $LUKS_DEV"; fi
      else ok "disk passphrase set"; fi

      # 3. NAS login
      nas_login() {
        local user pw
        read -r -p "    NAS username [noah]: " user
        read -r -s -p "    NAS password: " pw; echo
        printf 'username=%s\npassword=%s\n' "''${user:-noah}" "$pw" \
          | sudo install -D -m600 -o root -g root /dev/stdin /etc/nixos/smb-secrets
        sudo umount /mnt/archive 2>/dev/null || true
      }
      nas_ok() { timeout 15 ls /mnt/archive >/dev/null 2>&1; }
      if ! nas_ok && ask "NAS (tower) not reachable with the saved login. Enter the login now?"; then nas_login; fi
      if nas_ok; then ok "NAS mounted at /mnt/archive"
      else bad "NAS not mounted" "is tower on? journalctl -u mnt-archive.mount"; fi

      printf '\n%sChecks%s\n' "$b" "$n"

      if efibootmgr 2>/dev/null | grep -qi 'Linux Boot Manager'; then ok "UEFI boot entry"
      else wrn "no own UEFI boot entry yet" "set boot.loader.efi.canTouchEfiVariables = true, then update"; fi

      if nvidia-smi 2>/dev/null | grep -q 'CUDA Version'; then ok "RTX 3060 + CUDA ($(nvidia-smi | grep -o 'CUDA Version: [0-9.]*'))"
      else bad "NVIDIA driver / CUDA not working" "journalctl -b | grep -i nvidia"; fi

      if [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        center=$(hyprctl monitors -j | jq -r '.[] | select(.x == 1920) | "\(.name) \(.model) \(.refreshRate | floor)Hz"')
        if [[ "$center" == *G241*14[34]Hz ]]; then ok "monitors: MSI 144 Hz in the middle"
        else bad "monitor layout wrong (middle: '$center')" "swap DP-1 and DP-2 in home/hyprland.nix"; fi
      else wrn "not inside Hyprland, monitor check skipped"; fi

      if ping -c1 -W2 1.1.1.1 >/dev/null 2>&1; then ok "internet"; else bad "no internet"; fi

      if [ "$(xdg-mime query default x-scheme-handler/https)" = helium.desktop ]; then ok "Helium is the default browser"
      else bad "Helium is not the default browser" "xdg-mime default helium.desktop x-scheme-handler/https"; fi

      echo
      if [ "$fail" -eq 0 ]; then printf '%sall good%s\n' "$g" "$n"; else printf '%s%d problem(s)%s – fix and run nixinstallcheck again\n' "$r" "$fail" "$n"; exit 1; fi
    '';
  };
in
{
  home.packages = [ nixinstallcheck ];
}
