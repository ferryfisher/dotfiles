{
  importModules,
  inputs,
  lib,
}:

let
  inherit (inputs)
    darwin
    nixpkgs
    self
    ;

  mkSystem =
    {
      defaultSystem,
      eval,
      moduleSet,
    }:
    host:
    {
      system ? defaultSystem,
    }:
    let
      inputs' = builtins.mapAttrs (
        _: input:
        lib.attrsets.genAttrs (builtins.filter (cat: (input.${cat} or { }) ? ${system}) [
          "apps"
          "checks"
          "devShells"
          "formatter"
          "legacyPackages"
          "packages"
        ]) (cat: input.${cat}.${system})
      ) inputs;
    in
    eval {
      modules = importModules [
        (self + "/hosts/${host}")
        (self + "/modules/common")
        (self + "/modules/${moduleSet}")
        {
          networking.hostName = host;
          nixpkgs.hostPlatform = system;
        }
      ];

      specialArgs = { inherit inputs inputs' self; };
    };
in
{
  inherit mkSystem;

  darwin = mkSystem {
    defaultSystem = "aarch64-darwin";
    eval = darwin.lib.darwinSystem;
    moduleSet = "darwin";
  };

  nixos = mkSystem {
    defaultSystem = "x86_64-linux";
    eval = nixpkgs.lib.nixosSystem;
    moduleSet = "nixos";
  };
}
