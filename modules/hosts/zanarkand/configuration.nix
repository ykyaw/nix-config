{ inputs, ... }: {
  flake.nixosConfigurations.zanarkand = inputs.nixpkgs.lib.nixosSystem {
    modules = [ inputs.self.modules.nixos.zanarkand ];
  };

  flake.modules.nixos.zanarkand = {
    imports = with inputs.self.modules.nixos; [
      # Roles
      base
      desktop

      # Users
      thatoe

      # Features
      arr
      boot
      gaming
      impermanence
    ];

    networking.hostName = "zanarkand";

    system.stateVersion = "26.05";
    home-manager.users.thatoe.home.stateVersion = "26.05";
  };
}
