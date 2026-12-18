{
  inputs ? import ./.tack,
  self,
}:

let
  inherit (inputs) nixpkgs;
  inherit (nixpkgs) lib;

  selfLib = import ./lib { inherit lib; };
  mkSystem = selfLib.mkSystem {
    inherit inputs;
    hostsDir = ./hosts;
    modulesDir = ./modules;
  };

  systems = [
    "aarch64-darwin"
    "aarch64-linux"
    "x86_64-linux"
  ];

  forAllSystems = fn: lib.attrsets.genAttrs systems (system: fn nixpkgs.legacyPackages.${system});
in
{
  darwinConfigurations = builtins.mapAttrs mkSystem.darwin {
    rho = { };
  };

  checks = forAllSystems (pkgs: import ./flake/checks { inherit pkgs self; });

  devShells = forAllSystems (pkgs: {
    default = pkgs.callPackage ./shell.nix { };
  });

  formatter = forAllSystems (pkgs: pkgs.callPackage ./flake/formatter.nix { });

  lib = selfLib;
}
