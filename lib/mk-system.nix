{
  importModules,
  lib,
}:

let
  inherit (builtins) intersectAttrs mapAttrs;

  perSystemAttrs = {
    apps = null;
    checks = null;
    devShells = null;
    formatter = null;
    legacyPackages = null;
    packages = null;
  };
in
{
  hostsDir,
  inputs,
  modulesDir,
}:
let
  inherit (inputs) darwin nixpkgs;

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
      inputs' = mapAttrs (
        _: input:
        if input._type or null == "flake" then
          mapAttrs (_: attrs: attrs.${system}) (intersectAttrs perSystemAttrs input)
        else
          input
      ) (intersectAttrs inputs._meta inputs);
    in
    eval {
      modules = importModules [
        (hostsDir + "/${host}")
        (modulesDir + "/common")
        (modulesDir + "/${moduleSet}")
        {
          _file = ./mk-system.nix;
          networking.hostName = lib.mkDefault host;
          nixpkgs.hostPlatform = system;
        }
      ];

      specialArgs = { inherit inputs inputs'; };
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
