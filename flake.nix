{
  description = "ferry nix config";

  outputs = { self, ... }: import ./. { inherit self; };
}
