{ config, pkgs, ... }:

{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "Client";
        email = "client@clientcrash.com";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  # NAS in the Thunar / GTK file chooser sidebar, like the network location on Windows
  gtk.gtk3.bookmarks = [ "file:///mnt/archive ARCHIVE" ];
}
