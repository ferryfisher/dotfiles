{
  lib,
  runCommandLocal,
  stow,
}:

runCommandLocal "stow-check"
  {
    __structuredAttrs = true;
    strictDeps = true;

    src = lib.fileset.toSource {
      root = ../../stow;
      fileset = lib.fileset.difference ../../stow (lib.fileset.maybeMissing ../../stow/ssh/.ssh/conf.d);
    };

    nativeBuildInputs = [ stow ];
  }
  ''
    set -euo pipefail

    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"

    cd "$src"
    stow --no-folding --target="$HOME" */

    broken="$(find -L "$HOME" -type l)"
    if [[ -n $broken ]]; then
      printf 'broken stow symlinks:\n%s\n' "$broken" >&2
      exit 1
    fi

    bash -n "$HOME/.bash_profile" "$HOME/.bashrc"

    touch "$out"
  ''
