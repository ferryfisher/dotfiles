{
  bashInteractive,
  git,
  mkShellNoCC,
  stow,
}:

mkShellNoCC {
  name = "dotfiles";

  packages = [
    bashInteractive
    git
    stow
  ];
}
