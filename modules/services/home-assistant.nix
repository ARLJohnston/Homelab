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

    host = lib.mkOption {
      type = lib.types.str;
      default = "assistant.home";
      description = "host matched by Traefik";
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

          trusted_proxies = ["127.0.0.1" "::1"];
        };
        automation = [
          {
            id = "lighty_morning";
            alias = "Lighty Morning";
            description = "";

            triggers = [
              {
                trigger = "time";
                at = "08:45:00";
                weekday = [
                  "mon"
                  "tue"
                  "wed"
                  "thu"
                  "fri"
                ];
              }
            ];

            conditions = [];

            actions = [
              {
                action = "light.turn_on";

                target.area_id = "bedroom";

                data = {
                  rgb_color = [198 70 0];
                  brightness_pct = 40;
                };
              }
            ];

            mode = "single";
          }
        ];
      };
    };

    services.traefik.dynamicConfigOptions.http = {
      routers.homeassistant = {
        entryPoints = ["web"];
        rule = "Host(`${cfg.host}`)";
        service = "homeassistant";
      };

      services.homeassistant.loadBalancer.servers = [
        {url = "http://127.0.0.1:${toString cfg.port}";}
      ];
    };

    services.homepage-dashboard = {
      services = [
        {
          "Automation" = [
            {
              "home-assistant" = {
                description = "Home Automation";
                href = "http://${cfg.host}";
                icon = "home-assistant.png";
              };
            }
          ];
        }
      ];
    };
  };
}
