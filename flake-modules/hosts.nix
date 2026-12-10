{
  inputs,
  ...
}:
let
  hostVars = import ../variables.nix;

  # All hosts share the same wiring: per-host values from variables.nix, plus a
  # common configuration and any host-specific hardware/disko modules.
  mkHost =
    name: dir: modules:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs;
        vars = hostVars.${name};
      };

      modules = [ ../nixos/${dir}/configuration.nix ] ++ modules;
    };
in
{
  flake.nixosConfigurations = {
    Zeus = mkHost "Zeus" "Zeus" [
      inputs.chaotic.nixosModules.nyx-cache
      inputs.chaotic.nixosModules.nyx-overlay
      inputs.chaotic.nixosModules.nyx-registry
      inputs.chaotic.nixosModules.cachyos-eac
    ];

    Server = mkHost "Server" "Server" [
      ../nixos/Server/hardware-configuration.nix
    ];

    # Same server, but installed onto two disks in RAID 1 (see nixos/Server/disko.nix).
    # Install with: disko-install --flake .#ServerRaid --disk one <dev1> --disk two <dev2>
    ServerRaid = mkHost "ServerRaid" "Server" [
      inputs.disko.nixosModules.disko
      ../nixos/Server/hardware-raid.nix
      ../nixos/Server/disko.nix
      ../nixos/Server/mainlibrary.nix
    ];

    # Throwaway VM copy of ServerRaid for testing the RAID 1 install in QEMU/virt-manager.
    # Format with: disko ./nixos/Server/disko.nix --arg disks '[ "/dev/vda" "/dev/vdb" ]' --argstr raidSize 15G
    # (see nixos/Server/SERVER-INSTALL.md). No real hardware config, no /mnt/mainlibrary.
    ServerRaidVM = mkHost "ServerRaidVM" "Server" [
      inputs.disko.nixosModules.disko
      ../nixos/Server/hardware-vm.nix
      ../nixos/Server/disko.nix
    ];
  };
}
