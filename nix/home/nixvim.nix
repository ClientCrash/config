{ config, pkgs, inputs, ... }:

{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    # we deliberately make nixvim follow our nixpkgs; say so to silence its warning
    nixpkgs.source = inputs.nixpkgs;
    defaultEditor = true;
    colorschemes.catppuccin.enable = true;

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
