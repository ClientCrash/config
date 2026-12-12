{ config, pkgs, inputs, ... }:

{
  imports = [ ./hardware-configuration.nix ./boot.nix ./secureboot.nix ];

  nixpkgs.config.allowUnfree = true;

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # bootloader: lanzaboote (signed systemd-boot), see secureboot.nix
  # false only for the first install from WSL (no access to UEFI variables there);
  # set back to true after the first boot and rebuild, so systemd-boot registers its boot entry
  boot.loader.efi.canTouchEfiVariables = false;

  # boot splash, unit log and LUKS unlock screen: see boot.nix

  # merged with the generated root mount in hardware-configuration.nix
  fileSystems."/".options = [ "compress=zstd" "noatime" ];
  zramSwap.enable = true;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Berlin";
  # Windows keeps the hardware clock in local time; without this the clock is off after switching OS
  time.hardwareClockInLocalTime = true;
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  users.users.noah = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "docker" ];
    initialPassword = "changeme";
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN/OJORj/JLlxWRoLnRw25wVIk2s/k9l+dDq2rMATuf9 noaht@Desktop"
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    modesetting.enable = true;
    open = true;
    powerManagement.enable = true;
  };

  services.xserver = {
    enable = true;
    videoDrivers = [ "nvidia" ];
  };
  # No GDM: boot straight into Hyprland, which immediately shows hyprlock (see home/hyprland.nix).
  # The disk is LUKS-encrypted, so the boot passphrase + hyprlock protect the session.
  # After logging out, tuigreet (a simple text login) starts Hyprland again.
  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "${config.programs.hyprland.package}/bin/start-hyprland";
        user = "noah";
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd ${config.programs.hyprland.package}/bin/start-hyprland";
        user = "greeter";
      };
    };
  };

  programs.hyprland.enable = true;
  programs.hyprlock.enable = true; # PAM entry for the lockscreen (config in home/hyprlock.nix)

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  security.polkit.enable = true;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    GBM_BACKEND = "nvidia-drm";
    __GL_GSYNC_ALLOWED = "0";
    __GL_VRR_ALLOWED = "0";
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    # HyperX Cloud III S Wireless: always the preferred output + mic when it is on
    wireplumber.extraConfig."51-hyperx-preferred" = {
      "monitor.alsa.rules" = [{
        matches = [ { "node.description" = "~.*HyperX.*"; } ];
        actions.update-props = {
          "priority.session" = 2000;
          "priority.driver" = 2000;
        };
      }];
    };
  };

  # media codecs for GTK/GStreamer apps (ffmpeg-based players bring their own)
  environment.sessionVariables.GST_PLUGIN_SYSTEM_PATH_1_0 = with pkgs.gst_all_1;
    pkgs.lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
      gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav
    ];

  # NAS: same share as the "ARCHIVE" network location on Windows.
  # Mounted on first access, so boot doesn't hang when the NAS is off.
  # Credentials live outside the repo in /etc/nixos/smb-secrets (root-only, mode 600):
  #   username=noah
  #   password=...
  fileSystems."/mnt/archive" = {
    device = "//tower.local/ARCHIVE";
    fsType = "cifs";
    options = [
      "credentials=/etc/nixos/smb-secrets" "uid=1000" "gid=100"
      "noauto" "nofail" "x-systemd.automount"
      "x-systemd.idle-timeout=600" "x-systemd.mount-timeout=10s"
    ];
  };
  services.avahi = {
    enable = true;
    nssmdns4 = true; # resolve *.local names like tower.local
  };

  services.flatpak.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  virtualisation.docker.enable = true;

  programs.fish.enable = true;
  programs.git.enable = true;
  programs.helium.enable = true;
  xdg.mime.defaultApplications = {
    "text/html" = "helium.desktop";
    "application/xhtml+xml" = "helium.desktop";
    "x-scheme-handler/http" = "helium.desktop";
    "x-scheme-handler/https" = "helium.desktop";
    "x-scheme-handler/about" = "helium.desktop";
    "x-scheme-handler/unknown" = "helium.desktop";
  };
  environment.sessionVariables.BROWSER = "helium";
  environment.sessionVariables.PKG_CONFIG_PATH = "/run/current-system/sw/lib/pkgconfig:/run/current-system/sw/share/pkgconfig";
  programs.thunar.enable = true;
  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "noah" ];
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    libx11
    libxext
    libxrandr
    libxcursor
    libxxf86vm
    libxi
    libxinerama
    libxrender
    libxtst
    libGL
    alsa-lib
    openal
    freetype
    fontconfig
    libpng
    libjpeg_turbo
    zlib
    dbus
    dbus-glib
    libvorbis
  ];

  environment.systemPackages = with pkgs; [
    wget curl vim jq yq-go

    # everyday CLI
    ripgrep fd bat eza fzf zoxide tree file lsof
    btop nvtop ncdu duf tealdeer
    unzip zip p7zip rsync tmux
    gh glab git-lfs
    terraform awscli2 google-cloud-sdk azure-cli
    wrangler flarectl
    ffmpeg yt-dlp
    wl-clipboard
    pciutils usbutils

    # network
    netcat-openbsd socat nmap openssl
    dnsutils whois traceroute mtr iperf3
    speedtest-cli httpie
    ddgr # DuckDuckGo from the terminal
    gcc clang gnumake cmake gdb pkg-config raylib
    rustc cargo rustfmt clippy rust-analyzer
    go nodejs jdk25 gradle
    uv
    (python3.withPackages (ps: with ps; [
      numpy scipy pandas matplotlib scikit-learn
      requests pillow tqdm ipython jupyter
      # PyTorch is not installed globally: nixpkgs builds it from source with CUDA (hours).
      # Per project instead: `uv venv && uv pip install torch torchvision`
      # (official wheels bundle CUDA and run thanks to programs.nix-ld)
    ]))
    # OpenAsar: stock Discord fails with "Cannot find module discord_desktop_core"
    (discord.override { withOpenASAR = true; })
    spotify
    signal-desktop
    zapzap # WhatsApp (there is no official Linux app; this wraps WhatsApp Web)
    vlc mpv
    # Chrome only for DRM/Widevine content (Netflix etc.); Helium stays the default browser
    google-chrome
    jetbrains-toolbox atlauncher
    lxqt.lxqt-policykit
    tty-clock cbonsai
    claude-code codex omp # omp = oh-my-pi
    inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # the desktop uses its own theme now (./theme); keep catppuccin from
  # restyling the TTY or plymouth behind its back
  catppuccin.enable = false;
  catppuccin.autoEnable = false;
  catppuccin.flavor = "mocha";

  system.stateVersion = "25.05";
}
