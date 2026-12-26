{
  description = "puchan's NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs = { self, nixpkgs, home-manager, disko, lanzaboote, llm-agents, ... }@inputs:
    let
      system = "x86_64-linux";
    in {
      nixosConfigurations = {
        vegapunk = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/vegapunk/configuration.nix
            disko.nixosModules.disko
            lanzaboote.nixosModules.lanzaboote
            home-manager.nixosModules.home-manager
            {
              nixpkgs.overlays = [ llm-agents.overlays.shared-nixpkgs ];
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                users.puchan = import ./modules/home/home-manager.nix;
              };
            }
          ];
        };
      };
    };
}
