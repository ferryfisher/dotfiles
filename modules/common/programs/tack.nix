{ inputs', ... }:

{
  environment = {
    systemPackages = [
      inputs'.tack.packages.default
    ];

    variables = {
      TACK_NO_TOKEN = "1";
    };
  };
}
