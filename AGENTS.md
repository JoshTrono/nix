# AGENTS.md

## Key Commands
- `nix flake check` (validate the flake/evals)
- `nixos-rebuild build --flake .#<Zeus|Server|ServerRaid|ServerRaidVM>` (build a host without activating it)
- `nix build .#netextender` / `nix build .#debian-signed-boot` (build custom packages from `packages/`)

## Repo Structure
- `flake.nix`: flake-parts entrypoint; defines `nixosConfigurations` and exposes `overlays.default`.
- `variables.nix`: per-host `vars` passed via `specialArgs` (`hostname`, `username`, `sshKeys`, `deployRef`, optional `flakeAttr`).
- `modules/nixos/`: NixOS modules as flake-parts modules defining `flake.modules.nixos.<name>`. Common: `base`, `users`, `ssh`, `nh`, `nixCaches`, `netbird`, etc. Server-only modules live in `modules/nixos/server/`.
- `nixos/<Host>/`: host entrypoints. Server has `disko.nix` + `hardware-raid.nix` for RAID install (`nixos/Server/SERVER-INSTALL.md`).
- `nixos/common/features/`: reusable NixOS feature snippets imported directly by hosts (not flake-parts modules).
- `home-manager/`: standalone Home Manager config for Zeus.
- `packages/` + `overlays/default.nix`: local packages/overrides (`netextender`, `debian-signed-boot`, `ublue-kernel`); overlay also provides `pkgs.unstable`/`pkgs.unstableSmallPkgs`.

## Framework Quirks
- Uses `flake-parts` + `import-tree ./modules`; every `.nix` under `modules/` is auto-imported as a flake-parts module. Don't leave stray `.nix` files there.
- Hosts import their own modules with `inherit (inputs.self.modules) nixos;` then `nixos.<name>`.
- Zeus Secure Boot is shim-based (no Lanzaboote): `nixos/common/features/system/boot/secure-boot.nix` installs Debian-signed shim as `BOOTX64.EFI`/`systemd-bootx64.efi` and chains to Debian-signed `grubx64.efi` (actually systemd-boot). Keep this when touching boot config.
- NixOS/Home Manager track 26.05; dependencies come from flake inputs. `multiverse` is available as an input/module.

## Constraints
- This repo is public: never commit passwords, keys, or tokens.
- Server auto-upgrades as root from `vars.deployRef` (`github:joshtrono/nix/<deployRef>#<flakeAttr|hostname>`); treat that branch as production.
