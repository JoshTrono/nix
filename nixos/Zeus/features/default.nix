{ inputs, ... }: {
  imports = [
    # keep-sorted start
    ../../common/features/gaming/epic-games.nix
    ../../common/features/gaming/steam.nix

    # keep-sorted end

    (inputs.import-tree.filterNot (path: path == "/default.nix") ./.) # this file is left out so it doesn't import itself
  ];
}
