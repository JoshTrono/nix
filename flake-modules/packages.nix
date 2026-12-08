{
  self,
  inputs,
  ...
}:
{
  perSystem =
    { system, ... }:
    let
      # allowUnfree so `nix flake check` can evaluate the local unfree packages
      # (netextender) without requiring NIXPKGS_ALLOW_UNFREE=1.
      pkgs = import inputs.nixpkgs {
        inherit system;

        config.allowUnfree = true;
        overlays = [ self.overlays.default ];
      };
    in
    {
      packages = import ../packages { inherit pkgs; };

      formatter = pkgs.nixfmt;
    };
}
