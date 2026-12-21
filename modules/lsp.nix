{
  lib,
  pkgs,
  ...
}: {
  # rust-analyzer needs a toolchain: `cargo` to load any project, `rustc` for
  # nvf's root detection (which errors on every .rs file without it), and the
  # std sources for completion/hover on std types. A project's devShell /
  # devenv normally provides all three; these are a fallback for when it
  # doesn't. extraPackages are *appended* to PATH and --set-default only sets
  # an unset variable, so a project's own toolchain always wins.
  mnw.wrapperArgs = [
    "--set-default"
    "RUST_SRC_PATH"
    "${pkgs.rustPlatform.rustLibSrc}"
  ];
  vim = {
    extraPackages = [pkgs.cargo pkgs.rustc];

    # blink.cmp replaces nvim-cmp. Its default sources are lsp, path, snippets
    # and buffer; the noisy treesitter source nvim-cmp was forced to drop is
    # nvim-cmp-only, so it can't come back here.
    autocomplete.blink-cmp = {
      enable = true;
      friendly-snippets.enable = true; # VSCode's snippet collection, via luasnip
      setupOpts = {
        completion = {
          menu.border = "rounded";
          documentation.window.border = "rounded"; # docs pane beside the menu
        };
        # Parameter hints while typing a call, like VSCode. <C-k> toggles them
        # (insert-mode <C-s>, nvim's default, is taken by Save File).
        signature = {
          enabled = true;
          window.border = "rounded";
        };
        keymap."<C-k>" = ["show_signature" "hide_signature" "fallback"];
      };
    };
    snippets.luasnip.enable = true;
    treesitter = {
      enable = true;
      # nvim-treesitter's nix indents.scm has no rule for `formals`, and
      # multiple @indent.begin on one row collapse to a single level. So
      # `a = {x, ...}: {` indents correctly, but once alejandra splits the
      # formals across lines the `binding` and the body `attrset_expression`
      # start on different rows and each count -- every line in the body
      # lands one level too deep. alejandra *always* splits multi-arg
      # formals, so this hits 46 of 59 .nix files here (3574/5233 lines).
      #
      # qml is worse. Its treesitter language is `qmljs`, which ships no
      # indents.scm at all, so the indentexpr returns 0 for every line --
      # and the qml ftplugin puts `*<Return>` in 'indentkeys', meaning
      # Return reindents the line you are *on*. Every newline therefore
      # flattens the current line to column 0.
      #
      # The two need different remedies. Neovim ships indent/qml.vim, so
      # excusing qml simply uncovers the native GetQmlIndent() that the
      # treesitter expression was overwriting -- nothing further needed.
      # nix has no native indent script, so it falls to 'autoindent' and
      # needs the smartindent autocmd in core.nix.
      indent = {
        enable = true;
        excludes = ["nix" "qml"];
      };

      context.enable = true;
    };

    # Global format-on-save toggle. nvf's <leader>ltf only flips the current
    # buffer's flag and only exists once an LSP attaches; this one works in
    # any buffer. It flips the global and clears per-buffer overrides so the
    # new state really applies everywhere.
    keymaps = [
      {
        mode = "n";
        key = "<leader>ltF";
        lua = true;
        action = ''
          function()
            vim.g.nvf_format_save = not vim.g.nvf_format_save
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
              vim.b[buf].nvf_format_save = nil
            end
            vim.notify("Format on save (global): " .. (vim.g.nvf_format_save and "on" or "off"))
          end
        '';
        desc = "Toggle format on save (global)";
      }
    ];

    # markdownlint-cli2 (languages.markdown's extraDiagnostics, via nvim-lint)
    # warns on MD013/line-length past 80 cols. We don't hard-wrap prose, so
    # turn that rule off with a global config. The file name must end in
    # `.markdownlint.json` for --config to accept it. nvim-lint's default
    # args are just { "-" } (lint stdin), so keep that last.
    diagnostics.nvim-lint.linters.markdownlint-cli2.args = [
      "--config"
      "${pkgs.writeText "nvf.markdownlint.json" (builtins.toJSON {MD013 = false;})}"
      "-"
    ];

    formatter.conform-nvim = {
      enable = true;
      setupOpts = {
        # nvf's default format_on_save/format_after_save are buggy: they skip
        # formatting when `vim.b.nvf_format_save` is *true* and format when it's
        # false, so <leader>ltf (which sets b = not g) appears to do nothing on
        # the first press. Both also run, formatting twice. Replace with one
        # hook: the buffer flag wins if set, else fall back to the global.
        format_on_save = lib.generators.mkLuaInline ''
          function(bufnr)
            local enabled = vim.b[bufnr].nvf_format_save
            if enabled == nil then enabled = vim.g.nvf_format_save end
            if not enabled then return end
            return { lsp_format = "fallback", timeout_ms = 500 }
          end
        '';
        format_after_save = null;
        # nvim detects .html files containing Django tags as `htmldjango`,
        # which languages.html doesn't cover (and prettier/superhtml can't
        # parse template syntax). nvf has no Django language module, so map
        # the filetype to its djlint preset by hand.
        formatters_by_ft.htmldjango = ["djlint"];
      };
      presets.djlint.enable = true;
    };
    lsp = {
      enable = true;
      formatOnSave = true;
      lightbulb.enable = true;
      lspkind.enable = true;
      inlayHints.enable = true;

      # nvf puts every LSP action under <leader>l*, which leaves `gd` doing
      # vim's text-search "goto local declaration" heuristic instead of asking
      # the server. Put the jumps on the keys every guide (and muscle memory)
      # expects. nvim 0.11+ already provides the rest globally:
      #   K hover, grr references, gri implementation, grt type definition,
      #   grn rename, gra code action, gO document symbols.
      mappings = {
        goToDefinition = "gd";
        goToDeclaration = "gD";
      };

      # Tailwind
      presets.tailwindcss-language-server.enable = true;
      servers.tailwindcss-language-server = {
        settings = {
          tailwindCSS.includeLanguages.htmldjango = "html";
          css.lint.unknownAtRules = "ignore";
        };

        root_dir = lib.mkForce (lib.generators.mkLuaInline ''
          function(bufnr, on_dir)
            local root = vim.fs.root(bufnr, { "tailwind.config.js", "tailwind.config.ts" })
              or vim.fs.root(bufnr, { "manage.py" })
            if root then on_dir(root) end
          end
        '');
      };

      servers.nixd.settings.nixd = let
        # nixd evaluates these strings at runtime from its cwd. ''${ escapes
        # the interpolation so *this* build doesn't try to resolve h.
        hostOptions = suffix: ''
          let
            f = builtins.getFlake (builtins.toString ./.);
            h = builtins.replaceStrings ["\n"] [""] (builtins.readFile /etc/hostname);
          in
            if builtins.pathExists ./flake.nix && f ? nixosConfigurations.''${h}
            then f.nixosConfigurations.''${h}.options${suffix}
            else {}
        '';
      in {
        options.nixos.expr = hostOptions "";
        options.home-manager.expr = hostOptions ".home-manager.users.type.getSubOptions []";
        # nvf's own options, for editing plain nvf modules (`vim.*` at the
        # top level) -- e.g. in this repo, whose flake exports them.
        options.nvf.expr = ''
          let f = builtins.getFlake (builtins.toString ./.);
          in
            if builtins.pathExists ./flake.nix && f ? nvfOptions.''${builtins.currentSystem}
            then f.nvfOptions.''${builtins.currentSystem}
            else {}
        '';
      };

      # nixd does not exit when nvim goes away. Its stdin socketpair hits
      # EOF, it enters its shutdown path, and parks in futex_do_wait
      # forever - leaving the server plus one nixpkgs-eval worker per
      # expression above (~870MB) resident indefinitely. Left alone these
      # accumulate for days and the memory pressure evicts the desktop's
      # pages to disk swap.
      #
      # pdeathsig has the kernel SIGKILL nixd the moment its nvim dies,
      # which sidesteps the deadlock entirely. The eval workers are not
      # covered by it, but they exit on their own when nixd's pipes close.
      #
      # The option exprs above resolve `./.` against nixd's working directory,
      # which nvim otherwise inherits from wherever *it* was launched -- open
      # ~/tome/foo.nix from ~ and every option lookup comes back empty. A
      # function `cmd` receives the resolved config, so start nixd in the
      # project root nvim already detected (flake.nix / .git) instead.
      servers.nixd.cmd = lib.mkForce (lib.generators.mkLuaInline ''
        function(dispatchers, config)
          return vim.lsp.rpc.start({
            "${pkgs.util-linux}/bin/setpriv",
            "--pdeathsig=KILL",
            "${pkgs.nixd}/bin/nixd",
          }, dispatchers, { cwd = config.root_dir })
        end
      '');

      # devenv.nix gets its own server: `devenv lsp` execs into a bundled nixd,
      # and its settings point at that project's nixpkgs and devenv options.
      # Those settings embed per-project paths and a lock fingerprint, so they
      # can't be baked into the nixd settings above. Two nixds on one file
      # would double every completion and diagnostic, so each server's
      # root_dir declines the other's files (a root_dir function that never
      # calls on_dir doesn't start). nixd's finds the same root its
      # root_markers did, which a root_dir function replaces.
      servers.nixd.root_dir = lib.generators.mkLuaInline ''
        function(bufnr, on_dir)
          if vim.fs.basename(vim.api.nvim_buf_get_name(bufnr)) ~= "devenv.nix" then
            on_dir(vim.fs.root(bufnr, { "flake.nix", ".git" }))
          end
        end
      '';
      # Same pdeathsig as nixd, since it *is* nixd once devenv execs it; the
      # signal survives exec. cwd is the project, which devenv evaluates.
      servers.devenv = {
        filetypes = ["nix"];
        cmd = lib.generators.mkLuaInline ''
          function(dispatchers, config)
            return vim.lsp.rpc.start({
              "${pkgs.util-linux}/bin/setpriv",
              "--pdeathsig=KILL",
              "devenv",
              "lsp",
            }, dispatchers, { cwd = config.root_dir })
          end
        '';
        root_dir = lib.generators.mkLuaInline ''
          function(bufnr, on_dir)
            local name = vim.api.nvim_buf_get_name(bufnr)
            if vim.fs.basename(name) == "devenv.nix" then
              on_dir(vim.fs.dirname(name))
            end
          end
        '';
        # devenv passes those settings via `nixd --config`, which nixd 2.9
        # never evaluates; it only loads options from the editor's
        # workspace/configuration reply. Fetch devenv's generated settings and
        # hand them to nixd that way.
        on_init = lib.generators.mkLuaInline ''
          function(client)
            local r = vim.system({ "devenv", "lsp", "--print-config" },
              { cwd = client.root_dir, text = true }):wait()
            if r.code == 0 then
              client.settings = vim.json.decode(r.stdout)
              client:notify("workspace/didChangeConfiguration", { settings = client.settings })
            end
          end
        '';
      };

      servers.qmlls.cmd = lib.mkForce [
        "${pkgs.kdePackages.qtdeclarative}/bin/qmlls"
      ];

      # Django template completion (tags, filters, {% url %}, template paths).
      # djlsp isn't in nixpkgs, and it runs a collector script with the
      # *project's* Python to see its Django install - so the binary comes from
      # each project's env (`uv add --dev django-template-lsp`), found on PATH.
      # uv/poetry venvs live at .venv, which djlsp finds itself; devenv's own
      # `venv.enable` puts it under .devenv/state/venv, which it doesn't.
      servers.djlsp = {
        cmd = ["djlsp"];
        filetypes = ["htmldjango"];
        root_markers = ["manage.py"];
        init_options.env_directories = [".venv" ".devenv/state/venv"];
      };

      # basedpyright only reports diagnostics for open files by default, so
      # Trouble's workspace view (<leader>lwd) only ever showed the current
      # buffer. Analyze the whole project instead. (rust-analyzer already
      # covers the workspace via cargo check; nixd and qmlls can't.)
      #
      # Workspace mode alone isn't enough: nvim 0.12 advertises *pull*
      # diagnostics, and pyright then serves workspace results only as a
      # streamed request nvim never completes. Hiding that capability puts it
      # back on push, where it publishes every file's diagnostics itself.
      servers.basedpyright = {
        settings.basedpyright.analysis.diagnosticMode = lib.mkForce "workspace"; # nvf preset pins "openFilesOnly"
        before_init = lib.generators.mkLuaInline ''
          function(params)
            params.capabilities.textDocument.diagnostic = nil
          end
        '';
      };

      nvim-docs-view.enable = true;
      trouble.enable = true;
    };

    luaConfigRC.qmlls-no-semantic-tokens = builtins.readFile ../lua/qmlls-no-semantic-tokens.lua;
    luaConfigRC.htmldjango-filetype = builtins.readFile ../lua/htmldjango-filetype.lua;

    languages = {
      enableFormat = true;
      enableTreesitter = true;
      enableExtraDiagnostics = true;

      nix = {
        enable = true;
        lsp.servers = ["nixd"];
        format = {
          enable = true;
          type = ["alejandra"];
        };
      };

      markdown = {
        enable = true;
        # prettier's default proseWrap is "preserve": it leaves line breaks
        # in prose alone, so long lines stay long.
        format = {
          enable = true;
          type = ["prettier"];
        };
      };

      rust = {
        enable = true;
        format = {
          enable = true;
          type = ["rustfmt"];
        };
      };

      json.enable = true;
      toml.enable = true;
      xml.enable = true;
      env.enable = true;

      docker = {
        enable = true;
        # hadolint's Haskell deps (spdx, language-docker) fail Cabal bounds under GHC 9.12
        extraDiagnostics.enable = false;
      };
      java.enable = true;

      bash.enable = true;
      fish.enable = true;
      qml.enable = true;

      css.enable = true;
      scss.enable = true;
      html.enable = true;
      typescript.enable = true;

      clang = {
        enable = true;
        extraDiagnostics.enable = false; # broken on current flake rev
      };

      python.enable = true;
      python.extraDiagnostics.enable = false;
      lua.enable = true;
    };
  };
}
