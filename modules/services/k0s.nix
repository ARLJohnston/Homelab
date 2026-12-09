{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.local.k0s;
in {
  options.local.k0s = {
    enable = lib.mkEnableOption "k0s";

    role = lib.mkOption {
      type = lib.types.str;
      default = "single";
      description = "Role for k0s.";
    };

    addr = lib.mkOption {
      type = lib.types.str;
      default = "192.0.2.1";
      description = "k0s API address.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 6443;
      description = "Kubernetes API server port.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.k0s = {
      enable = true;
      role = cfg.role;
      spec.api = {
        address = cfg.addr;
        port = cfg.port;
      };
    };

    environment.systemPackages = with pkgs; [k0s];

    services.traefik.dynamicConfigOptions.tcp = {
      routers.kubeapi = {
        entryPoints = ["kubeapi"];
        rule = "HostSNI(`k8s.home`)";
        service = "kubeapi";
        tls.passthrough = true;
      };
      services.kubeapi.loadBalancer.servers = [{address = "127.0.0.1:${toString cfg.port}";}];
    };
  };
}
