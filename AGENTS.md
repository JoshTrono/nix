# AGENTS.md

## Key Commands
- `nix flake check` (validate the flake/evals)
- `nixos-rebuild build --flake .#<Zeus|Server|ServerRaid|ServerRaidVM>` (build a host without activating it)
- `nix build .#netextender` / `nix build .#debian-signed-boot` (build custom packages from `packages/`)

## Repo Structure
- `flake.nix`: flake-parts entrypoint; defines `nixosConfigurations` and exposes `overlays.default`.
- `variables.nix`: per-host `vars` passed via `specialArgs` (`hostname`, `username`, `sshKeys`, `deployRef`, optional `flakeAttr`).
- `nixos/common/`: shared NixOS modules imported by host configs (`base`, `users`, `ssh`, `nh`, `nix-caches`, `netbird`, etc.) plus shared assets.
- `nixos/Zeus/`: Zeus host config and Zeus-only modules (`configuration.nix`, `hardware-configuration.nix`, `bootloader.nix`, `de.nix`, `programs.nix`, `vm.nix`, `netextender.nix`, `multiverse.nix`, ...).
- `nixos/Server/`: Server host config and server-only modules (`configuration.nix`, `hardware-*.nix`, `disko.nix`, `immich.nix`, `jellyfin.nix`, `forgejo.nix`, `firewall.nix`, `mainlibrary.nix`, `SERVER-INSTALL.md`).
- `nixos/common/features/`: reusable NixOS feature snippets imported directly by hosts (not flake-parts modules). Zeus also uses `nixos/Zeus/features/`.
- `home-manager/`: standalone Home Manager config for Zeus.
- `packages/` + `overlays/default.nix`: local packages/overrides (`netextender`, `debian-signed-boot`, `ublue-kernel`); overlay also provides `pkgs.unstable`/`pkgs.unstableSmallPkgs`.

## Framework Quirks
- Uses `flake-parts` for flake structure/outputs; NixOS host modules are plain `.nix` modules imported by path from `nixos/<Host>/configuration.nix` (and `flake.nix` for host wiring).
- `import-tree` remains in inputs and is used by `nixos/Zeus/features/default.nix` for local feature imports.
- Zeus Secure Boot is shim-based (no Lanzaboote): `nixos/common/features/system/boot/secure-boot.nix` installs Debian-signed shim as `BOOTX64.EFI`/`systemd-bootx64.efi` and chains to Debian-signed `grubx64.efi` (actually systemd-boot). Keep this when touching boot config.
- NixOS/Home Manager track 26.05; dependencies come from flake inputs. `multiverse` is available as an input/module.

## Constraints
- This repo is public: never commit passwords, keys, or tokens.
- Server auto-upgrades as root from `vars.deployRef` (`github:joshtrono/nix/<deployRef>#<flakeAttr|hostname>`); treat that branch as production.
