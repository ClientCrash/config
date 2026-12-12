{ config, pkgs, ... }:

let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) c;
in
{
  programs.aerc = {
    enable = true;

    extraConfig = {
      general = {
        default-save-path = "~/Downloads";
      };

      ui = {
        styleset-name = "cosm";
        index-columns = "flags:4,name<22%,subject,date>=";
        column-date = "{{.DateAutoFormat .Date.Local}}";
        timestamp-format = "2006-01-02";
        this-day-time-format = "15:04";
        this-week-time-format = "Mon 15:04";
        this-year-time-format = "Jan 02";
        message-view-timestamp-format = "2006-01-02 15:04";
        sidebar-width = 24;
        dirlist-tree = true;
        threading-enabled = true;
        mouse-enabled = true;
        fuzzy-complete = true;
        border-char-vertical = "│";
        border-char-horizontal = "─";
        spinner = "▖,▘,▝,▗";
        tab-title-account = "{{.Account}} {{if .Unread}}[{{.Unread}}]{{end}}";
      };

      statusline = {
        column-left = "{{.Account | toUpper}} {{.StatusInfo}}";
        column-right = "{{.TrayInfo}}";
      };

      viewer = {
        alternatives = "text/plain,text/html";
        header-layout = "From,To,Cc,Date,Subject";
      };

      compose = {
        address-book-cmd = "";
        edit-headers = true;
      };

      filters = {
        "text/plain" = "colorize";
        "text/calendar" = "calendar";
        "message/delivery-status" = "colorize";
        "message/rfc822" = "colorize";
        "text/html" = "! html";
        ".headers" = "colorize";
      };

      openers = {
        "x-scheme-handler/http*" = "xdg-open";
        "*" = "xdg-open";
      };
    };

    stylesets.cosm = {
      global = {
        "*.default" = true;
        "*.normal" = true;
        "default.fg" = c.bone;
        "default.bg" = c.void;
        "error.fg" = c.red;
        "warning.fg" = c.amber;
        "success.fg" = c.green;

        "title.fg" = c.void;
        "title.bg" = c.orange;
        "title.bold" = true;
        "header.fg" = c.orange;
        "header.bold" = true;

        "tab.fg" = c.ash;
        "tab.bg" = c.panel;
        "tab.selected.fg" = c.void;
        "tab.selected.bg" = c.orange;
        "tab.selected.bold" = true;
        "border.fg" = c.edge;

        "msglist_default.fg" = c.dim;
        "msglist_read.fg" = c.ash;
        "msglist_unread.fg" = c.bone;
        "msglist_unread.bold" = true;
        "msglist_flagged.fg" = c.orange;
        "msglist_flagged.bold" = true;
        "msglist_answered.fg" = c.steel;
        "msglist_deleted.fg" = c.edge;
        "msglist_marked.bg" = c.burnt;
        "msglist_marked.fg" = c.bone;
        "msglist_result.fg" = c.amber;
        "msglist_result.bold" = true;
        "msglist_pill.fg" = c.void;
        "msglist_pill.bg" = c.ash;
        "msglist_*.selected.bg" = c.panel;
        "msglist_*.selected.bold" = true;
        "msglist_thread_folded.fg" = c.teal;
        "msglist_thread_context.fg" = c.edge;

        "dirlist_default.fg" = c.dim;
        "dirlist_unread.fg" = c.bone;
        "dirlist_unread.bold" = true;
        "dirlist_recent.fg" = c.orange;
        "dirlist_*.selected.fg" = c.orange;
        "dirlist_*.selected.bg" = c.panel;
        "dirlist_*.selected.bold" = true;

        "statusline_default.fg" = c.dim;
        "statusline_default.bg" = c.panel;
        "statusline_error.fg" = c.void;
        "statusline_error.bg" = c.red;
        "statusline_error.bold" = true;
        "statusline_warning.fg" = c.amber;
        "statusline_success.fg" = c.green;

        "completion_default.fg" = c.dim;
        "completion_default.bg" = c.panel;
        "completion_default.selected.fg" = c.void;
        "completion_default.selected.bg" = c.orange;
        "completion_gutter.bg" = c.panel;
        "completion_pill.bg" = c.orange;

        "selector_default.fg" = c.dim;
        "selector_focused.fg" = c.void;
        "selector_focused.bg" = c.orange;
        "selector_chooser.bold" = true;

        "part_*.fg" = c.dim;
        "part_*.selected.fg" = c.void;
        "part_*.selected.bg" = c.orange;
        "part_switcher.bg" = c.panel;
        "part_mimetype.fg" = c.ash;

        "spinner.fg" = c.orange;
      };

      viewer = {
        "url.fg" = c.steel;
        "url.underline" = true;
        "header.fg" = c.orange;
        "header.bold" = true;
        "signature.fg" = c.ash;
        "signature.dim" = true;
        "diff_meta.bold" = true;
        "diff_chunk.fg" = c.steel;
        "diff_chunk_func.fg" = c.teal;
        "diff_add.fg" = c.green;
        "diff_del.fg" = c.red;
        "quote_*.fg" = c.ash;
        "quote_1.fg" = c.dim;
        "quote_2.fg" = c.teal;
      };
    };
  };
}
