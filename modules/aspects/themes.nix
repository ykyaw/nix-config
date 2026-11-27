{
  flake.modules.homeManager.workstation = { pkgs, ... }: {
    gtk = {
      enable = true;
      theme = {
        name = "Adwaita-dark";
        package = pkgs.gnome-themes-extra;
      };
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };
    };

    qt = {
      enable = true;
      platformTheme.name = "gtk3";
    };

    dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

    home = {
      pointerCursor = {
        enable = true;
        name = "Bibata-Modern-Classic";
        package = pkgs.bibata-cursors;
        size = 24;
        gtk.enable = true;
      };
      sessionVariables.NIXOS_OZONE_WL = "1";
    };
  };
}
