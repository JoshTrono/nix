{
  description = "NixOS and Home Manager configuration for Zeus (laptop) and Server";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    # Latest nixpkgs, exposed as `pkgs.unstable` by the overlay.
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home manager
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Flake parts
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    import-tree.url = "github:vic/import-tree";

    # Declarative disk partitioning (used by the Server RAID 1 install)
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    # Multiverse (Pull Any Published Package)
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";

    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ ./flake-modules ];

      systems = [
        "x86_64-linux"
      ];
    };
}
