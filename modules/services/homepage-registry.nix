{
  lib,
  config,
  ...
}: let
  groups = config.local.homepage.serviceGroups;
in {
  options.local.homepage.serviceGroups = lib.mkOption {
    default = {};
    type = lib.types.attrsOf (
      lib.types.listOf (lib.types.attrsOf lib.types.anything)
    );
  };

  config.services.homepage-dashboard.services =
    lib.mapAttrsToList
    (group: cards: {${group} = cards;})
    groups;
}
