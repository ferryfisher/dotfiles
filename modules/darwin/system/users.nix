{ config, ... }:

let
  inherit (config.me) mainUser;
in
{
  system.primaryUser = mainUser;

  users.users.${mainUser} = {
    home = "/Users/${mainUser}";
  };
}
