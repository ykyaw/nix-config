{ inputs, ... }: {
  flake.nixosConfigurations.moonflow = inputs.nixpkgs.lib.nixosSystem {
    modules = [ inputs.self.modules.nixos.moonflow ];
  };

  flake.modules.nixos.moonflow = {
    imports = with inputs.self.modules.nixos; [
      # Roles
      base
      desktop

      # Users
      thatoe

      # Features
      boot
      gaming
      impermanence
    ];

    networking.hostName = "moonflow";

    system.stateVersion = "26.05";
    home-manager.users.thatoe.home.stateVersion = "26.05";
  };
}
