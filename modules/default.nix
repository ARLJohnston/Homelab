{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./services/copyparty.nix
  ];
}
