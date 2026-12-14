{ config, pkgs, ... }:

{
  environment = {
    shells = [ pkgs.bashInteractive ];

    variables = {
      HISTFILE = "${config.xdg.stateHome}/bash/history";
      INPUTRC = "${config.xdg.configHome}/readline/inputrc";
    };
  };

  programs.bash = {
    completion.enable = true;

    interactiveShellInit = ''
      if [[ ''${HISTFILE:-} == */* && -n ''${HISTFILE%/*} && ! -d ''${HISTFILE%/*} ]]; then
        mkdir -p "''${HISTFILE%/*}"
      fi
    '';
  };
}
