{ config, pkgs, ... }:

{
  environment = {
    systemPackages = [ pkgs.gnupg ];

    variables = {
      GNUPGHOME = "${config.xdg.dataHome}/gnupg";
    };
  };
}
