{ pkgs, self }:

{
  fmt = pkgs.callPackage ./fmt.nix { inherit self; };
  stow = pkgs.callPackage ./stow.nix { inherit self; };
}
