{
  flake.modules.nixos.gnome = {
    services = {
      displayManager = {
        autoLogin = {
          enable = true;
          user = "thatoe";
        };
        gdm.enable = true;
      };
      desktopManager.gnome.enable = true;
    };
  };
}
