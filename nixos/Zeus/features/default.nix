{ inputs, ... }: {
  imports = [
    # keep-sorted start
    ../../common/features/gaming/epic-games.nix
    ../../common/features/gaming/easy-anti-cheat.nix
    ../../common/features/gaming/gamemode.nix
    ../../common/features/gaming/mangohud.nix
    ../../common/features/gaming/steam.nix

    ../../common/features/system/boot/secure-boot.nix
    ../../common/features/system/boot/systemd-initrd.nix
    ../../common/features/system/boot/systemd-boot.nix
    ../../common/features/system/boot/ublue-kernel.nix

    # keep-sorted end

    (inputs.import-tree.filterNot (path: path == "/default.nix") ./.) # this file is left out so it doesn't import itself
  ];
}
