{
  git,
  mkShellNoCC,
  stow,
}:

mkShellNoCC {
  name = "dotfiles";

  packages = [
    git
    stow
  ];
}
