{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.direnv = {
    enable = true;
    silent = true;

    nix-direnv.package = pkgs.nix-direnv.override { nix = config.nix.package; };

    settings.global.strict_env = true;

    direnvrcExtra = ''
      : "''${XDG_CACHE_HOME:="${config.xdg.cacheHome}"}"
      declare -A direnv_layout_dirs

      direnv_layout_dir() {
        if [[ -z ''${direnv_layout_dirs[$PWD]:-} ]]; then
          local hash path
          hash="$(${lib.getExe' pkgs.coreutils "sha1sum"} - <<< "$PWD")"
          path="''${PWD//[^a-zA-Z0-9]/-}"
          direnv_layout_dirs[$PWD]="$XDG_CACHE_HOME/direnv/layouts/''${hash%% *}$path"
        fi

        printf '%s\n' "''${direnv_layout_dirs[$PWD]}"
      }
    '';
  };
}
