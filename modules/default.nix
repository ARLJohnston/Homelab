{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./services/copyparty.nix
    ./services/exatorrent.nix
    ./services/k0s.nix
  ];
}
