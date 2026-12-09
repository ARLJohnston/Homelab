{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix.url = "github:Mic92/sops-nix";
    k0s-nix = {
      url = "github:nix-community/k0s-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = {nixpkgs, ...} @ inputs: {
    nixosConfigurations = {
      hephaestus = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        system = "x86_64-linux";
        modules = [
          {
            config.system.stateVersion = "25.05";
          }
          ./virtualisation.nix
          ./system.nix
          ./modules
          inputs.k0s-nix.nixosModules.default
          {
            nixpkgs.overlays = [inputs.k0s-nix.overlays.default];
          }
          inputs.comin.nixosModules.comin
          ({...}: {
            services.comin = {
              enable = true;
              remotes = [
                {
                  name = "origin";
                  url = "https://github.com/ARLJohnston/Homelab.git";
                  branches.main.name = "main";
                }
              ];
              exporter = {
                openFirewall = true;
              };
              hostname = "hephaestus";
            };
          })
        ];
      };
    };
  };
}
