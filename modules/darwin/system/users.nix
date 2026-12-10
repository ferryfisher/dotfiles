{ config, pkgs, ... }:

let
  inherit (config.me) mainUser;
in
{
  environment.shells = [ pkgs.bashInteractive ];

  programs.bash.completion.enable = true;

  users.users.${mainUser} = {
    home = "/Users/${mainUser}";
  };
}
