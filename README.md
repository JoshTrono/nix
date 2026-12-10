# NixOS configuration

NixOS and Home Manager configuration for **Zeus** (Framework laptop) and
**Server** (including the RAID 1 and VM install variants).

## Layout

```
flake.nix              # inputs + flake-parts entrypoint
flake-modules/         # flake outputs, split by concern
  hosts.nix            # mkHost helper + nixosConfigurations
  packages.nix         # perSystem packages + nixfmt formatter
  overlays.nix         # overlays.default (local packages + pkgs.unstable)
  home.nix             # standalone home-manager output
variables.nix          # shared defaults + per-host vars
nixos/
  common/              # modules shared by every host
  Zeus/                # Zeus config, hardware and features/
  Server/              # Server config, services and disko/hardware files
home-manager/          # standalone Home Manager config (Zeus)
packages/              # local packages
overlays/              # nixpkgs overlay wiring
```

## Hosts

| Output | Description |
|---|---|
| `Zeus` | Framework laptop |
| `Server` | Existing single-disk install |
| `ServerRaid` | Server installed on two disks in RAID 1 |
| `ServerRaidVM` | Throwaway VM copy of `ServerRaid` |

## Commands

```bash
# Validate the flake
nix flake check

# Build a host without activating it
nixos-rebuild build --flake .#Zeus
nixos-rebuild build --flake .#Server

# Switch this machine
sudo nixos-rebuild switch --flake .#Zeus

# Home Manager (standalone)
home-manager switch --flake .#joshua@Zeus

# Format
nix fmt
```

Server RAID installation is documented in
[`nixos/Server/SERVER-INSTALL.md`](nixos/Server/SERVER-INSTALL.md).
