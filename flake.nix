{
  description = "Live buffer and variable derivation (Emacs package)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      # One nixpkgs closure: the formatter shares our package set.
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # The house Emacs package build, ERT run, lint gate and formatter.
    common.url = "github:nagy/common";
  };

  outputs =
    inputs@{
      flake-parts,
      treefmt-nix,
      common,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        treefmt-nix.flakeModule
        common.flakeModules.treefmt
        common.flakeModules.emacs
      ];

      # Elisp only: no ELF binaries, so one architecture builds and tests it.
      systems = [ "x86_64-linux" ];

      perSystem =
        { pkgs, ... }:
        {
          # Version, description, licence, homepage and maintainers come from
          # the header of derivation.el, and the ERT suite under test/ runs
          # inside the package build, so the package is also `checks.derivation'.
          nagy.emacs = {
            enable = true;
            src = ./.;
            name = "derivation";

            # `derivation-stamp-git' shells out to git, and one test exercises it.
            devShell.extraPackages = [ pkgs.git ];
          };
        };
    };
}
