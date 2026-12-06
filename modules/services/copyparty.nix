{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.local.copyparty;
in {
  options = {
    local.copyparty = {
      enable = lib.mkEnableOption "enables copyparty";

      port = lib.mkOption {
        type = lib.types.port;
        default = 3923;
        description = "Local port for Copyparty.";
      };
      chdir = lib.mkOption {
        type = lib.types.str;
        default = "/";
        description = "Dir Copyparty starts in.";
      };
    };
  };
  config = lib.mkIf config.local.copyparty.enable {
    systemd.services.copyparty = {
      description = "Copyparty file server";
      wantedBy = ["multi-user.target"];
      after = ["network.target"];
      serviceConfig = {
        ExecStart = "${pkgs.copyparty}/bin/copyparty --port ${toString cfg.port} --chdir ${cfg.chdir}";
        Restart = "on-failure";
      };
    };
    environment.systemPackages = with pkgs; [copyparty];

    services.traefik.dynamicConfigOptions.http = {
      routers.copyparty = {
        rule = "Host(`files.home`)";
        entryPoints = ["web"];
        service = "copyparty";
      };
      services.copyparty.loadBalancer.servers = [{url = "http://127.0.0.1:${toString cfg.port}";}];
    };
  };
}
