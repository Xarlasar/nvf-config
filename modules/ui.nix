{pkgs, ...}: {
  vim = {
    visuals = {
      nvim-web-devicons.enable = true;
      cinnamon-nvim = {
        enable = true;
        # cinnamon's setup() does nothing but create keymaps, and both
        # keymap sets default to false -- so enabling the plugin alone
        # animates nothing. "basic" covers half-page/page scrolls,
        # paragraph jumps, search results and the jumplist. "extra"
        # would also take over hjkl/gg/G/zz.
        setupOpts.keymaps.basic = true;
      };
      indent-blankline = {
        enable = true;
      };
      fidget-nvim.enable = true;

      highlight-undo.enable = true;
      rainbow-delimiters.enable = true;
    };

    ui = {
      borders.enable = true;
      colorizer.enable = true;
      noice = {
        enable = true;
        setupOpts.presets = {
          command_palette = true; # cmdline + its completion menu as one popup up top
          long_message_to_split = true; # long messages open in a split, not a wall of text
        };
      };
      illuminate.enable = true;
      fastaction.enable = true; # code-action picker with one-key shortcuts
      # A colorcolumn that only appears once a line actually crosses it.
      smartcolumn = {
        enable = true;
        setupOpts = {
          disabled_filetypes = ["help" "text" "neo-tree" "alpha"];
          custom_colorcolumn = {
            nix = "110";
            java = "130";
            kotlin = "130";
            markdown = "80";
          };
        };
      };
    };

    # Where you are in the file (e.g. `programs > nvf > settings > vim`), from
    # the LSP's document symbols, in the statusline.
    statusline.lualine.integrations.breadcrumbs.nvim-navic.enable = true;
    notify.nvim-notify.enable = true;

    # snacks.nvim is a bundle of modules, each off until enabled. nvf only
    # calls setup() -- it adds no keymaps, so the picker binds live in ux.nix.
    #   picker: replaces telescope (files, grep, buffers, help, LSP lists).
    #   image:  opening a png/jpg/webp/... renders it instead of raw bytes, and
    #           the picker previews images. Uses kitty's placeholders, so
    #           floats cover images properly (kitty/ghostty; spotty in wezterm).
    utility.snacks-nvim = {
      enable = true;
      setupOpts = {
        # Tab/S-Tab move through the list like they do in completion;
        # snacks' default is select-and-move (multi-select), now on C-Space.
        # "@1" makes nvf emit a positional entry: { "list_down", mode = ... }.
        picker = {
          enabled = true;
          win.input.keys = {
            "<Tab>" = {
              "@1" = "list_down";
              mode = ["i" "n"];
            };
            "<S-Tab>" = {
              "@1" = "list_up";
              mode = ["i" "n"];
            };
            "<C-Space>" = {
              "@1" = "select_and_next";
              mode = ["i" "n"];
            };
          };
          win.list.keys = {
            "<Tab>" = "list_down";
            "<S-Tab>" = "list_up";
            "<C-Space>" = {
              "@1" = "select_and_next";
              mode = ["n" "x"];
            };
          };
        };
        image.enabled = true;
      };
    };
    # On nvim's PATH only. snacks.image shells out to `magick` to read sizes
    # and convert to PNG. The picker runs `rg` (grep) and `fd` (files) by
    # name -- without them, files falls back to `find`, ignoring .gitignore.
    extraPackages = [pkgs.imagemagick pkgs.ripgrep pkgs.fd];

    terminal = {
      toggleterm = {
        enable = true;
        lazygit.enable = true;
      };
    };

    # persisted only saves/restores when nvim is started with *no* file
    # arguments (`nvim`, not `nvim .` or `nvim foo.nix`) -- one session per
    # directory + git branch. nvf lazy-loads it on BufReadPre, which a bare
    # `nvim` never fires, so the plugin wasn't loaded in time to hook VimEnter
    # and restore anything. Load it at startup instead.
    session.persisted = {
      enable = true;
      setupOpts = {
        autoload = true;
        use_git_branch = true;
      };
    };
    lazy.plugins.persisted.lazy = false;
    # A saved neo-tree window restores as a dead, listed "neo-tree filesystem"
    # buffer, so close the tree before the session is written.
    autocmds = [
      {
        event = ["User"];
        pattern = ["PersistedSavePre"];
        command = "Neotree close";
      }
    ];

    diagnostics = {
      enable = true;
      config = {
        underline = true;
        signs = true;
        virtual_text = {
          spacing = 4;
          prefix = "●";
          source = "if_many";
        };
        float.border = "rounded"; # <leader>le / jump-to-diagnostic popups
      };
    };
    tabline.nvimBufferline.enable = true;
    statusline.lualine.enable = true;
    filetree.neo-tree = {
      enable = true;
      # "open_default" pops the sidebar open on `nvim <dir>` and strands an
      # empty [No Name] buffer in the bufferline. "open_current" shows the
      # tree in the window you're already in, and picking a file replaces
      # it outright. <leader>e still toggles the sidebar on demand.
      setupOpts.filesystem.hijack_netrw_behavior = "open_current";

      # Keep the tree's cursor on whatever buffer is active. neo-tree
      # treats an enabled follow_current_file as an implied `reveal`
      # (command/init.lua), so this also makes <leader>e open the tree
      # already focused on the current file -- no keymap change needed.
      setupOpts.filesystem.follow_current_file.enabled = true;
    };
  };
}
