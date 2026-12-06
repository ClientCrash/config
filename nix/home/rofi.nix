{ config, pkgs, ... }:

# Launcher (rofi) in the theme (../theme): a square opaque box, an orange tag
# as the prompt, and the selected row filled solid orange edge to edge.
let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) c;
in
{
  xdg.configFile."rofi/themes/cosm.rasi".text = ''
    * {
      void: ${c.void};
      panel: ${c.panel};
      edge: ${c.edge};
      bone: ${c.bone};
      ash: ${c.ash};
      orange: ${c.orange};

      font: "${theme.font.ui} 13";
      background-color: transparent;
      text-color: @bone;
      border-color: @edge;
      spacing: 0;
      margin: 0;
      padding: 0;
    }

    window {
      width: 640px;
      background-color: @void;
      border: 2px;
      border-color: @orange;
      border-radius: 0;
    }

    mainbox { children: [ inputbar, message, listview, textbox-hint ]; }

    inputbar {
      children: [ prompt, entry ];
      border: 0 0 1px 0;
      border-color: @edge;
      padding: 14px 14px;
      spacing: 14px;
    }
    prompt {
      background-color: @orange;
      text-color: @void;
      padding: 2px 10px;
    }
    entry {
      placeholder: "QUERY_";
      placeholder-color: @ash;
      cursor: text;
      padding: 2px 0;
    }

    message { padding: 8px 14px; border: 0 0 1px 0; }
    textbox { text-color: @ash; }

    listview {
      lines: 10;
      columns: 1;
      fixed-height: true;
      scrollbar: false;
      padding: 6px 0;
    }
    element {
      padding: 7px 14px;
      spacing: 12px;
    }
    element normal.normal, element alternate.normal { text-color: @bone; }
    element selected.normal {
      background-color: @orange;
      text-color: @void;
    }
    element-icon { size: 18px; }
    element-text { text-color: inherit; }

    textbox-hint {
      expand: false;
      content: "ENTER: EXECUTE  //  ESC: ABORT";
      font: "${theme.font.ui} 10";
      text-color: @ash;
      border: 1px 0 0 0;
      border-color: @edge;
      padding: 6px 14px;
    }
  '';

  xdg.configFile."rofi/config.rasi".text = ''
    configuration {
      show-icons: true;
      display-drun: "RUN";
      display-run: "EXEC";
      display-window: "WINDOWS";
      drun-display-format: "{name}";
    }
    @theme "cosm"
  '';
}
