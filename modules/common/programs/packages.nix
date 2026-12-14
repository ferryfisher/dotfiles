{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    antigravity-cli
    bat
    cargo
    fastfetch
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
    yazi
  ];
}
