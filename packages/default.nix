{ pkgs, ... }:
{
  # keep-sorted start
  netextender = pkgs.callPackage ./netextender { };
  # keep-sorted end
}
