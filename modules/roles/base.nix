{ config, ... }: {
  flake.modules.nixos.base = {
    imports = with config.flake.modules.nixos; [
      home-manager
      locale
      nix
      sudo
      unfree
      sops
      ssh
      zram
    ];

    home-manager.sharedModules = with config.flake.modules.homeManager; [
      cli
      git
      home-manager
      neovim
      shell
      sops
      nix-index
    ];
  };
}
