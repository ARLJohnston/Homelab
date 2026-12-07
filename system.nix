{
  pkgs,
  inputs,
  config,
  lib,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    inputs.sops-nix.nixosModules.sops
    inputs.proxmox-nixos.nixosModules.proxmox-ve
  ];

  nixpkgs.overlays = [
    inputs.proxmox-nixos.overlays."x86_64-linux"
  ];

  sops.defaultSopsFile = ./secrets/secrets.yaml;
  sops.defaultSopsFormat = "yaml";
  sops.age.keyFile = "/home/alistair/.config/sops/age/keys.txt";

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  local.copyparty = {
    enable = true;
    chdir = "/home/alistair";
  };

  local.exatorrent = {
    enable = true;
    port = 5000;
    exadir = "/home/alistair/exadir";
  };

  users = {
    users.root.openssh.authorizedKeys.keys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDvI8WT1wVlTtqheO4pS0zOInO9Da4V3BGeTOlTviCJx"];
    users.root.initialHashedPassword = "";
  };
  services.getty.autologinUser = "root";

  security.sudo = {
    enable = true;
    wheelNeedsPassword = false;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = ["root" "@wheel"];

    extra-substituters = ["https://cache.nixos.org/" "https://nix-community.cachix.org/" "https://cache.saumon.network/proxmox-nixos"];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "proxmox-nixos:D9RYSWpQQC/msZUWphOY2I5RLH5Dd6yQcaHIuug7dWM="
    ];
  };

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  services.logind = {
    lidSwitch = "ignore";
    lidSwitchDocked = "ignore";
  };

  sops.secrets = {
    k3s_cluster_secret = {};
    "grafana/admin_password" = {};
    "grafana/secret_key" = {};
  };

  services.k3s = {
    enable = false;
    role = "server";
    clusterInit = true;

    tokenFile = config.sops.secrets.k3s_cluster_secret.path;

    extraFlags = [
      "--node-ip=192.168.8.141"
      "--advertise-address=192.168.8.141"
      "--disable=traefik"
    ];
  };

  services.grafana = {
    enable = true;
    settings = {
      security.admin_password = config.sops.secrets."grafana/admin_password".path;
      server = {
        http_addr = "0.0.0.0";
        http_port = 3000;
      };
      security.secret_key = config.sops.secrets."grafana/secret_key".path;
    };
  };

  services.traefik = {
    enable = true;

    staticConfigOptions = {
      entryPoints.web.address = ":80";
      api.dashboard = true;
    };

    dynamicConfigOptions.http = {
      routers.media = {
        rule = "Host(`media.home`)";
        entryPoints = ["web"];
        service = "media";
      };
      services.media.loadBalancer.servers = [
        {url = "http://127.0.0.1:8000";}
      ];

      routers.grafana = {
        rule = "Host(`grafana.home`)";
        entryPoints = ["web"];
        service = "grafana";
      };
      services.grafana.loadBalancer.servers = [
        {url = "http://127.0.0.1:3000";}
      ];

      routers.dashboard = {
        rule = "Host(`dashboard.home`)";
        entryPoints = ["web"];
        service = "api@internal";
      };
    };
  };

  networking.firewall.allowedTCPPorts = [80];
}
