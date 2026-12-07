_: {
  vim = {
    git = {
      enable = true;
      gitsigns = {
        enable = true;
        setupOpts = {
          current_line_blame = true;
          current_line_blame_opts = {
            delay = 0;
            virt_text_pos = "eol";
          };
        };
      };
    };

    opts = {
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      # Without this, <BS> in leading whitespace deletes a single space
      # instead of a whole indent level.
      softtabstop = 2;
      autoindent = true;
      textwidth = 0;
      wrap = true;
      linebreak = true;

      foldmethod = "expr";
      foldexpr = "v:lua.vim.treesitter.foldexpr()";
      foldlevelstart = 99;
      foldenable = true;
    };

    # Indentation is decided in layers, each overriding the last:
    #   1. opts above -- the global default (2 spaces).
    #   2. runtime ftplugins -- e.g. markdown's "recommended style" forces 4.
    #   3. the FileType autocmds below -- per-language defaults (after
    #      neversad-dev/nvf-config), for new and empty files.
    #   4. guess-indent -- for existing files, match what's actually there
    #      (VSCode's editor.detectIndentation).
    #   5. a project's .editorconfig, if it has one -- nvim reads it natively.
    # Format-on-save then follows the result: nvf hands stylua the buffer's
    # own shiftwidth/expandtab, and LSP formatters receive them as tabSize.
    globals.markdown_recommended_style = 0;
    autocmds = [
      {
        event = ["FileType"];
        pattern = ["java" "kotlin" "python" "c" "cpp" "rust" "sql"];
        command = "setlocal shiftwidth=4 tabstop=4 softtabstop=4";
        desc = "4-space indent languages";
      }
      {
        # nix is excluded from treesitter indentation (see lsp.nix) and has no
        # native indent script, which leaves it with 'autoindent' only --
        # that just copies the previous line's indent, so a fresh buffer
        # never indents past column 0. smartindent adds the one rule
        # autoindent lacks: a line ending in `{` indents the next line, and
        # `}` dedents. Its wart is that a line starting with `#` is forced
        # to column 0 (a C preprocessor heuristic, hardcoded -- not
        # reachable through 'indentkeys'), so a typed comment lands in the
        # gutter until alejandra fixes it on save.
        event = ["FileType"];
        pattern = ["nix"];
        command = "setlocal smartindent";
        desc = "nix: indent after {";
      }
    ];
    utility.guess-indent-nvim.enable = true;

    # luaConfigRC is a named set of Lua chunks that merges across files.
    # (luaConfigPost is a single string, so only one module may set it --
    # theme.nix uses it for the one chunk that must run after the theme.)
    luaConfigRC = {
      scrolloff = builtins.readFile ../lua/scrolloff.lua;
      wipe-empty-buffer = builtins.readFile ../lua/wipe-empty-buffer.lua;
    };
  };
}
