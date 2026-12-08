{
  inputs,
  ...
}:
{
  imports = [
    # Import every feature in this directory (and below) except this file.
    (inputs.import-tree.filterNot (path: path == "/default.nix") ./.)
  ];
}
