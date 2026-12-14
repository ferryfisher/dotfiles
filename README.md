# dotfiles

System-level Nix configuration.

## Installation

Run `stow <pkg>` inside [stow](stow/) for each config, or `cd stow && stow *`
for every config.

## Formatting

`nix fmt` formats the repository and `nix flake check` runs flake tests
(including formatting checks).
