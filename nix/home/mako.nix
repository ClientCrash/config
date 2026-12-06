{ config, pkgs, ... }:

# Notifications in the theme (../theme): square, opaque, app name as an orange
# tag above the summary. Critical ones invert to the orange "breach" look.
let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) c;
in
{
  services.mako = {
    enable = true;
    settings = {
      font = "${theme.font.ui} 11";
      background-color = c.void;
      text-color = c.bone;
      border-color = c.orange;
      border-size = 2;
      border-radius = 0;
      padding = "12,14";
      margin = "10";
      width = 380;
      progress-color = "over ${c.burnt}";
      default-timeout = 5000;
      format = "<span background='${c.orange}' foreground='${c.void}'> %a </span>\\n<b>%s</b>\\n%b";

      "urgency=low" = {
        border-color = c.edge;
      };
      "urgency=critical" = {
        background-color = c.orange;
        text-color = c.void;
        border-color = c.void;
        default-timeout = 0;
        format = "<span background='${c.void}' foreground='${c.red}'>  %a </span>\\n<b>%s</b>\\n%b";
      };
    };
  };
}
