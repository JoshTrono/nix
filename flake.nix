{
  description = "NixOS and Home Manager configuration for Zeus (laptop) and Server";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    # You can access packages and modules from different nixpkgs revs
    # at the same time. Here's an working example:
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    # Also see the 'unstable-packages' overlay at 'overlays/default.nix'.
    hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Home manager
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Flake parts
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    import-tree.url = "github:vic/import-tree";

    # Declarative disk partitioning (used by the Server RAID 1 install)
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    # --- Multiverse (Pull Any Published Package) ---
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";

    # lanzaboote = {
    #   # https://github.com/nix-community/lanzaboote/tags
    #   url = "github:nix-community/lanzaboote/v1.2.0";
    #   # follows unstable since lanzaboote recommends to run on unstable since it's active development
    #   inputs.nixpkgs.follows = "nixpkgs-unstable";
    # };

  };

  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      home-manager,

      ...
    }:
    let
      inherit (nixpkgs) lib;
      lib' = import ./lib { inherit lib; };
    in
    flake-parts.lib.mkFlake { inherit inputs; } (
      { self, ... }:
      let
        hosts = import ./variables.nix;
      in
      {
        imports = [
          # Provides the 'flake.modules.<class>.<name>' option
          flake-parts.flakeModules.modules

          # Loads every .nix file under ./modules as a flake-parts module
          (inputs.import-tree ./modules)
        ];

        systems = [
          # keep-sorted start
          "aarch64-linux"
          "x86_64-linux"
          # keep-sorted end
        ];

        # Per-system outputs. 'pkgs' here is nixpkgs.legacyPackages.${system}.
        perSystem =
          { pkgs, ... }:
          let
            pkgs' = pkgs.extend inputs.self.overlays.default;
          in
          {
            apps =
              let
                mkApp = package: {
                  program = lib.getExe package;

                  meta.description = package.meta.description;
                };
              in
              {
                # keep-sorted start
                devenv = mkApp pkgs'.devenv; # expose the overlaid devenv package to `.github/workflows/{build-devenv,update-devenv-lock}.yaml`
                nix-update = mkApp pkgs'.nix-update; # expose the locally patched nix-update package to `.github/workflows/update-packages.yaml`
                # keep-sorted end
              };

            packages = import ./packages {
              inherit lib;

              pkgs = pkgs';
            };

            # nixpkgs packages as the overlays leave them
            legacyPackages = {
              # keep-sorted start
              niks3 = pkgs'.unstablePkgs.niks3; # nixpkgs' niks3 client for the workflows
              playwright-mcp = pkgs'.unstablePkgs.playwright-mcp; # the patchright build for the agentboxes' mcpproxy
              # keep-sorted end
            };
          };

        # System-independent outputs
        flake = {
          # Your custom packages and modifications, exported as overlays
          overlays.default = inputs.nixpkgs.lib.composeManyExtensions (import ./overlays { inherit inputs; });
          # NixOS configuration entrypoint
          # Available through 'nixos-rebuild --flake .#<name>'
          # (The modules themselves are exported as flake.modules.nixos.* by
          # the files under ./modules, loaded with import-tree above.)
          nixosConfigurations = {
            Zeus = inputs.nixpkgs.lib.nixosSystem {
              specialArgs = {
                inherit inputs;
                vars = hosts.Zeus;
              };

              modules = [

                ./nixos/Zeus/configuration.nix
              ];
            };

            Server = inputs.nixpkgs.lib.nixosSystem {
              specialArgs = {
                # inputs = inputs // {
                #   nixpkgs = inputs.nixpkgs-small;
                #   home-manager = inputs.home-manager-small;
                #   nix-index-database = inputs.nix-index-database-small;
                # };
                inherit inputs;
                vars = hosts.Server;
              };
              modules = [
                # > Our main nixos configuration file <
                ./nixos/Server/configuration.nix
                ./nixos/Server/hardware-configuration.nix
              ];
            };

            # Same server, but installed onto two disks in RAID 1 (see nixos/Server/disko.nix).
            # Install with: disko-install --flake .#ServerRaid --disk one <dev1> --disk two <dev2>
            ServerRaid = inputs.nixpkgs.lib.nixosSystem {
              specialArgs = {
                inherit inputs;
                vars = hosts.ServerRaid;
              };
              modules = [
                inputs.disko.nixosModules.disko
                ./nixos/Server/configuration.nix
                ./nixos/Server/hardware-raid.nix
                ./nixos/Server/disko.nix
                self.modules.nixos.mainlibrary
              ];
            };

            # Throwaway VM copy of ServerRaid for testing the RAID 1 install in QEMU/virt-manager.
            # Format with: disko ./nixos/Server/disko.nix --arg disks '[ "/dev/vda" "/dev/vdb" ]' --argstr raidSize 15G
            # (see nixos/Server/SERVER-INSTALL.md). No real hardware config, no /mnt/mainlibrary.
            ServerRaidVM = inputs.nixpkgs.lib.nixosSystem {
              specialArgs = {
                inherit inputs;
                vars = hosts.ServerRaidVM;
              };
              modules = [
                inputs.disko.nixosModules.disko
                ./nixos/Server/configuration.nix
                ./nixos/Server/hardware-vm.nix
                ./nixos/Server/disko.nix
              ];
            };
          };

          # Standalone home-manager configuration entrypoint
          # Available through 'home-manager --flake .#your-username@your-hostname'
          homeConfigurations = {
            # FIXME replace with your username@hostname
            "${hosts.Zeus.username}@${hosts.Zeus.hostname}" = home-manager.lib.homeManagerConfiguration {
              # Home-manager requires 'pkgs' instance
              pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux; # FIXME replace x86_64-linux with your architecture
              extraSpecialArgs = {
                inherit inputs;
                vars = hosts.Zeus;
              };
              modules = [
                # > Our main home-manager configuration file <
                ./home-manager/home.nix
              ];
            };
          };
        };
      }
    );
}
