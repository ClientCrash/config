{ config, pkgs, ... }:

# GTK apps (Thunar, pickers, pavucontrol) in the theme (../theme):
# adw-gtk3 as a neutral base, recolored through its named colors, corners squared.
let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) c;
  css = ''
    @define-color accent_color ${c.orange};
    @define-color accent_bg_color ${c.orange};
    @define-color accent_fg_color ${c.void};
    @define-color destructive_color ${c.red};
    @define-color destructive_bg_color ${c.red};
    @define-color window_bg_color ${c.void};
    @define-color window_fg_color ${c.bone};
    @define-color view_bg_color ${c.void};
    @define-color view_fg_color ${c.bone};
    @define-color headerbar_bg_color ${c.panel};
    @define-color headerbar_fg_color ${c.bone};
    @define-color headerbar_border_color ${c.edge};
    @define-color sidebar_bg_color ${c.void};
    @define-color sidebar_fg_color ${c.bone};
    @define-color card_bg_color ${c.panel};
    @define-color card_fg_color ${c.bone};
    @define-color popover_bg_color ${c.panel};
    @define-color popover_fg_color ${c.bone};
    @define-color dialog_bg_color ${c.panel};
    @define-color dialog_fg_color ${c.bone};
    @define-color borders ${c.edge};

    * { border-radius: 0; }
  '';
in
{
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    gtk4.theme = null; # libadwaita apps take the colors from gtk4.extraCss
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme.override { color = "deeporange"; };
    };
    font = {
      name = theme.font.ui;
      size = 10;
    };
    gtk3.extraCss = css;
    gtk4.extraCss = css;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    accent-color = "orange";
  };

  # sharp, black, no rounded tail
  home.pointerCursor = {
    enable = true;
    name = "Bibata-Original-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };
}
