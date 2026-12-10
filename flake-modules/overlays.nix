{
  inputs,
  lib,
  ...
}:
{
  flake.overlays.default = lib.composeManyExtensions (import ../overlays { inherit inputs; });
}
