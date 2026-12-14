{ config, lib, ... }:

let
  inherit (lib.options) mkOption;
  inherit (lib.types) nonEmptyStr;
  cfg = config.xdg;

  mkXdgOption =
    default: description:
    mkOption {
      inherit default description;
      type = nonEmptyStr;
    };
in
{
  options.xdg = {
    cacheHome = mkXdgOption "$HOME/.cache" "XDG cache base directory";
    configHome = mkXdgOption "$HOME/.config" "XDG config base directory";
    dataHome = mkXdgOption "$HOME/.local/share" "XDG data base directory";
    stateHome = mkXdgOption "$HOME/.local/state" "XDG state base directory";
  };

  config.environment.variables = {
    XDG_CACHE_HOME = cfg.cacheHome;
    XDG_CONFIG_HOME = cfg.configHome;
    XDG_DATA_HOME = cfg.dataHome;
    XDG_STATE_HOME = cfg.stateHome;
  };
}
