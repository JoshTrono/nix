{ pkgs, ... }:
let
  python3PackagesWithMcp1 = pkgs.python3Packages.overrideScope (
    python-final: _python-prev: { mcp = python-final.mcp_1; }
  );
in
{
  # keep-sorted start
  debian-signed-boot = pkgs.callPackage ./debian-signed-boot { };
  ublue-kernel = pkgs.callPackage ./ublue-kernel { };
  netextender = pkgs.callPackage ./netextender { };
  # keep-sorted end
}
