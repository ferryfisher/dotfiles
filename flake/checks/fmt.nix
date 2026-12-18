{
  runCommandLocal,
  self,
  stdenvNoCC,
}:

let
  locale = if stdenvNoCC.buildPlatform.isDarwin then "en_US.UTF-8" else "C.UTF-8";
in
runCommandLocal "fmt-check"
  {
    __structuredAttrs = true;
    strictDeps = true;

    env = {
      LANG = locale;
      LC_ALL = locale;
    };

    nativeBuildInputs = [
      self.formatter.${stdenvNoCC.hostPlatform.system}
    ];
  }
  ''
    set -euo pipefail

    worktree="$TMPDIR/src"
    cp -R "${self}/." "$worktree"
    chmod -R u+w "$worktree"
    cd "$worktree"

    rm -rf .git

    printf '%s\n' "$(treefmt --version)"
    treefmt --no-cache --walk=filesystem

    diff -ru --no-dereference -x .git "${self}" "$worktree"

    touch "$out"
  ''
