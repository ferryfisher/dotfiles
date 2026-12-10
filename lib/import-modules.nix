{ lib }:

let
  inherit (builtins)
    concatMap
    filter
    isPath
    isString
    readFileType
    ;

  isNix = lib.strings.hasSuffix ".nix";
in
concatMap (
  entry:
  if !(isPath entry || isString entry) then
    [ entry ]
  else if readFileType entry == "directory" then
    filter (file: isNix (toString file)) (lib.filesystem.listFilesRecursive entry)
  else if isNix (toString entry) then
    [ entry ]
  else
    [ ]
)
