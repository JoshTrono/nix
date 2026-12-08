{
  inputs,
  ...
}:
let
  zeus = (import ../variables.nix).Zeus;
in
{
  # Standalone home-manager configuration entrypoint
  # Available through 'home-manager --flake .#joshua@Zeus'
  flake.homeConfigurations = {
    "${zeus.username}@${zeus.hostname}" = inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = inputs.nixpkgs.legacyPackages.${zeus.system};

      extraSpecialArgs = {
        inherit inputs;
        vars = zeus;
      };

      modules = [ ../home-manager/home.nix ];
    };
  };
}
