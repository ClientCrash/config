{ config, pkgs, ... }:

# Hyprland >= 0.55 reads a Lua config (hyprland.lua). Home Manager's `settings`
# translation produces invalid Lua for classic hyprlang-style values, so the
# config is written by hand in extraConfig. Home Manager still adds the systemd
# session startup/shutdown hooks around it.
# API reference: share/hypr/stubs/hl.meta.lua in the hyprland package.
let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) rgba;
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # Hyprland itself is installed by programs.hyprland in configuration.nix
    package = null;
    portalPackage = null;

    extraConfig = ''
      ---- MONITORS ----
      -- same layout as on Windows: Samsung (HDMI) left, MSI 144 Hz center, Huawei right.
      -- If DP-1/DP-2 turn out swapped, check `hyprctl monitors` and swap the two names.
      hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60",  position = "0x0",    scale = 1 })
      hl.monitor({ output = "DP-1",     mode = "1920x1080@144", position = "1920x0", scale = 1 })
      hl.monitor({ output = "DP-2",     mode = "1920x1080@60",  position = "3840x0", scale = 1 })
      hl.monitor({ output = "",         mode = "preferred",     position = "auto",   scale = 1 }) -- fallback

      -- 1 = center (main), 2 = left, 3 = right
      hl.workspace_rule({ workspace = "1", monitor = "DP-1",     default = true })
      hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1", default = true })
      hl.workspace_rule({ workspace = "3", monitor = "DP-2",     default = true })

      ---- ENVIRONMENT ----
      hl.env("XCURSOR_THEME", "${config.home.pointerCursor.name}")
      hl.env("XCURSOR_SIZE", "${toString config.home.pointerCursor.size}")
      hl.env("LIBVA_DRIVER_NAME", "nvidia")
      hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
      hl.env("NVD_BACKEND", "direct")

      ---- LOOK AND FEEL ----
      -- theme (../theme): opaque, square, one orange accent. No blur, no
      -- shadows, no fades; things slam into place on a steep deceleration curve.
      hl.config({
        general = {
          gaps_in = 4,
          gaps_out = 8,
          border_size = 2,
          col = {
            active_border = "${rgba.orange}",
            inactive_border = "${rgba.edge}",
          },
        },
        -- rounding already defaults to 0. Don't set decoration.rounding or any
        -- decoration.blur.* here: on 0.57 they rebuild the blur buffers before the
        -- monitors exist and Hyprland aborts at startup (safe mode). Blur is
        -- switched off per window by the "no-blur" rule below instead.
        decoration = {
          shadow = { enabled = false },
        },
        animations = { enabled = true },
        input = {
          kb_layout = "us",
          kb_variant = "altgr-intl",
          -- like Windows with "Enhance pointer precision" off: no acceleration, 1:1 movement
          accel_profile = "flat",
          sensitivity = 0.0,
        },
        cursor = {
          no_hardware_cursors = true,
        },
        misc = {
          disable_hyprland_logo = true,
          disable_splash_rendering = true,
          background_color = "${rgba.void}",
        },
      })

      hl.window_rule({ name = "no-blur", match = { class = ".*" }, no_blur = true })

      hl.curve("snap", { type = "bezier", points = { {0.05, 0.95}, {0.1, 1.0} } })
      hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "snap" })
      hl.animation({ leaf = "windowsIn", enabled = true, speed = 1.8, bezier = "snap", style = "slide" })
      hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.2, bezier = "snap", style = "slide" })
      hl.animation({ leaf = "windowsMove", enabled = true, speed = 1.5, bezier = "snap" })
      hl.animation({ leaf = "layers", enabled = true, speed = 1.2, bezier = "snap", style = "slide" })
      hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "snap", style = "slide" })
      hl.animation({ leaf = "fade", enabled = false })
      hl.animation({ leaf = "border", enabled = false })
      hl.animation({ leaf = "borderangle", enabled = false })

      ---- AUTOSTART ----
      hl.on("hyprland.start", function()
        -- auto-login (greetd): lock right away, so the password is typed into hyprlock
        hl.exec_cmd("hyprlock")
        hl.exec_cmd("hyprpaper")
        hl.exec_cmd("thunar --daemon")
        hl.exec_cmd("lxqt-policykit-agent")
        -- left: Discord, right: Helium, center: a terminal showing fastfetch
        hl.exec_cmd("discord", { workspace = "2 silent" })
        hl.exec_cmd("helium", { workspace = "3 silent" })
        hl.exec_cmd("ghostty -e fish -C fastfetch", { workspace = "1" }) -- system readout once at login
      end)

      -- Discord's real window comes from a child process, so pin it by class as well
      hl.window_rule({
        name = "discord-left",
        match = { class = "^(discord)$" },
        workspace = "2 silent",
      })

      ---- KEYBINDINGS ----
      local mod = "SUPER"

      hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd("ghostty"))
      hl.bind(mod .. " + Q", hl.dsp.window.close())
      hl.bind(mod .. " + E", hl.dsp.exec_cmd("thunar"))
      hl.bind(mod .. " + D", hl.dsp.exec_cmd("rofi -show drun"))
      hl.bind(mod .. " + SPACE", hl.dsp.exec_cmd("rofi -show drun")) -- Spotlight-style
      hl.bind(mod .. " + ESCAPE", hl.dsp.exec_cmd("loginctl lock-session")) -- lock (hypridle runs hyprlock)
      hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
      hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mod .. " + SHIFT + R", hl.dsp.reload_config())
      hl.bind(mod .. " + M", hl.dsp.exit())
      hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots"))
      hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots"))

      -- vim-style focus / move
      local dirs = { H = "left", L = "right", K = "up", J = "down" }
      for key, dir in pairs(dirs) do
        hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
        hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
      end

      for i = 1, 9 do
        hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
        hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
      end

      hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

      -- media / volume keys
      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
      hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
      hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
      hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

      hl.bind("code:201", hl.dsp.global("discord:discord-toggle-deafen"))
    '';
  };
}
