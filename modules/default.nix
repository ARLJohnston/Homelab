{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./services/copyparty.nix
    ./services/exatorrent.nix
  ];
}
