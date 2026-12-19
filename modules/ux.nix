{lib, ...}: let
  # The Obsidian vault. obsidian.nvim only loads for notes inside it.
  vault = "~/garden";
in {
  vim = {
    keymaps = [
      {
        mode = "v";
        key = "<";
        action = "<gv";
        silent = true;
      }
      {
        mode = "v";
        key = ">";
        action = ">gv";
        silent = true;
      }
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Neotree toggle<cr>";
        desc = "Toggle Neotree";
      }

      # --- Picker (snacks) ---
      # Same keys nvf's telescope module used. Inside the files picker,
      # <A-h> toggles hidden files and <A-i> toggles gitignored ones.
      {
        key = "<leader>ff";
        mode = "n";
        action = "function() Snacks.picker.files() end";
        lua = true;
        desc = "Find Files";
      }
      {
        key = "<leader>fg";
        mode = "n";
        action = "function() Snacks.picker.grep() end";
        lua = true;
        desc = "Live Grep";
      }
      {
        key = "<leader>fb";
        mode = "n";
        action = "function() Snacks.picker.buffers() end";
        lua = true;
        desc = "Buffers";
      }
      {
        key = "<leader>fh";
        mode = "n";
        action = "function() Snacks.picker.help() end";
        lua = true;
        desc = "Help Tags";
      }
      {
        key = "<leader>flr";
        mode = "n";
        action = "function() Snacks.picker.lsp_references() end";
        lua = true;
        desc = "LSP References";
      }
      {
        key = "<leader>flsw";
        mode = "n";
        action = "function() Snacks.picker.lsp_workspace_symbols() end";
        lua = true;
        desc = "LSP Workspace Symbols";
      } # --- Buffer Navigation ---
      {
        key = "<S-h>";
        mode = "n";
        action = "<cmd>BufferLineCyclePrev<cr>";
        desc = "Previous Buffer";
        silent = true;
      }
      {
        key = "<S-l>";
        mode = "n";
        action = "<cmd>BufferLineCycleNext<cr>";
        desc = "Next Buffer";
        silent = true;
      }
      {
        key = "<A-H>";
        mode = "n";
        action = "<cmd>BufferLineMovePrev<cr>";
        desc = "Move Buffer Left";
        silent = true;
      }
      {
        key = "<A-L>";
        mode = "n";
        action = "<cmd>BufferLineMoveNext<cr>";
        desc = "Move Buffer Right";
        silent = true;
      }
      {
        key = "<leader>bd";
        mode = "n";
        # mini.bufremove unlists the buffer but leaves the window open,
        # so deleting the last file doesn't collapse the split layout
        # (which is what made neo-tree go fullscreen with plain :bdelete).
        action = "function() require('mini.bufremove').delete() end";
        lua = true;
        desc = "Delete Buffer";
        silent = true;
      }
      {
        key = "<leader>bb";
        mode = "n";
        action = "<cmd>e #<cr>";
        desc = "Switch to Other Buffer";
        silent = true;
      }

      # --- Window Splitting ---
      # Navigation (<C-hjkl>) and resizing (<A-hjkl>) come from
      # smart-splits below; these only create/close/balance panes.
      {
        key = "<leader>|";
        mode = "n";
        action = "<cmd>vsplit<cr>";
        desc = "Split Window Right";
        silent = true;
      }
      {
        key = "<leader>-";
        mode = "n";
        action = "<cmd>split<cr>";
        desc = "Split Window Below";
        silent = true;
      }
      {
        key = "<leader>wd";
        mode = "n";
        action = "<C-w>c";
        desc = "Close Window";
        silent = true;
      }
      {
        key = "<leader>we";
        mode = "n";
        action = "<C-w>=";
        desc = "Equalize Windows";
        silent = true;
      }

      # --- QoL / LazyVim Defaults ---
      # Clear search highlighting when pressing Escape
      {
        key = "<esc>";
        mode = [
          "n"
          "i"
        ];
        action = "<cmd>noh<cr><esc>";
        desc = "Escape and Clear hlsearch";
        silent = true;
      }

      # Save file easily
      {
        key = "<C-s>";
        mode = [
          "n"
          "i"
          "v"
        ];
        action = "<cmd>w<cr><esc>";
        desc = "Save File";
        silent = true;
      }

      # Keep cursor centered when scrolling half pages.
      # nvf emits these keymaps after all plugin setup, so a plain
      # "<C-d>zz" would silently clobber cinnamon's own <C-d> binding
      # and lose the animation. Going through cinnamon.scroll keeps
      # both; the trailing zz is cinnamon's documented stand-in for its
      # removed `centered` option.
      {
        key = "<C-d>";
        mode = "n";
        action = "function() require('cinnamon').scroll('<C-d>zz') end";
        lua = true;
        desc = "Scroll Down";
        silent = true;
      }
      {
        key = "<C-u>";
        mode = "n";
        action = "function() require('cinnamon').scroll('<C-u>zz') end";
        lua = true;
        desc = "Scroll Up";
        silent = true;
      }

      # Keep cursor centered when searching
      {
        key = "n";
        mode = "n";
        action = "function() require('cinnamon').scroll('nzzzv') end";
        lua = true;
        desc = "Next Search Result";
        silent = true;
      }
      {
        key = "N";
        mode = "n";
        action = "function() require('cinnamon').scroll('Nzzzv') end";
        lua = true;
        desc = "Prev Search Result";
        silent = true;
      }
    ];

    clipboard.providers.wl-copy.enable = true;

    autopairs.nvim-autopairs.enable = true;
    binds.whichKey.enable = true;

    # Curated cheatsheet on <leader>? (replaces cheatsheet.nvim, which dumps
    # every mapping in the runtime). Edit ../cheatsheet.md to change it.
    globals.cheatsheet_path = "${../cheatsheet.md}";
    luaConfigRC.cheatsheet = builtins.readFile ../lua/cheatsheet.lua;
    utility = {
      surround.enable = true;
      smart-splits.enable = true; # <C-hjkl> to move between panes, <A-hjkl> to resize them.
      motion.flash-nvim.enable = true;
    };

    # notes.obsidian = {
    #   enable = true;
    #   setupOpts = {
    #     workspaces = [
    #       {
    #         name = "garden";
    #         path = vault;
    #       }
    #     ];
    #   };
    # };
    # # nvf lazy-loads obsidian.nvim on *any* markdown buffer (ft = markdown),
    # # which nags when the file isn't in a vault. Drop that trigger and load it
    # # ourselves only for files under the vault; `:Obsidian` still works anywhere.
    # # (Not lz.n's `event.pattern`: nvim_create_autocmd doesn't expand `~`,
    # # so the path has to go through vim.fn.expand at runtime.)
    # lazy.plugins.obsidian-nvim.ft = lib.mkForce null;
    # luaConfigRC.obsidian-vault-only = ''
    #   vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
    #     pattern = vim.fn.expand("${vault}") .. "/*.md",
    #     once = true,
    #     callback = function() require("lz.n").trigger_load("obsidian-nvim") end,
    #   })
    # '';
    mini.bufremove.enable = true;
  };
}
