# AGENTS.md

## Key Commands
- `nix flake check` (validate the flake/evals)
- `nixos-rebuild build --flake .#<Zeus|Server|ServerRaid|ServerRaidVM>` (build a host without activating it)
- `nix build .#netextender` / `nix build .#debian-signed-boot` (build custom packages from `packages/`)
- `nix fmt` (format with `nixfmt`, exposed as the flake formatter)

## Repo Structure
- `flake.nix`: thin `flake-parts` entrypoint (`inputs`, `systems`, `imports = [ ./flake-modules ]`).
- `flake-modules/`: flake outputs, split by concern:
  - `hosts.nix`: one `mkHost` helper plus the four `nixosConfigurations`.
  - `packages.nix`: `perSystem.packages` (built with `allowUnfree = true`) and `formatter`.
  - `overlays.nix`: exports `overlays.default`.
  - `home.nix`: standalone `homeConfigurations` for Zeus.
- `variables.nix`: shared defaults plus per-host `vars` passed via `specialArgs` (`hostname`, `username`, `system`, `sshKeys`, `deployRef`, optional `flakeAttr`).
- `nixos/common/`: shared NixOS modules imported by host configs (`base`, `users`, `ssh`, `nh`, `nix-caches`) plus shared assets.
- `nixos/Zeus/`: Zeus host config and Zeus-only modules (`configuration.nix`, `hardware-configuration.nix`, `bootloader.nix`, `de.nix`, `programs.nix`, `vm.nix`, `netextender.nix`, `multiverse.nix`, ...).
- `nixos/Zeus/features/`: Zeus-only feature modules (`gaming/`, `boot/`); `default.nix` auto-imports everything below it with `import-tree`.
- `nixos/Server/`: Server host config and server-only modules (`configuration.nix`, `hardware-*.nix`, `disko.nix`, `immich.nix`, `jellyfin.nix`, `forgejo.nix`, `firewall.nix`, `mainlibrary.nix`, `netbird.nix`, `SERVER-INSTALL.md`).
- `home-manager/`: standalone Home Manager config for Zeus.
- `packages/` + `overlays/default.nix`: local packages/overrides (`netextender`, `debian-signed-boot`, `ublue-kernel`); the overlay also provides `pkgs.unstable`.

## Framework Quirks
- Uses `flake-parts`: flake outputs live in `flake-modules/`, while NixOS host modules stay plain `.nix` modules imported by path from `nixos/<Host>/configuration.nix`.
- `import-tree` is used by `nixos/Zeus/features/default.nix` to import every file in that directory tree, skipping `default.nix` itself.
- Zeus Secure Boot is shim-based (no Lanzaboote): `nixos/Zeus/features/boot/secure-boot.nix` installs Debian-signed shim as `BOOTX64.EFI`/`systemd-bootx64.efi` and chains to Debian-signed `grubx64.efi` (actually systemd-boot). Keep this when touching boot config.
- NixOS/Home Manager track 26.11; dependencies come from flake inputs. `multiverse` is available as an input/module.

## Constraints
- This repo is public: never commit passwords, keys, or tokens.
- Server auto-upgrades as root from `vars.deployRef` (`github:joshtrono/nix/<deployRef>#<flakeAttr|hostname>`); treat that branch as production.
