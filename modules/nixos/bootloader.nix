# modules/nixos/bootloader.nix
# Plymouth splash, quiet boot and TPM2 support. Secure Boot for Zeus is
# provided by Debian's signed shim + signed systemd-boot (see
# nixos/common/features/system/boot/secure-boot.nix).
{ inputs, ... }:
{
  flake.modules.nixos.bootloader =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {

      boot.loader.timeout = 5;

      # boot.loader.limine = {
      #   enable = true;
      #   secureBoot.enable = true;
      # };
      boot.loader.limine.enable = false; # or just delete the limine block entirely
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      environment.systemPackages = [
        pkgs.sbctl
      ];

      # TPM support: systemd-based initrd is needed for TPM2 LUKS unlock
      security.tpm2.enable = true;

      boot.plymouth = {
        enable = true;
        theme = "rings";
        themePackages = with pkgs; [
          (adi1090x-plymouth-themes.override { selected_themes = [ "rings" ]; })
        ];
      };
      boot.consoleLogLevel = 0;
      boot.kernelParams = [
        "quiet"
        "splash"
        "udev.log_level=3"
        "usbcore.autosuspend=-1"
      ];

      boot.tmp.cleanOnBoot = true;
    };
}
