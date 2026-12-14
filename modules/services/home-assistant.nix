{
  lib,
  config,
  ...
}: let
  cfg = config.local.home-assistant;
in {
  options.local.home-assistant = {
    enable = lib.mkEnableOption "home-assistant";

    port = lib.mkOption {
      type = lib.types.port;
      default = 8123;
      description = "Home Assistant port.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.home-assistant = {
      enable = true;

      extraComponents = [
        # Components required to complete onboarding
        "analytics"
        "google_translate"
        "met"
        "radio_browser"
        "shopping_list"

        # WiZ lights and sockets
        "wiz"

        # Recommended for fast zlib compression
        "isal"
      ];

      config = {
        default_config = {};

        http = {
          server_port = cfg.port;
          use_x_forwarded_for = true;

          # Traefik is assumed to run on this same machine.
          # Add its actual source IP here if it connects from elsewhere.
          trusted_proxies = ["127.0.0.1" "::1"];
        };
      };
    };

    services.traefik.dynamicConfigOptions.http = {
      routers.homeassistant = {
        entryPoints = ["web"];
        rule = "Host(`assistant.home`)";
        service = "homeassistant";
      };

      services.homeassistant.loadBalancer.servers = [
        {url = "http://127.0.0.1:${toString cfg.port}";}
      ];
    };
  };
}
