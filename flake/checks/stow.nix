{
  runCommandLocal,
  self,
  stow,
}:

runCommandLocal "stow-check"
  {
    __structuredAttrs = true;
    strictDeps = true;

    nativeBuildInputs = [ stow ];
  }
  ''
    set -euo pipefail

    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"

    cd "${self}/stow"
    stow --no-folding --target="$HOME" */

    broken="$(find -L "$HOME" -type l)"
    if [[ -n $broken ]]; then
      printf 'broken stow symlinks:\n%s\n' "$broken" >&2
      exit 1
    fi

    bash -n "$HOME/.bash_profile" "$HOME/.bashrc"

    touch "$out"
  ''
