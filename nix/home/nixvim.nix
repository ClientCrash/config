{ config, pkgs, inputs, ... }:

let
  theme = import ../theme { inherit pkgs; };
  inherit (theme) c;
in
{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    # we deliberately make nixvim follow our nixpkgs; say so to silence its warning
    nixpkgs.source = inputs.nixpkgs;
    defaultEditor = true;
    # theme palette (../theme) as a base16 scheme: mostly bone on black,
    # keywords and numbers in orange, strings in a muted phosphor green
    colorschemes.base16 = {
      enable = true;
      colorscheme = {
        base00 = c.void;
        base01 = "#1A1A1A";
        base02 = c.edge;
        base03 = c.ash;
        base04 = c.dim;
        base05 = c.bone;
        base06 = "#F5F5F2";
        base07 = "#FFFFFF";
        base08 = "#FF8A50";
        base09 = c.orange;
        base0A = c.amber;
        base0B = c.green;
        base0C = c.teal;
        base0D = c.bone;
        base0E = c.orange;
        base0F = c.burnt;
      };
    };

    opts = {
      number = true;
      relativenumber = true;
      shiftwidth = 2;
      expandtab = true;
      signcolumn = "yes";
    };

    plugins = {
      lualine.enable = true;
      web-devicons.enable = true;
      treesitter.enable = true;
      telescope.enable = true;
      gitsigns.enable = true;

      lsp = {
        enable = true;
        servers = {
          # rust toolchain comes from configuration.nix
          rust_analyzer = {
            enable = true;
            installCargo = false;
            installRustc = false;
          };
          gopls.enable = true;
          clangd.enable = true;
          pyright.enable = true;
          jdtls.enable = true;
          ts_ls.enable = true;
          nixd.enable = true;
        };
        keymaps.lspBuf = {
          gd = "definition";
          gr = "references";
          K = "hover";
          "<leader>rn" = "rename";
          "<leader>ca" = "code_action";
        };
      };

      cmp = {
        enable = true;
        autoEnableSources = true;
        settings = {
          sources = [ { name = "nvim_lsp"; } { name = "path"; } { name = "buffer"; } ];
          mapping = {
            "<C-Space>" = "cmp.mapping.complete()";
            "<CR>" = "cmp.mapping.confirm({ select = true })";
            "<Tab>" = "cmp.mapping.select_next_item()";
            "<S-Tab>" = "cmp.mapping.select_prev_item()";
          };
        };
      };
    };
  };
}
