{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # main
    antigravity-cli
    bat
    fastfetch
    fzf
    git
    gnupg
    htop
    nix-output-monitor
    ripgrep
    starship
    tree-sitter
    yazi

    # language/editor tooling
    asm-lsp
    cargo
    clang-tools
    go
    lua-language-server
    nixd
    nixfmt
    ocamlPackages.ocaml-lsp
    ocamlPackages.ocamlformat
    prettier
    ruff
    rust-analyzer
    rustc
    rustfmt
    stylua
  ];
}
