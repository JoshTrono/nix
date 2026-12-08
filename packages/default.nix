{ pkgs, ... }:
{
  # keep-sorted start
  debian-signed-boot = pkgs.callPackage ./debian-signed-boot { };
  netextender = pkgs.callPackage ./netextender { };
  ublue-kernel = pkgs.callPackage ./ublue-kernel { };
  ublue-kernel-signing-cert = pkgs.callPackage ./ublue-kernel-signing-cert { };
  # keep-sorted end
}
