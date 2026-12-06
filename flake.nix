{
  description = "NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };

  outputs = { self, nixpkgs, home-manager, impermanence }: {
    nixosConfigurations.zanarkand = nixpkgs.lib.nixosSystem {
      modules = [
        home-manager.nixosModules.home-manager
        impermanence.nixosModules.impermanence
        ./configuration.nix
      ];
    };
  };
}
