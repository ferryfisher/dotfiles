{ pkgs, treefmt }:

treefmt.withConfig {
  settings = {
    allow-missing-formatter = false;
    on-unmatched = "info";
    tree-root-file = "flake.nix";

    excludes = [
      "*-lock.json"
      "*.gitignore"
      "*.lock"
      "*.lock.json"
      ".gitmodules"
      ".tack/default.nix"
      "LICENSE"
      "stow/hammerspoon/.hammerspoon/Spoons/PaperWM.spoon/*"
    ];

    formatter = {
      deadnix = {
        command = "deadnix";
        options = [ "--edit" ];
        includes = [ "*.nix" ];
        priority = 1;
      };

      nixfmt = {
        command = "nixfmt";
        includes = [ "*.nix" ];
        priority = 3;
      };

      prettier = {
        command = "prettier";
        options = [ "--write" ];
        includes = [
          "*.json"
          "*.jsonc"
          "*.md"
          "*.yaml"
          "*.yml"
        ];
      };

      shellcheck = {
        command = "shellcheck";
        includes = [
          "*.bash"
          "*.bashrc"
          "*.envrc"
          "*.envrc.*"
          "*.sh"
        ];
        priority = 2;
      };

      shfmt = {
        command = "shfmt";
        options = [
          "-w"
          "-i"
          "2"
          "-ci"
          "-bn"
        ];
        includes = [
          "*.bash"
          "*.bash_profile"
          "*.bashrc"
          "*.envrc"
          "*.envrc.*"
          "*.sh"
        ];
        priority = 1;
      };

      statix = {
        command = pkgs.writeShellScript "statix-fix" ''
          for file in "$@"; do
            statix fix "$file"
          done
        '';
        includes = [ "*.nix" ];
        priority = 2;
      };

      stylua = {
        command = "stylua";
        includes = [ "*.lua" ];
      };

      taplo = {
        command = "taplo";
        options = [ "format" ];
        includes = [ "*.toml" ];
      };

      typos = {
        command = "typos";
        options = [ "--write-changes" ];
        includes = [ "*.md" ];
      };
    };
  };

  runtimeInputs = with pkgs; [
    deadnix
    nixfmt
    prettier
    shellcheck
    shfmt
    statix
    stylua
    taplo
    typos
  ];
}
