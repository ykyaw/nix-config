{
  flake.modules.nixos.workstation = { pkgs, ... }: {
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

    environment.gnome.excludePackages = with pkgs; [
      decibels
      epiphany
      gnome-characters
      gnome-connections
      gnome-console
      gnome-contacts
      gnome-font-viewer
      gnome-maps
      gnome-music
      gnome-tecla
      gnome-tour
      showtime
      snapshot
      totem
      yelp
    ];
  };

  flake.modules.homeManager.workstation =
    { pkgs, ... }:
    let
      extensions = with pkgs.gnomeExtensions; [
        appindicator
        blur-my-shell
        caffeine
        hot-edge
      ];
    in
    {
      home = {
        packages = extensions;
        sessionVariables = {
          NIXOS_OZONE_WL = "1";
          XCURSOR_SIZE = null;
        };
      };

      dconf = {
        enable = true;
        settings = {
          "org/gnome/desktop/interface" = {
            accent-color = "teal";
            color-scheme = "prefer-dark";
          };
          "org/gnome/desktop/peripherals/keyboard".numlock-state = true;
          "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";
          "org/gnome/desktop/screensaver".lock-enabled = false;
          "org/gnome/desktop/wm/preferences".resize-with-right-button = true;
          "org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-timeout = 1800;
          "org/gnome/shell" = {
            enabled-extensions = map (ext: ext.extensionUuid) extensions;
            favorite-apps = [
              "com.mitchellh.ghostty.desktop"
              "firefox.desktop"
              "codium.desktop"
              "dbeaver.desktop"
              "bruno.desktop"
              "teams-for-linux.desktop"
              "discord.desktop"
              "spotify.desktop"
              "steam.desktop"
            ];
          };
          "org/gnome/shell/extensions/blur-my-shell/panel".blur = false;
          "org/gnome/shell/weather".automatic-location = true;
          "org/gnome/system/location".enabled = true;
          "org/gtk/gtk4/settings/file-chooser".show-hidden = true;
        };
      };
    };
}
