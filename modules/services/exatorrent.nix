{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.local.exatorrent;
in {
  options = {
    local.exatorrent = {
      enable = lib.mkEnableOption "enables exatorrent";

      port = lib.mkOption {
        type = lib.types.port;
        default = 5000;
        description = "Port for Exatorrent.";
      };
      exadir = lib.mkOption {
        type = lib.types.str;
        default = "/exadir/";
        description = "exatorrent Directory";
      };
      host = lib.mkOption {
        type = lib.types.str;
        default = "torrent.home";
        description = "host matched by Traefik";
      };
    };
  };
  config = lib.mkIf config.local.exatorrent.enable {
    systemd.services.exatorrent = {
      description = "Exatorrent file server";
      wantedBy = ["multi-user.target"];
      after = ["network.target"];
      serviceConfig = {
        ExecStart = "${pkgs.exatorrent}/bin/exatorrent -addr 127.0.0.1:${toString cfg.port} --dir ${cfg.exadir}";
        Restart = "on-failure";
      };
    };
    environment.systemPackages = with pkgs; [exatorrent];

    services.traefik.dynamicConfigOptions.http = {
      routers.exatorrent = {
        rule = "Host(`${cfg.host}`)";
        entryPoints = ["web"];
        service = "exatorrent";
      };
      services.exatorrent.loadBalancer.servers = [{url = "http://127.0.0.1:${toString cfg.port}";}];
    };

    services.homepage-dashboard = {
      services = [
        {
          "Services" = [
            {
              "Torrent" = {
                description = "torrenter";
                href = "http://${cfg.host}";
                icon = "deluge.png";
              };
            }
          ];
        }
      ];
    };
  };
}
