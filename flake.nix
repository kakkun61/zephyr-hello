{
  description = "Zephyr RTOS hello world";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    cspell-nix = {
      url = "github:kakkun61/cspell-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    west2nix = {
      url = "github:adisbladis/west2nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        zephyr-nix.follows = "zephyr-nix";
      };
    };
    zephyr-nix = {
      url = "github:nix-community/zephyr-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        # west.yaml の revision と揃える
        zephyr.url = "github:zephyrproject-rtos/zephyr/v4.5.1";
      };
    };
  };

  outputs =
    inputs@{
      flake-parts,
      treefmt-nix,
      cspell-nix,
      west2nix,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        treefmt-nix.flakeModule
        cspell-nix.flakeModule
      ];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      perSystem =
        { pkgs, inputs', ... }:
        let
          zephyr = inputs'.zephyr-nix.packages;
          west2nix' = west2nix.lib.mkWest2nix { inherit pkgs; };
          west2nixCli = west2nix'.west2nix.overrideAttrs {
            makeWrapperArgs = [
              "--prefix"
              "PATH"
              ":"
              "${pkgs.nix-prefetch-git}/bin"
            ];
          };
          zephyrTools = [
            (zephyr.sdk.override { targets = [ "arm-zephyr-eabi" ]; })
            # west と Zephyr のビルドスクリプトが使う Python パッケージを含む
            zephyr.pythonEnv
            # dtc や QEMU など
            zephyr.hosttools-nix
            pkgs.cmake
            pkgs.git
            pkgs.gperf
            pkgs.ninja
          ];
        in
        {
          treefmt.programs = {
            clang-format.enable = true;
            cmake-format.enable = true;
            nixfmt.enable = true;
            yamlfmt.enable = true;
          };

          cspell.configFile = ./.cspell.yaml;

          packages.default = pkgs.callPackage ./package.nix {
            inherit zephyrTools;
            inherit (west2nix') mkWest2nixHook;
          };

          devShells.default = pkgs.mkShellNoCC {
            packages = zephyrTools ++ [ west2nixCli ];
          };
        };
    };
}
