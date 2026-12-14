{ inputs, pkgs, ... }:

{
  environment = {
    pathsToLink = [ "/share/hammerspoon" ];

    systemPackages = [
      (pkgs.linkFarm "paperwm-spoon" [
        {
          name = "share/hammerspoon/Spoons/PaperWM.spoon";
          path = inputs.paperwm-spoon;
        }
      ])
    ];
  };
}
