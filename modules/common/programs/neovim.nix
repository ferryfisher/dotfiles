{
  inputs,
  inputs',
  pkgs,
  ...
}:

let
  rev = builtins.substring 0 12 inputs._meta.neovim.rev;
in
{
  environment = {
    systemPackages = [
      (pkgs.neovim-unwrapped.overrideAttrs (oldAttrs: {
        buildInputs = (oldAttrs.buildInputs or [ ]) ++ [ pkgs.libghostty-vt ];
        doCheck = false;
        src = inputs.neovim;
        version = rev;

        postPatch = ''
          ${oldAttrs.postPatch or ""}

          substituteInPlace cmake.config/versiondef.h.in --replace-fail \
          '@NVIM_VERSION_PRERELEASE@' '-nightly+${rev}'
        '';
      }))
      inputs'.nib.packages.default
    ]
    ++ (with pkgs; [
      asm-lsp
      clang-tools
      lua-language-server
      nixfmt
      ocamlPackages.ocaml-lsp
      ocamlPackages.ocamlformat
      prettier
      ruff
      rust-analyzer
      shfmt
      stylua
      taplo
      tree-sitter
    ]);

    variables = {
      EDITOR = "nvim";
      MANPAGER = "nvim +Man!";
    };
  };
}
