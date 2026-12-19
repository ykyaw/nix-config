{ config, ... }: {
  flake.modules.nixos.desktop = {
    imports = with config.flake.modules.nixos; [
      audio
      firefox
      fonts
      umbriel
      networking
      plymouth
      themes
    ];

    home-manager.sharedModules = with config.flake.modules.homeManager; [
      ai
      apps
      ghostty
      direnv
      umbriel
      themes
      vscodium
    ];
  };
}
