{ config, pkgs, ... }:
let
  efi = config.boot.loader.efi.efiSysMountPoint;
  inherit (pkgs) debian-signed-boot ublue-kernel-signing-cert;
in
{
  boot.loader.systemd-boot = {
    # bootctl cannot manage shim-owned EFI binaries in this setup.
    graceful = true;
    # Keep signed artifacts in the ESP; shim looks for grubx64.efi/mmx64.efi next
    # to itself, and NixOS installs/boots EFI/systemd/systemd-bootx64.efi.
    extraFiles = {
      "EFI/systemd/grubx64.efi" = "${debian-signed-boot}/systemd-bootx64.efi";
      "EFI/systemd/mmx64.efi" = "${debian-signed-boot}/mmx64.efi";
      "EFI/BOOT/grubx64.efi" = "${debian-signed-boot}/systemd-bootx64.efi";
      "EFI/BOOT/mmx64.efi" = "${debian-signed-boot}/mmx64.efi";
      "EFI/ublue/ublue-kernel-signing.der" = "${ublue-kernel-signing-cert}/ublue-kernel-signing.der";
    };

    # Replace NixOS' unsigned systemd-boot binaries with Debian shim so firmware
    # boots shim -> signed systemd-boot (named grubx64.efi).
    extraInstallCommands = ''
      install -D --mode=644 ${debian-signed-boot}/systemd-bootx64.efi ${efi}/EFI/systemd/grubx64.efi
      install -D --mode=644 ${debian-signed-boot}/mmx64.efi ${efi}/EFI/systemd/mmx64.efi
      install -D --mode=644 ${debian-signed-boot}/shimx64.efi ${efi}/EFI/systemd/systemd-bootx64.efi
      install -D --mode=644 ${debian-signed-boot}/shimx64.efi ${efi}/EFI/BOOT/BOOTX64.EFI
      install -D --mode=644 ${debian-signed-boot}/systemd-bootx64.efi ${efi}/EFI/BOOT/grubx64.efi
      install -D --mode=644 ${debian-signed-boot}/mmx64.efi ${efi}/EFI/BOOT/mmx64.efi
      install -D --mode=644 ${ublue-kernel-signing-cert}/ublue-kernel-signing.der ${efi}/EFI/ublue/ublue-kernel-signing.der
    '';
  };
}
