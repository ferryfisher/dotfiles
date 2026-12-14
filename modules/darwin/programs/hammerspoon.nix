{ inputs, pkgs, ... }:

{
  environment = {
    pathsToLink = [ "/share/hammerspoon" ];

    systemPackages = [
      (pkgs.linkFarm "paperwm-spoon" {
        "share/hammerspoon/Spoons/PaperWM.spoon" = inputs.paperwm-spoon;
      })
    ];
  };
}
