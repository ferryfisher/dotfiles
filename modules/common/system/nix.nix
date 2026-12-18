{
  pkgs,
  ...
}:

{
  nix = {
    channel.enable = false;
    package = pkgs.nixVersions.latest;

    settings = {
      experimental-features = [
        "flakes"
        "nix-command"
      ];

      accept-flake-config = false;
      allow-import-from-derivation = false;
      flake-registry = "";
      keep-going = true;
      use-xdg-base-directories = true;
      warn-dirty = false;
    };
  };

  nixpkgs.config = {
    allowAliases = false;
    allowUnfree = true;
    allowVariants = false;
  };
}
