{
  pkgs,
  lib,
  config,
  ...
}: {
  options = {
    local.copyparty.enable = lib.mkEnableOption "enables copyparty";
  };
  config = lib.mkIf config.local.copyparty.enable {
    systemd.services.copyparty = {
      description = "Copyparty file server";
      wantedBy = ["multi-user.target"];
      after = ["network.target"];
      serviceConfig = {
        ExecStart = "${pkgs.copyparty}/bin/copyparty";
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
      services.copyparty.loadBalancer.servers = [{url = "http://127.0.0.1:3923";}];
    };
  };
}
