{ inputs, lib }:

let
  importModules = import ./import-modules.nix { inherit lib; };
in
{
  inherit importModules;
  mkSystem = import ./mk-system.nix { inherit importModules inputs lib; };
}
