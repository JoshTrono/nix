{ inputs }: [
  # Apply local packages first so later overlays can override them.
  (final: _prev: import ../packages { pkgs = final; })

  # Latest nixpkgs, exposed as `pkgs.unstable`.
  (final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      localSystem = final.stdenv.hostPlatform.system;
      inherit (final) config;
    };
  })
]
