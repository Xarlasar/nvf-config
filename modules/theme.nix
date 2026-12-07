{
  config,
  lib,
  pkgs,
  ...
}: let
  # The base16 palette from nvf's own theme options -- whoever sets the theme
  # (stylix's nvf target on a host, or the defaults below) fills these in,
  # and the delimiters follow.
  colors = config.vim.theme.base16-colors;
in {
  vim = {
    # Everything here is low-priority: stylix's nvf target overrides it on a
    # home-manager host, so these only show up where nothing else sets a
    # theme -- e.g. the standalone package.
    theme = {
      enable = true;
      name = lib.mkOverride 900 "base16"; # beats nvf's own mkDefault "onedark"
      # Rosé Pine, copied from nixpkgs' base16-schemes
      # (share/themes/rose-pine.yaml). Nix can't read YAML without
      # import-from-derivation, so the values are inlined.
      base16-colors = lib.mapAttrs (_: lib.mkDefault) {
        base00 = "#191724";
        base01 = "#1f1d2e";
        base02 = "#26233a";
        base03 = "#6e6a86";
        base04 = "#908caa";
        base05 = "#e0def4";
        base06 = "#e0def4";
        base07 = "#524f67";
        base08 = "#eb6f92";
        base09 = "#f6c177";
        base0A = "#ebbcba";
        base0B = "#31748f";
        base0C = "#9ccfd8";
        base0D = "#c4a7e7";
        base0E = "#f6c177";
        base0F = "#524f67";
      };
    };
    statusline.lualine.setupOpts.options.theme = lib.mkDefault "base16";
    notes = {
      todo-comments.enable = true;
    };

    # rainbow-delimiters registers its own palette with `default = true`, so
    # these plain definitions win without any ordering tricks.
    highlight = {
      # base16 slot names; stylix's aliases (red, orange, ...) in comments.
      RainbowDelimiterRed.fg = colors.base08; # red
      RainbowDelimiterOrange.fg = colors.base09; # orange
      RainbowDelimiterYellow.fg = colors.base0A; # yellow
      RainbowDelimiterGreen.fg = colors.base0B; # green
      RainbowDelimiterCyan.fg = colors.base0C; # cyan
      RainbowDelimiterBlue.fg = colors.base0D; # blue
      RainbowDelimiterViolet.fg = colors.base0E; # magenta
    };

    # Only the focused split shows a cursorline (after neversad-dev/nvf-config).
    options.cursorline = true;
    autocmds = [
      {
        event = ["WinEnter" "BufEnter" "FocusGained"];
        command = "setlocal cursorline";
      }
      {
        event = ["WinLeave" "BufLeave" "FocusLost"];
        command = "setlocal nocursorline";
      }
    ];

    # Dim the text of unfocused splits. Backgrounds are left alone so the
    # stylix palette stays intact.
    extraPlugins.tint = {
      package = pkgs.vimPlugins.tint-nvim;
      setup = ''
        require("tint").setup({
          tint = -45,
          saturation = 0.5,
          tint_background_colors = false,
          highlight_ignore_patterns = { "WinSeparator", "Status.*" },
        })
      '';
    };
  };
}
