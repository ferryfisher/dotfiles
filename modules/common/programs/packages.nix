{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    bat
    cargo
    fastfetch-unwrapped
    fd
    fzf
    git
    go
    htop
    jq
    nix-output-monitor
    ripgrep
    rustc
    rustfmt
    starship
  ];
}
