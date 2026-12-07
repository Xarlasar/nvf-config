{
  description = "Xarlasar's neovim config, built with nvf";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nvf.url = "github:notashelf/nvf";
  };

  outputs = {
    nixpkgs,
    nvf,
    ...
  }: let
    forAllSystems = nixpkgs.lib.genAttrs ["x86_64-linux"];

    # The config itself: plain nvf modules (`vim = ...` at the top level).
    # Both outputs below are built from this one list.
    modules = [
      ./modules/core.nix
      ./modules/lsp.nix
      ./modules/theme.nix
      ./modules/ui.nix
      ./modules/ux.nix
    ];

    standalone = system:
      nvf.lib.neovimConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        inherit modules;
      };
  in {
    # `nix run github:Xarlasar/nvf-config` -- for machines without home-manager.
    packages = forAllSystems (system: {
      default = (standalone system).neovim;
    });

    # For home-manager hosts: nvf's module plus this config. The host only
    # sets `programs.nvf.enable = true`.
    homeManagerModules.default = {
      imports = [nvf.homeManagerModules.default];
      programs.nvf.settings.imports = modules;
    };

    # nvf's option tree, so nixd can complete `vim.*` while editing modules/.
    # (Read by the `options.nvf` expression in modules/lsp.nix.)
    nvfOptions = forAllSystems (system: (standalone system).options);
  };
}
